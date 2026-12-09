@extends('layouts.admin')

@section('title', 'ផ្ទាំងគ្រប់គ្រងដំណាំ - Smart Agri')

@section('content')
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h3 class="fw-bold mb-0">ផ្ទាំងគ្រប់គ្រងទិន្នន័យកសិកម្ម</h3>
        <p class="text-muted small mb-0">ភ្ជាប់ដោយផ្ទាល់ជាមួយកម្មវិធីទូរស័ព្ទ Smart Agri Mobile</p>
    </div>
    <button class="btn btn-agri" data-bs-toggle="modal" data-bs-target="#addCropModal">
        <i class="bi bi-plus-circle me-1"></i> បន្ថែមដំណាំថ្មី
    </button>
</div>

<!-- KPI Row -->
<div class="row g-3 mb-4">
    <div class="col-md-3">
        <div class="card border-0 shadow-sm rounded-4 p-3">
            <div class="text-muted small">ដំណាំសរុប</div>
            <div class="fs-3 fw-bold text-success">{{ $stats['total_crops'] }}</div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card border-0 shadow-sm rounded-4 p-3">
            <div class="text-muted small">ទិន្នន័យផ្លូវការ (Verified)</div>
            <div class="fs-3 fw-bold text-primary">{{ $stats['verified_crops'] }}</div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card border-0 shadow-sm rounded-4 p-3">
            <div class="text-muted small">កូដគ្រាប់ពូជ (Seed Batches)</div>
            <div class="fs-3 fw-bold text-warning">{{ $stats['total_batches'] }}</div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card border-0 shadow-sm rounded-4 p-3">
            <div class="text-muted small">គណនីកសិករ</div>
            <div class="fs-3 fw-bold text-dark">{{ $stats['total_farmers'] }}</div>
        </div>
    </div>
</div>

<!-- Crops Table -->
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <div class="table-responsive">
            <table class="table table-hover align-middle">
                <thead class="table-light">
                    <tr>
                        <th>រូបភាព</th>
                        <th>ឈ្មោះដំណាំ</th>
                        <th>ស្ថានភាព</th>
                        <th>ដំណាក់កាល</th>
                        <th>សត្វល្អិត/ជំងឺ</th>
                        <th>កូដគ្រាប់ពូជ</th>
                        <th class="text-end">សកម្មភាព</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($crops as $crop)
                        <tr>
                            <td>
                                @if($crop->image_url)
                                    <img src="{{ $crop->image_url }}" class="rounded-3 object-fit-cover" width="54" height="42" alt="">
                                @else
                                    <div class="bg-success-subtle text-success rounded-3 d-flex align-items-center justify-content-center" style="width:54px;height:42px;">
                                        <i class="bi bi-flower2"></i>
                                    </div>
                                @endif
                            </td>
                            <td>
                                <div class="fw-bold">{{ $crop->name_kh }} ({{ $crop->name_en }})</div>
                                <small class="text-muted fst-italic">{{ $crop->scientific_name }}</small>
                            </td>
                            <td>
                                @if($crop->is_verified)
                                    <span class="badge bg-success-subtle text-success">Verified</span>
                                @else
                                    <span class="badge bg-warning-subtle text-warning-emphasis">Sample</span>
                                @endif
                            </td>
                            <td><span class="badge bg-light text-dark border">{{ $crop->cultivation_guides_count }} ជំហាន</span></td>
                            <td><span class="badge bg-light text-dark border">{{ $crop->pests_diseases_count }} មុខ</span></td>
                            <td><span class="badge bg-info-subtle text-info-emphasis">{{ $crop->seed_batches_count }} កូដ</span></td>
                            <td class="text-end">
                                <a href="{{ route('admin.crops.manage', $crop->id) }}" class="btn btn-sm btn-outline-success me-1">
                                    <i class="bi bi-sliders"></i> គ្រប់គ្រង
                                </a>
                                <form action="{{ route('admin.crops.destroy', $crop->id) }}" method="POST" class="d-inline" onsubmit="return confirm('តើអ្នកពិតជាចង់លុបដំណាំនេះមែនទេ?');">
                                    @csrf
                                    @method('DELETE')
                                    <button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="7" class="text-center text-muted py-4">មិនទាន់មានទិន្នន័យដំណាំទេ។</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- Add Crop Modal -->
<div class="modal fade" id="addCropModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <form class="modal-content rounded-4" method="POST" action="{{ route('admin.crops.store') }}" enctype="multipart/form-data">
            @csrf
            <div class="modal-header">
                <h5 class="modal-title fw-bold">បន្ថែមដំណាំថ្មី</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body row g-3">
                <div class="col-md-6">
                    <label class="form-label">ឈ្មោះដំណាំ (ខ្មែរ) *</label>
                    <input type="text" name="name_kh" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">ឈ្មោះដំណាំ (English) *</label>
                    <input type="text" name="name_en" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">ឈ្មោះវិទ្យាសាស្ត្រ</label>
                    <input type="text" name="scientific_name" class="form-control">
                </div>
                <div class="col-md-6">
                    <label class="form-label">ប្រភពទិន្នន័យ *</label>
                    <input type="text" name="source_name" value="Battambang Provincial Department of Agriculture" class="form-control" required>
                </div>
                <div class="col-md-12">
                    <label class="form-label">បញ្ចូលរូបភាពដំណាំ (Upload Photo)</label>
                    <input type="file" name="image_file" accept="image/*" class="form-control">
                </div>
                <div class="col-md-12">
                    <label class="form-label">សេចក្តីពិពណ៌នា *</label>
                    <textarea name="description_kh" rows="3" class="form-control" required></textarea>
                </div>
                <div class="col-12">
                    <div class="form-check form-switch">
                        <input class="form-check-input" type="checkbox" name="is_verified" value="1" id="isVerifiedSwitch" checked>
                        <label class="form-check-label fw-semibold" for="isVerifiedSwitch">ទិន្នន័យផ្លូវការ (Verified Source)</label>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">បោះបង់</button>
                <button type="submit" class="btn btn-agri">រក្សាទុក</button>
            </div>
        </form>
    </div>
</div>
@endsection
