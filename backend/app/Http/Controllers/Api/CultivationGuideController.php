<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Crop;
use App\Models\CultivationGuide;
use Illuminate\Http\Request;

class CultivationGuideController extends Controller
{
    public function store(Request $request, string $cropId)
    {
        $crop = Crop::findOrFail($cropId);

        $validated = $request->validate($this->rules());

        $guide = $crop->cultivationGuides()->create($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'បន្ថែមដំណាក់កាលដាំដុះបានជោគជ័យ',
            'data' => $guide,
        ], 201);
    }

    public function update(Request $request, string $id)
    {
        $guide = CultivationGuide::findOrFail($id);

        $validated = $request->validate($this->rules(isUpdate: true));

        $guide->update($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'កែប្រែដំណាក់កាលដាំដុះបានជោគជ័យ',
            'data' => $guide,
        ]);
    }

    public function destroy(string $id)
    {
        $guide = CultivationGuide::findOrFail($id);
        $guide->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'លុបដំណាក់កាលដាំដុះបានជោគជ័យ',
        ]);
    }

    private function rules(bool $isUpdate = false): array
    {
        $required = $isUpdate ? 'sometimes|required' : 'required';

        return [
            'stage_name_kh' => "$required|string|max:255",
            'step_order' => "$required|integer|min:1",
            'instructions_kh' => "$required|string",
            'duration_days' => 'nullable|integer|min:1',
        ];
    }
}
