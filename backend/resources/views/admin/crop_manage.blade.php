@extends('layouts.admin')

@section('title', 'គ្រប់គ្រងដំណាំ - ' . $crop->name_kh)

@section('content')
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <a href="{{ route('admin.dashboard') }}" class="text-decoration-none text-success small fw-bold">
            <i class="bi bi-arrow-left"></i> ត្រឡប់ទៅបញ្ជីដំណាំ
        </a>
        <h3 class="fw-bold mt-1 mb-0">{{ $crop->name_kh }} ({{ $crop->name_en }})</h3>
    </div>
</div>

<!-- Edit Crop Info Card -->
<div class="card border-0 shadow-sm rounded-4 mb-4">
    <div class="card-header bg-white fw-bold py-3">ព័ត៌មានទូទៅរបស់ដំណាំ</div>
    <div class="card-body">
        <form method="POST" action="{{ route('admin.crops.update', $crop->id) }}" enctype="multipart/form-data" class="row g-3">
            @csrf
            @method('PUT')
            <div class="col-md-4">
                <label class="form-label">ឈ្មោះ (ខ្មែរ) *</label>
                <input type="text" name="name_kh" value="{{ $crop->name_kh }}" class="form-control" required>
            </div>
            <div class="col-md-4">
                <label class="form-label">ឈ្មោះ (English) *</label>
                <input type="text" name="name_en" value="{{ $crop->name_en }}" class="form-control" required>
            </div>
            <div class="col-md-4">
                <label class="form-label">ឈ្មោះវិទ្យាសាស្ត្រ</label>
                <input type="text" name="scientific_name" value="{{ $crop->scientific_name }}" class="form-control">
            </div>
            <div class="col-md-6">
                <label class="form-label">ប្រភពទិន្នន័យ *</label>
                <input type="text" name="source_name" value="{{ $crop->source_name }}" class="form-control" required>
            </div>
            <div class="col-md-6">
                <label class="form-label">ផ្លាស់ប្តូររូបភាព (Upload New Photo)</label>
                <input type="file" name="image_file" accept="image/*" class="form-control">
            </div>
            <div class="col-12">
                <label class="form-label">សេចក្តីពិពណ៌នា *</label>
                <textarea name="description_kh" rows="3" class="form-control" required>{{ $crop->description_kh }}</textarea>
            </div>
            <div class="col-12 d-flex justify-content-between align-items-center">
                <div class="form-check form-switch">
                    <input class="form-check-input" type="checkbox" name="is_verified" value="1" id="verifiedEdit" {{ $crop->is_verified ? 'checked' : '' }}>
                    <label class="form-check-label fw-semibold" for="verifiedEdit">ទិន្នន័យផ្លូវការ (Verified)</label>
                </div>
                <button type="submit" class="btn btn-agri">រក្សាទុកការកែប្រែ</button>
            </div>
        </form>
    </div>
</div>

