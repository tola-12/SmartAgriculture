@extends('layouts.public')

@section('content')
<div class="py-5 text-white" style="background: linear-gradient(135deg, #1B5E20 0%, #388E3C 100%);">
    <div class="container">
        <div class="row align-items-center g-4">
            <div class="col-lg-8">
                <span class="badge bg-white text-success rounded-pill px-3 py-2 mb-2">មគ្គុទ្ទេសក៍កសិកម្ម & គ្រាប់ពូជសុទ្ធ</span>
                <h1 class="fw-bold display-6">ស្វែងរកបច្ចេកទេសដាំដុះ និងពិនិត្យប្រភពគ្រាប់ពូជ</h1>
                <p class="lead opacity-90 mb-4">ទិន្នន័យកសិកម្មផ្លូវការ វិធីការពារសត្វល្អិត និងប្រព័ន្ធផ្ទៀងផ្ទាត់កូដគ្រាប់ពូជសម្រាប់កសិករកម្ពុជា។</p>
                <form method="GET" action="{{ route('public.home') }}" class="row g-2">
                    <div class="col-md-7">
                        <input type="text" name="search" value="{{ request('search') }}" class="form-control form-control-lg rounded-pill px-4" placeholder="ស្វែងរកដំណាំ (ឧ. ស្រូវ, Rice, ពោត)...">
                    </div>
                    <div class="col-md-auto">
                        <button type="submit" class="btn btn-warning btn-lg rounded-pill px-4 fw-bold">
                            <i class="bi bi-search me-1"></i> ស្វែងរក
                        </button>
                    </div>
                </form>
            </div>
            <div class="col-lg-4 text-lg-end">
                <div class="bg-white text-dark rounded-4 p-4 shadow-sm text-start">
                    <div class="fw-bold text-success mb-1"><i class="bi bi-qr-code-scan me-1"></i> មានកូដគ្រាប់ពូជ?</div>
                    <p class="small text-muted mb-3">បញ្ចូលលេខកូដ Batch Code លើកញ្ចប់គ្រាប់ពូជដើម្បីពិនិត្យអត្រាដំណុះ និងប្រភពផលិត។</p>
                    <a href="{{ route('public.verify') }}" class="btn btn-agri w-100 rounded-pill">ផ្ទៀងផ្ទាត់គ្រាប់ពូជឥឡូវនេះ</a>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="container my-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
        <h4 class="fw-bold mb-0">បញ្ជីដំណាំកសិកម្ម ({{ $crops->count() }})</h4>
        <div class="btn-group">
            <a href="{{ route('public.home', ['search' => request('search')]) }}" class="btn btn-sm {{ !request('filter') ? 'btn-agri' : 'btn-outline-success' }}">ទាំងអស់</a>
            <a href="{{ route('public.home', ['filter' => 'verified', 'search' => request('search')]) }}" class="btn btn-sm {{ request('filter') === 'verified' ? 'btn-agri' : 'btn-outline-success' }}">ផ្លូវការ (Verified)</a>
            <a href="{{ route('public.home', ['filter' => 'sample', 'search' => request('search')]) }}" class="btn btn-sm {{ request('filter') === 'sample' ? 'btn-agri' : 'btn-outline-success' }}">ទិន្នន័យសាកល្បង</a>
        </div>
    </div>

    <div class="row g-4">
        @forelse($crops as $crop)
            <div class="col-md-6 col-lg-4">
                <div class="card border-0 shadow-sm rounded-4 h-100 overflow-hidden crop-card">
                    @if($crop->image_url)
                        <img src="{{ $crop->image_url }}" class="card-img-top object-fit-cover" style="height: 180px;" alt="{{ $crop->name_en }}">
                    @else
                        <div class="d-flex align-items-center justify-content-center text-white" style="height: 180px; background: linear-gradient(135deg, #2E7D32, #66BB6A);">
                            <i class="bi bi-spa display-4"></i>
                        </div>
                    @endif
                    <div class="card-body d-flex flex-column">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <h5 class="fw-bold mb-0">{{ $crop->name_kh }} ({{ $crop->name_en }})</h5>
                            @if($crop->is_verified)
                                <span class="badge bg-success-subtle text-success"><i class="bi bi-patch-check-fill"></i> Verified</span>
                            @else
                                <span class="badge bg-warning-subtle text-warning-emphasis">Sample</span>
                            @endif
                        </div>
                        @if($crop->scientific_name)
                            <div class="small text-muted fst-italic mb-2">{{ $crop->scientific_name }}</div>
                        @endif
                        <p class="text-muted small flex-grow-1">{{ Str::limit($crop->description_kh, 115) }}</p>
                        <div class="d-flex justify-content-between align-items-center pt-2 border-top small text-muted">
                            <span><i class="bi bi-list-ol text-success"></i> {{ $crop->cultivation_guides_count }} ជំហាន</span>
                            <span><i class="bi bi-bug text-danger"></i> {{ $crop->pests_diseases_count }} សត្វល្អិត/ជំងឺ</span>
                        </div>
                        <a href="{{ route('public.crops.show', $crop->id) }}" class="btn btn-outline-success rounded-pill w-100 mt-3 fw-semibold">
                            មើលបច្ចេកទេសដាំដុះ <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                </div>
            </div>
        @empty
            <div class="col-12 text-center py-5 text-muted">រកមិនឃើញទិន្នន័យដំណាំដែលអ្នកស្វែងរកទេ។</div>
        @endforelse
    </div>
</div>
@endsection
