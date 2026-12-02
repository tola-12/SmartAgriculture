<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Crop;
use Illuminate\Http\Request;

class CropController extends Controller
{
    // 1. ទាញយកបញ្ជីដំណាំទាំងអស់ (GET /api/crops)
    public function index()
    {
        $crops = Crop::all();

        return response()->json([
            'status' => 'success',
            'data' => $crops,
        ], 200);
    }

    // 2. បង្កើតព័ត៌មានដំណាំថ្មី (POST /api/crops)
    public function store(Request $request)
    {
        if ($forbidden = $this->ensureAdmin($request)) {
            return $forbidden;
        }

        // ពិនិត្យភាពត្រឹមត្រូវនៃទិន្នន័យ (Validation)
        $validated = $request->validate([
            'name_en' => 'required|string|max:255',
            'name_kh' => 'required|string|max:255',
            'scientific_name' => 'nullable|string|max:255',
            'description_kh' => 'required|string',
            'image_url' => 'nullable|string',
            'source_name' => 'nullable|string|max:255',
            'is_verified' => 'boolean',
        ]);

        $validated['source_name'] = $validated['source_name'] ?? 'Synthetic Sample Data';

        $crop = Crop::create($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'បង្កើតព័ត៌មានដំណាំបានជោគជ័យ',
            'data' => $crop,
        ], 201);
    }

    // 3. មើលព័ត៌មានលម្អិតរបស់ដំណាំមួយ (GET /api/crops/{id})
    public function show(string $id)
    {
        $crop = Crop::with(['cultivationGuides', 'pestsDiseases'])->find($id);

        if (! $crop) {
            return response()->json([
                'status' => 'error',
                'message' => 'រកមិនឃើញព័ត៌មានដំណាំនេះទេ',
            ], 404);
        }

        return response()->json([
            'status' => 'success',
            'data' => $crop,
        ], 200);
    }

    // 4. កែប្រែព័ត៌មានដំណាំ (PUT/PATCH /api/crops/{id})
    public function update(Request $request, string $id)
    {
        if ($forbidden = $this->ensureAdmin($request)) {
            return $forbidden;
        }

        $crop = Crop::find($id);

        if (! $crop) {
            return response()->json([
                'status' => 'error',
                'message' => 'រកមិនឃើញព័ត៌មានដំណាំនេះទេ',
            ], 404);
        }

        $validated = $request->validate([
            'name_en' => 'sometimes|required|string|max:255',
            'name_kh' => 'sometimes|required|string|max:255',
            'scientific_name' => 'nullable|string|max:255',
            'description_kh' => 'sometimes|required|string',
            'image_url' => 'nullable|string',
            'source_name' => 'nullable|string|max:255',
            'is_verified' => 'boolean',
        ]);

        if (array_key_exists('source_name', $validated) && $validated['source_name'] === null) {
            $validated['source_name'] = 'Synthetic Sample Data';
        }

        $crop->update($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'កែប្រែព័ត៌មានដំណាំបានជោគជ័យ',
            'data' => $crop,
        ], 200);
    }

    // 5. លុបព័ត៌មានដំណាំ (DELETE /api/crops/{id})
    public function destroy(Request $request, string $id)
    {
        if ($forbidden = $this->ensureAdmin($request)) {
            return $forbidden;
        }

        $crop = Crop::find($id);

        if (! $crop) {
            return response()->json([
                'status' => 'error',
                'message' => 'រកមិនឃើញព័ត៌មានដំណាំនេះទេ',
            ], 404);
        }

        $crop->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'លុបព័ត៌មានដំណាំបានជោគជ័យ',
        ], 200);
    }

    private function ensureAdmin(Request $request)
    {
        if ($request->user()?->role !== 'admin') {
            return response()->json([
                'status' => 'error',
                'message' => 'អ្នកមិនមានសិទ្ធិធ្វើសកម្មភាពនេះទេ',
            ], 403);
        }

        return null;
    }
}
