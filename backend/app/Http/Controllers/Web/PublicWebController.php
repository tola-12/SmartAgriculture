<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Crop;
use App\Models\SeedBatch;
use Illuminate\Http\Request;

class PublicWebController extends Controller
{
    public function index(Request $request)
    {
        $query = Crop::withCount(['cultivationGuides', 'pestsDiseases']);

        if ($request->filled('search')) {
            $search = trim($request->search);
            $query->where(function ($q) use ($search) {
                $q->where('name_kh', 'like', "%{$search}%")
                    ->orWhere('name_en', 'like', "%{$search}%")
                    ->orWhere('scientific_name', 'like', "%{$search}%");
            });
        }

        if ($request->filter === 'verified') {
            $query->where('is_verified', true);
        } elseif ($request->filter === 'sample') {
            $query->where('is_verified', false);
        }

        $crops = $query->orderByDesc('is_verified')->orderBy('name_kh')->get();

        return view('public.home', compact('crops'));
    }

    public function showCrop($id)
    {
        $crop = Crop::with([
            'cultivationGuides' => fn ($q) => $q->orderBy('step_order'),
            'pestsDiseases',
        ])->findOrFail($id);

        return view('public.crop_detail', compact('crop'));
    }

    public function verifySeed(Request $request)
    {
        $code = trim($request->query('code', ''));
        $batch = null;
        $notFound = false;

        if ($code !== '') {
            $batch = SeedBatch::with('crop')->where('batch_code', $code)->first();
            if (! $batch) {
                $notFound = true;
            }
        }

        return view('public.verify_seed', compact('code', 'batch', 'notFound'));
    }


    public function showUserLogin()
    {
        if (\Illuminate\Support\Facades\Auth::check()) {
            return redirect()->route('public.my_farm');
        }
        return view('public.auth');
    }

    public function userLogin(Request $request)
    {
        $creds = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        if (\Illuminate\Support\Facades\Auth::attempt($creds, $request->boolean('remember'))) {
            $request->session()->regenerate();
            return redirect()->route('public.my_farm')->with('success', 'ស្វាគមន៍ការត្រឡប់មកវិញ!');
        }

        return back()->withErrors(['email' => 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ។'])->onlyInput('email');
    }

    public function userRegister(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|string|min:6|confirmed',
        ]);

        $user = \App\Models\User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'password' => \Illuminate\Support\Facades\Hash::make($data['password']),
            'role' => 'farmer',
        ]);

        \Illuminate\Support\Facades\Auth::login($user);
        return redirect()->route('public.my_farm')->with('success', 'ចុះឈ្មោះគណនីកសិករបានជោគជ័យ!');
    }

    public function myFarm()
    {
        $crops = Crop::with(['cultivationGuides' => fn ($q) => $q->orderBy('step_order')])
            ->orderBy('name_kh')
            ->get();
        return view('public.my_farm', compact('crops'));
    }
}