<div class="row g-4">
    <!-- Cultivation Guides Column -->
    <div class="col-lg-6">
        <div class="card border-0 shadow-sm rounded-4 h-100">
            <div class="card-header bg-white fw-bold py-3 d-flex justify-content-between align-items-center">
                <span><i class="bi bi-list-check text-success me-1"></i> ដំណាក់កាលដាំដុះ ({{ $crop->cultivationGuides->count() }})</span>
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('admin.guides.store', $crop->id) }}" class="bg-light p-3 rounded-3 mb-3">
                    @csrf
                    <div class="row g-2">
                        <div class="col-3">
                            <input type="number" name="step_order" value="{{ $crop->cultivationGuides->count() + 1 }}" class="form-control form-control-sm" placeholder="លំដាប់" required>
                        </div>
                        <div class="col-5">
                            <input type="text" name="stage_name_kh" class="form-control form-control-sm" placeholder="ឈ្មោះដំណាក់កាល *" required>
                        </div>
                        <div class="col-4">
                            <input type="number" name="duration_days" class="form-control form-control-sm" placeholder="រយៈពេល (ថ្ងៃ)">
                        </div>
                        <div class="col-12">
                            <textarea name="instructions_kh" rows="2" class="form-control form-control-sm" placeholder="ការណែនាំលម្អិត *" required></textarea>
                        </div>
                        <div class="col-12 text-end">
                            <button type="submit" class="btn btn-sm btn-agri">+ បន្ថែមជំហាន</button>
                        </div>
                    </div>
                </form>

                @foreach($crop->cultivationGuides as $guide)
                    <div class="border rounded-3 p-3 mb-2 d-flex justify-content-between align-items-start">
                        <div>
                            <span class="badge bg-success me-1">ជំហាន {{ $guide->step_order }}</span>
                            <strong>{{ $guide->stage_name_kh }}</strong>
                            @if($guide->duration_days)
                                <small class="text-muted">({{ $guide->duration_days }} ថ្ងៃ)</small>
                            @endif
                            <p class="small text-muted mb-0 mt-1">{{ $guide->instructions_kh }}</p>
                        </div>
                        <form method="POST" action="{{ route('admin.guides.destroy', $guide->id) }}">
                            @csrf
                            @method('DELETE')
                            <button class="btn btn-sm text-danger"><i class="bi bi-x-lg"></i></button>
                        </form>
                    </div>
                @endforeach
            </div>
        </div>
    </div>

    <!-- Pests & Diseases Column -->
    <div class="col-lg-6">
        <div class="card border-0 shadow-sm rounded-4 h-100">
            <div class="card-header bg-white fw-bold py-3">
                <i class="bi bi-bug text-danger me-1"></i> សត្វល្អិត និងជំងឺ ({{ $crop->pestsDiseases->count() }})
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('admin.pests.store', $crop->id) }}" class="bg-light p-3 rounded-3 mb-3">
                    @csrf
                    <div class="row g-2">
                        <div class="col-4">
                            <select name="type" class="form-select form-select-sm">
                                <option value="pest">សត្វល្អិត (Pest)</option>
                                <option value="disease">ជំងឺ (Disease)</option>
                            </select>
                        </div>
                        <div class="col-8">
                            <input type="text" name="name_kh" class="form-control form-control-sm" placeholder="ឈ្មោះសត្វល្អិត ឬជំងឺ *" required>
                        </div>
                        <div class="col-12">
                            <input type="text" name="symptoms_kh" class="form-control form-control-sm" placeholder="រោគសញ្ញា *" required>
                        </div>
                        <div class="col-6">
                            <input type="text" name="prevention_kh" class="form-control form-control-sm" placeholder="វិធីការពារ *" required>
                        </div>
                        <div class="col-6">
                            <input type="text" name="treatment_kh" class="form-control form-control-sm" placeholder="វិធីព្យាបាល *" required>
                        </div>
                        <div class="col-12 text-end">
                            <button type="submit" class="btn btn-sm btn-agri">+ បន្ថែមសត្វល្អិត/ជំងឺ</button>
                        </div>
                    </div>
                </form>

                @foreach($crop->pestsDiseases as $item)
                    <div class="border rounded-3 p-3 mb-2 d-flex justify-content-between align-items-start">
                        <div>
                            <span class="badge {{ $item->type === 'pest' ? 'bg-warning text-dark' : 'bg-danger' }} me-1">
                                {{ $item->type === 'pest' ? 'សត្វល្អិត' : 'ជំងឺ' }}
                            </span>
                            <strong>{{ $item->name_kh }}</strong>
                            <div class="small text-muted mt-1"><strong>រោគសញ្ញា៖</strong> {{ $item->symptoms_kh }}</div>
                            <div class="small text-muted"><strong>ព្យាបាល៖</strong> {{ $item->treatment_kh }}</div>
                        </div>
                        <form method="POST" action="{{ route('admin.pests.destroy', $item->id) }}">
                            @csrf
                            @method('DELETE')
                            <button class="btn btn-sm text-danger"><i class="bi bi-x-lg"></i></button>
                        </form>
                    </div>
                @endforeach
            </div>
        </div>
    </div>
</div>
@endsection
