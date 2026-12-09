@extends('layouts.public')

@section('title', $crop->name_kh . ' - Smart Agri Cambodia')

@section('content')
<div class="container my-4">
    <a href="{{ route('public.home') }}" class="text-decoration-none text-success fw-bold small">
        <i class="bi bi-arrow-left"></i> ត្រឡប់ទៅបញ្ជីដំណាំ
    </a>

    <div class="card border-0 shadow-sm rounded-4 overflow-hidden mt-3 mb-4">
        <div class="row g-0">
            <div class="col-md-4">
                @if($crop->image_url)
                    <img src="{{ $crop->image_url }}" class="w-100 h-100 object-fit-cover" style="min-height: 230px;" alt="">
                @else
                    <div class="h-100 d-flex align-items-center justify-content-center text-white" style="min-height: 230px; background: linear-gradient(135deg, #1B5E20, #43A047);">
                        <i class="bi bi-spa display-2"></i>
                    </div>
                @endif
            </div>
            <div class="col-md-8 p-4">
                <div class="d-flex align-items-center gap-2 mb-2">
                    @if($crop->is_verified)
                        <span class="badge bg-success"><i class="bi bi-patch-check-fill me-1"></i> ទិន្នន័យផ្លូវការ</span>
                    @else
                        <span class="badge bg-warning text-dark">ទិន្នន័យសាកល្បង</span>
                    @endif
                    <small class="text-muted">ប្រភព៖ {{ $crop->source_name }}</small>
                </div>
                <h2 class="fw-bold">{{ $crop->name_kh }} ({{ $crop->name_en }})</h2>
                @if($crop->scientific_name)
                    <p class="fst-italic text-muted mb-2">{{ $crop->scientific_name }}</p>
                @endif
                <p class="mb-0" style="line-height: 1.7;">{{ $crop->description_kh }}</p>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-lg-8">
            <ul class="nav nav-pills mb-3 gap-2" role="tablist">
                <li class="nav-item">
                    <button class="nav-link active fw-bold" data-bs-toggle="pill" data-bs-target="#tab-guides">
                        <i class="bi bi-list-check me-1"></i> បច្ចេកទេសដាំដុះ ({{ $crop->cultivationGuides->count() }})
                    </button>
                </li>
                <li class="nav-item">
                    <button class="nav-link fw-bold" data-bs-toggle="pill" data-bs-target="#tab-pests">
                        <i class="bi bi-bug me-1"></i> សត្វល្អិត និងជំងឺ ({{ $crop->pestsDiseases->count() }})
                    </button>
                </li>
            </ul>

            <div class="tab-content">
                <div class="tab-pane fade show active" id="tab-guides">
                    @forelse($crop->cultivationGuides as $guide)
                        <div class="card border-0 shadow-sm rounded-4 p-3 mb-3">
                            <div class="d-flex justify-content-between align-items-center mb-1">
                                <h5 class="fw-bold text-success mb-0">
                                    <span class="badge bg-success me-2">{{ $guide->step_order }}</span>{{ $guide->stage_name_kh }}
                                </h5>
                                @if($guide->duration_days)
                                    <span class="badge bg-success-subtle text-success">ប្រហែល {{ $guide->duration_days }} ថ្ងៃ</span>
                                @endif
                            </div>
                            <p class="mb-0 mt-2 text-secondary" style="line-height: 1.65;">{{ $guide->instructions_kh }}</p>
                        </div>
                    @empty
                        <div class="card border-0 shadow-sm rounded-4 p-4 text-muted">មិនទាន់មានទិន្នន័យណែនាំការដាំដុះទេ។</div>
                    @endforelse
                </div>

                <div class="tab-pane fade" id="tab-pests">
                    @forelse($crop->pestsDiseases as $item)
                        <div class="card border-0 shadow-sm rounded-4 p-3 mb-3">
                            <div class="d-flex align-items-center gap-2 mb-2">
                                <span class="badge {{ $item->type === 'pest' ? 'bg-warning text-dark' : 'bg-danger' }}">
                                    {{ $item->type === 'pest' ? 'សត្វល្អិត' : 'ជំងឺដំណាំ' }}
                                </span>
                                <h5 class="fw-bold mb-0">{{ $item->name_kh }}</h5>
                            </div>
                            <div class="small mb-1"><strong class="text-warning-emphasis">រោគសញ្ញា៖</strong> {{ $item->symptoms_kh }}</div>
                            <div class="small mb-1"><strong class="text-success">វិធីការពារ៖</strong> {{ $item->prevention_kh }}</div>
                            <div class="small"><strong class="text-primary">វិធីព្យាបាល៖</strong> {{ $item->treatment_kh }}</div>
                        </div>
                    @empty
                        <div class="card border-0 shadow-sm rounded-4 p-4 text-muted">មិនទាន់មានទិន្នន័យសត្វល្អិត ឬជំងឺទេ។</div>
                    @endforelse
                </div>
            </div>
        </div>

        <!-- Seed & Fertilizer Calculator Sidebar -->
        <div class="col-lg-4">
            <div class="card border-0 shadow-sm rounded-4 p-4">
                <h5 class="fw-bold text-success mb-1"><i class="bi bi-calculator me-1"></i> គណនាគ្រាប់ពូជ & ជី</h5>
                <p class="small text-muted mb-3">បញ្ចូលទំហំផ្ទៃដីដាំដុះរបស់អ្នក</p>
                <div class="input-group mb-3">
                    <input type="number" id="landArea" value="1" min="0.1" step="0.1" class="form-control" oninput="calcAgri()">
                    <select id="landUnit" class="form-select" style="max-width: 125px;" onchange="calcAgri()">
                        <option value="ha">ហិកតា (Ha)</option>
                        <option value="are">អា (Are)</option>
                    </select>
                </div>
                <div class="bg-success-subtle rounded-3 p-3 small">
                    <div class="d-flex justify-content-between mb-2">
                        <span>គ្រាប់ពូជត្រូវការ៖</span>
                        <strong class="text-success" id="resSeed">20.0 kg</strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span>ជីទ្រាប់បាត (NPK)៖</span>
                        <strong class="text-success" id="resNpk">150.0 kg</strong>
                    </div>
                    <div class="d-flex justify-content-between">
                        <span>ជីបំប៉ន (Urea)៖</span>
                        <strong class="text-success" id="resUrea">100.0 kg</strong>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
function calcAgri() {
    const val = parseFloat(document.getElementById('landArea').value) || 0;
    const unit = document.getElementById('landUnit').value;
    const ha = unit === 'ha' ? val : val / 100;
    document.getElementById('resSeed').innerText = (ha * 20).toFixed(1) + ' kg';
    document.getElementById('resNpk').innerText = (ha * 150).toFixed(1) + ' kg';
    document.getElementById('resUrea').innerText = (ha * 100).toFixed(1) + ' kg';
}
</script>
@endsection
