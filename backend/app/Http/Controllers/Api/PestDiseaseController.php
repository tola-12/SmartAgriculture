<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Crop;
use App\Models\PestDisease;
use Illuminate\Http\Request;

class PestDiseaseController extends Controller
{
    public function store(Request $request, string $cropId)
    {
        $crop = Crop::findOrFail($cropId);

        $validated = $request->validate($this->rules());

        $pestDisease = $crop->pestsDiseases()->create($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'បន្ថែមទិន្នន័យសត្វល្អិត/ជំងឺបានជោគជ័យ',
            'data' => $pestDisease,
        ], 201);
    }

    public function update(Request $request, string $id)
    {
        $pestDisease = PestDisease::findOrFail($id);

        $validated = $request->validate($this->rules(isUpdate: true));

        $pestDisease->update($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'កែប្រែទិន្នន័យសត្វល្អិត/ជំងឺបានជោគជ័យ',
            'data' => $pestDisease,
        ]);
    }

    public function destroy(string $id)
    {
        $pestDisease = PestDisease::findOrFail($id);
        $pestDisease->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'លុបទិន្នន័យសត្វល្អិត/ជំងឺបានជោគជ័យ',
        ]);
    }

    private function rules(bool $isUpdate = false): array
    {
        $required = $isUpdate ? 'sometimes|required' : 'required';

        return [
            'name_kh' => "$required|string|max:255",
            'type' => "$required|in:pest,disease",
            'symptoms_kh' => "$required|string",
            'prevention_kh' => "$required|string",
            'treatment_kh' => "$required|string",
        ];
    }
}
