<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Crop;
use App\Models\CultivationGuide;
use App\Models\PestDisease;
use App\Models\SeedBatch;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class AdminWebController extends Controller
{
    public function showLogin()
    {
        if (Auth::check() && Auth::user()->role === 'admin') {
            return redirect()->route('admin.dashboard');
        }

        return view('admin.login');
    }

    public function login(Request $request)
    {
        $credentials = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        if (Auth::attempt($credentials, $request->boolean('remember'))) {
            $request->session()->regenerate();

            if (Auth::user()->role !== 'admin') {
                Auth::logout();

                return back()->withErrors([
                    'email' => 'គណនីនេះមិនមានសិទ្ធិជា Admin ទេ (Admin access only)។',
                ]);
            }

            return redirect()->intended(route('admin.dashboard'));
        }

        return back()->withErrors([
            'email' => 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ។',
        ])->onlyInput('email');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login');
    }

    public function dashboard()
    {
        $stats = [
            'total_crops' => Crop::count(),
            'verified_crops' => Crop::where('is_verified', true)->count(),
            'total_batches' => SeedBatch::count(),
            'total_farmers' => User::where('role', 'farmer')->count(),
        ];

        $crops = Crop::withCount(['cultivationGuides', 'pestsDiseases', 'seedBatches'])
            ->orderBy('created_at', 'desc')
            ->get();

        return view('admin.dashboard', compact('stats', 'crops'));
    }

    public function storeCrop(Request $request)
    {
        $validated = $request->validate([
            'name_kh' => 'required|string|max:255',
            'name_en' => 'required|string|max:255',
            'scientific_name' => 'nullable|string|max:255',
            'description_kh' => 'required|string',
            'source_name' => 'required|string|max:255',
            'image_file' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:5120',
            'image_url' => 'nullable|url|max:2048',
        ]);

        $imageUrl = $validated['image_url'] ?? null;
        if ($request->hasFile('image_file')) {
            $path = $request->file('image_file')->store('crops', 'public');
            $imageUrl = asset('storage/'.$path);
        }

        Crop::create([
            'name_kh' => $validated['name_kh'],
            'name_en' => $validated['name_en'],
            'scientific_name' => $validated['scientific_name'] ?? null,
            'description_kh' => $validated['description_kh'],
            'source_name' => $validated['source_name'],
            'image_url' => $imageUrl,
            'is_verified' => $request->boolean('is_verified'),
        ]);

        return back()->with('success', 'បន្ថែមដំណាំថ្មីបានជោគជ័យ!');
    }

    public function manageCrop($id)
    {
        $crop = Crop::with(['cultivationGuides', 'pestsDiseases', 'seedBatches'])->findOrFail($id);

        return view('admin.crop_manage', compact('crop'));
    }

    public function updateCrop(Request $request, $id)
    {
        $crop = Crop::findOrFail($id);

        $validated = $request->validate([
            'name_kh' => 'required|string|max:255',
            'name_en' => 'required|string|max:255',
            'scientific_name' => 'nullable|string|max:255',
            'description_kh' => 'required|string',
            'source_name' => 'required|string|max:255',
            'image_file' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:5120',
            'image_url' => 'nullable|url|max:2048',
        ]);

        $imageUrl = $validated['image_url'] ?? $crop->image_url;
        if ($request->hasFile('image_file')) {
            $path = $request->file('image_file')->store('crops', 'public');
            $imageUrl = asset('storage/'.$path);
        }

        $crop->update([
            'name_kh' => $validated['name_kh'],
            'name_en' => $validated['name_en'],
            'scientific_name' => $validated['scientific_name'] ?? null,
            'description_kh' => $validated['description_kh'],
            'source_name' => $validated['source_name'],
            'image_url' => $imageUrl,
            'is_verified' => $request->boolean('is_verified'),
        ]);

        return back()->with('success', 'កែប្រែព័ត៌មានដំណាំបានជោគជ័យ!');
    }

    public function destroyCrop($id)
    {
        Crop::findOrFail($id)->delete();

        return redirect()->route('admin.dashboard')->with('success', 'លុបដំណាំបានជោគជ័យ!');
    }

    // --- Cultivation Guides ---
    public function storeGuide(Request $request, $cropId)
    {
        $crop = Crop::findOrFail($cropId);
        $validated = $request->validate([
            'step_order' => 'required|integer|min:1',
            'stage_name_kh' => 'required|string|max:255',
            'duration_days' => 'nullable|integer|min:1',
            'instructions_kh' => 'required|string',
        ]);

        $crop->cultivationGuides()->create($validated);

        return back()->with('success', 'បន្ថែមដំណាក់កាលដាំដុះបានជោគជ័យ!');
    }

    public function destroyGuide($id)
    {
        CultivationGuide::findOrFail($id)->delete();

        return back()->with('success', 'លុបដំណាក់កាលដាំដុះបានជោគជ័យ!');
    }

    // --- Pests & Diseases ---
    public function storePest(Request $request, $cropId)
    {
        $crop = Crop::findOrFail($cropId);
        $validated = $request->validate([
            'type' => 'required|in:pest,disease',
            'name_kh' => 'required|string|max:255',
            'symptoms_kh' => 'required|string',
            'prevention_kh' => 'required|string',
            'treatment_kh' => 'required|string',
        ]);

        $crop->pestsDiseases()->create($validated);

        return back()->with('success', 'បន្ថែមសត្វល្អិត/ជំងឺបានជោគជ័យ!');
    }

    public function destroyPest($id)
    {
        PestDisease::findOrFail($id)->delete();

        return back()->with('success', 'លុបទិន្នន័យសត្វល្អិត/ជំងឺបានជោគជ័យ!');
    }

    // --- Seed Batches & QR Codes ---
    public function batches()
    {
        $batches = SeedBatch::with('crop')->orderBy('created_at', 'desc')->get();
        $crops = Crop::orderBy('name_kh')->get();

        return view('admin.batches', compact('batches', 'crops'));
    }

    public function storeBatch(Request $request)
    {
        $validated = $request->validate([
            'crop_id' => 'required|exists:crops,id',
            'batch_code' => 'required|string|max:100|unique:seed_batches,batch_code',
            'variety_name_kh' => 'required|string|max:255',
            'producer_name' => 'required|string|max:255',
            'origin_province' => 'required|string|max:100',
            'germination_rate' => 'required|numeric|min:0|max:100',
            'production_date' => 'required|date',
            'expiry_date' => 'required|date|after_or_equal:production_date',
        ]);

        $validated['is_authentic'] = true;
        SeedBatch::create($validated);

        return back()->with('success', 'បង្កើតកូដគ្រាប់ពូជ និង QR Code បានជោគជ័យ!');
    }

    public function destroyBatch($id)
    {
        SeedBatch::findOrFail($id)->delete();

        return back()->with('success', 'លុបកូដគ្រាប់ពូជបានជោគជ័យ!');
    }


    // --- Users & Role Management ---
    public function users(Request $request)
    {
        $query = User::query();
        if ($request->filled('search')) {
            $s = trim($request->search);
            $query->where(fn ($q) => $q->where('name', 'like', "%{$s}%")->orWhere('email', 'like', "%{$s}%"));
        }
        if ($request->filled('role')) {
            $query->where('role', $request->role);
        }
        $users = $query->orderBy('created_at', 'desc')->get();
        return view('admin.users', compact('users'));
    }

    public function storeUser(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|string|min:6',
            'role' => 'required|in:admin,farmer',
        ]);

        User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
            'role' => $validated['role'],
        ]);

        return back()->with('success', 'បង្កើតគណនីអ្នកប្រើប្រាស់ថ្មីបានជោគជ័យ!');
    }

    public function toggleUserRole($id)
    {
        $user = User::findOrFail($id);
        if ($user->id === Auth::id()) {
            return back()->withErrors(['role' => 'អ្នកមិនអាចប្តូរតួនាទីគណនីខ្លួនឯងបានទេ។']);
        }

        $user->update(['role' => $user->role === 'admin' ? 'farmer' : 'admin']);
        return back()->with('success', "បានប្តូរតួនាទីរបស់ {$user->name} ទៅជា " . strtoupper($user->role));
    }

    // --- Toggle Seed Batch Authenticity (Active / Recalled) ---
    public function toggleBatchStatus($id)
    {
        $batch = SeedBatch::findOrFail($id);
        $batch->update(['is_authentic' => ! $batch->is_authentic]);
        return back()->with('success', 'បានធ្វើបច្ចុប្បន្នភាពស្ថានភាពកូដគ្រាប់ពូជ!');
    }

    // --- Reports & CSV Exports ---
    public function reports()
    {
        $crops = Crop::withCount(['cultivationGuides', 'pestsDiseases', 'seedBatches'])->get();
        $batches = SeedBatch::with('crop')->get();
        $expiringSoon = SeedBatch::with('crop')
            ->whereDate('expiry_date', '<=', now()->addDays(60))
            ->orderBy('expiry_date')
            ->get();

        return view('admin.reports', compact('crops', 'batches', 'expiringSoon'));
    }

    public function exportBatchesCsv()
    {
        $batches = SeedBatch::with('crop')->orderBy('created_at', 'desc')->get();
        $headers = [
            'Content-Type' => 'text/csv; charset=UTF-8',
            'Content-Disposition' => 'attachment; filename="smart_agri_seed_batches_' . date('Y-m-d') . '.csv"',
        ];

        $callback = function () use ($batches) {
            $out = fopen('php://output', 'w');
            fprintf($out, chr(0xEF) . chr(0xBB) . chr(0xBF)); // UTF-8 BOM for Khmer in Excel
            fputcsv($out, ['Batch Code', 'Crop (KH)', 'Crop (EN)', 'Variety', 'Producer', 'Province', 'Germination (%)', 'Production Date', 'Expiry Date', 'Status']);
            foreach ($batches as $b) {
                fputcsv($out, [
                    $b->batch_code,
                    $b->crop->name_kh ?? '',
                    $b->crop->name_en ?? '',
                    $b->variety_name_kh,
                    $b->producer_name,
                    $b->origin_province,
                    $b->germination_rate,
                    $b->production_date,
                    $b->expiry_date,
                    $b->is_authentic ? 'Verified' : 'Revoked',
                ]);
            }
            fclose($out);
        };

        return response()->stream($callback, 200, $headers);
    }
}
