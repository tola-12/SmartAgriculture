<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\SeedBatch;
use Illuminate\Http\Request;

class SeedBatchController extends Controller
{
    private function authorizeAdmin(Request $request)
    {
        if ($request->user()?->role !== 'admin') {
            abort(403, 'Unauthorized. Admin access required.');
        }
    }

    // Public: Verify a seed batch by QR / Batch Code
    public function verify($batchCode)
    {
        $batch = SeedBatch::with(['crop.cultivationGuides', 'crop.pestsDiseases'])
            ->where('batch_code', trim($batchCode))
            ->first();

        if (! $batch) {
            return response()->json([
                'status' => 'error',
                'message' => 'រកមិនឃើញលេខកូដសម្គាល់គ្រាប់ពូជនេះក្នុងប្រព័ន្ធទេ (Invalid Batch Code)។',
            ], 404);
        }

        return response()->json([
            'status' => 'success',
            'data' => $batch,
        ]);
    }

    // Admin: List all seed batches
    public function index(Request $request)
    {
        $this->authorizeAdmin($request);
        $batches = SeedBatch::with('crop:id,name_kh,name_en')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'status' => 'success',
            'data' => $batches,
        ]);
    }

    // Admin: Create a new seed batch
    public function store(Request $request)
    {
        $this->authorizeAdmin($request);

        $validated = $request->validate([
            'crop_id' => 'required|exists:crops,id',
            'batch_code' => 'required|string|max:100|unique:seed_batches,batch_code',
            'variety_name_kh' => 'required|string|max:255',
            'producer_name' => 'required|string|max:255',
            'origin_province' => 'required|string|max:100',
            'germination_rate' => 'required|numeric|min:0|max:100',
            'production_date' => 'required|date',
            'expiry_date' => 'required|date|after_or_equal:production_date',
            'is_authentic' => 'boolean',
        ]);

        $batch = SeedBatch::create($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'បង្កើតកូដគ្រាប់ពូជបានជោគជ័យ',
            'data' => $batch->load('crop:id,name_kh,name_en'),
        ], 201);
    }

    // Admin: Delete a seed batch
    public function destroy(Request $request, $id)
    {
        $this->authorizeAdmin($request);
        $batch = SeedBatch::findOrFail($id);
        $batch->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'លុបកូដគ្រាប់ពូជបានជោគជ័យ',
        ]);
    }
}
