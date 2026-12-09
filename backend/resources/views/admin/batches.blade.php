@extends('layouts.admin')

@section('title', 'កូដគ្រាប់ពូជ & QR Code - Smart Agri')

@section('content')
<div class="d-flex justify-content-between align-items-center mb-4 no-print">
    <div>
        <h3 class="fw-bold mb-0">ប្រព័ន្ធតាមដានប្រភពគ្រាប់ពូជ (Seed Traceability QR)</h3>
        <p class="text-muted small mb-0">បង្កើតកូដគ្រាប់ពូជ និងបោះពុម្ព QR Code សម្រាប់បិទលើកញ្ចប់គ្រាប់ពូជ</p>
    </div>
    <div>
        <button onclick="window.print()" class="btn btn-outline-success me-2">
            <i class="bi bi-printer me-1"></i> បោះពុម្ព QR Labels
        </button>
        <button class="btn btn-agri" data-bs-toggle="modal" data-bs-target="#addBatchModal">
            <i class="bi bi-qr-code me-1"></i> បង្កើតកូដថ្មី
        </button>
    </div>
</div>

<div class="row g-3">
    @forelse($batches as $batch)
        <div class="col-md-6 col-lg-4">
            <div class="card border-0 shadow-sm rounded-4 p-3 h-100">
                <div class="d-flex align-items-center">
                    <div id="qr-{{ $batch->id }}" class="p-2 bg-white border rounded-3 me-3"></div>
                    <div class="flex-grow-1">
                        <span class="badge bg-success-subtle text-success mb-1">{{ $batch->batch_code }}</span>
                        <h6 class="fw-bold mb-1">{{ $batch->variety_name_kh }}</h6>
                        <div class="small text-muted">ដំណាំ៖ {{ $batch->crop->name_kh ?? '' }}</div>
                        <div class="small text-muted">អត្រាដំណុះ៖ <strong>{{ $batch->germination_rate }}%</strong></div>
                        <div class="small text-muted">ផុតកំណត់៖ {{ $batch->expiry_date }}</div>
                    </div>
                </div>
                <div class="d-flex justify-content-between align-items-center border-top mt-3 pt-2 no-print">
                    <small class="text-muted">{{ $batch->producer_name }}</small>
                    <form method="POST" action="{{ route('admin.batches.destroy', $batch->id) }}" onsubmit="return confirm('លុបកូដគ្រាប់ពូជនេះ?');">
                        @csrf
                        @method('DELETE')
                        <button class="btn btn-sm text-danger"><i class="bi bi-trash"></i></button>
                    </form>
                </div>
            </div>
        </div>
    @empty
        <div class="col-12">
            <div class="card border-0 shadow-sm rounded-4 p-5 text-center text-muted">
                មិនទាន់មានកូដគ្រាប់ពូជនៅឡើយទេ។ ចុច "បង្កើតកូដថ្មី" ដើម្បីចាប់ផ្តើម។
            </div>
        </div>
    @endforelse
</div>

<!-- Create Batch Modal -->
<div class="modal fade no-print" id="addBatchModal" tabindex="-1">
    <div class="modal-dialog">
        <form class="modal-content rounded-4" method="POST" action="{{ route('admin.batches.store') }}">
            @csrf
            <div class="modal-header">
                <h5 class="modal-title fw-bold">បង្កើតកូដគ្រាប់ពូជថ្មី</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body row g-3">
                <div class="col-12">
                    <label class="form-label">ជ្រើសរើសដំណាំ *</label>
                    <select name="crop_id" class="form-select" required>
                        @foreach($crops as $c)
                            <option value="{{ $c->id }}">{{ $c->name_kh }} ({{ $c->name_en }})</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label">លេខកូដ Batch Code *</label>
                    <input type="text" name="batch_code" value="NUBB-{{ date('Y') }}-{{ rand(100,999) }}" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">អត្រាដំណុះ (%) *</label>
                    <input type="number" step="0.1" name="germination_rate" value="93.5" class="form-control" required>
                </div>
                <div class="col-12">
                    <label class="form-label">ឈ្មោះពូជដំណាំ *</label>
                    <input type="text" name="variety_name_kh" placeholder="ឧ. ពូជពោតកូនកាត់ NUBB-H1" class="form-control" required>
                </div>
                <div class="col-md-7">
                    <label class="form-label">ប្រភពផលិត *</label>
                    <input type="text" name="producer_name" value="NUBB Seed Lab" class="form-control" required>
                </div>
                <div class="col-md-5">
                    <label class="form-label">ខេត្ត *</label>
                    <input type="text" name="origin_province" value="Battambang" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">ថ្ងៃផលិត *</label>
                    <input type="date" name="production_date" value="{{ date('Y-m-d') }}" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">ថ្ងៃផុតកំណត់ *</label>
                    <input type="date" name="expiry_date" value="{{ date('Y-m-d', strtotime('+1 year')) }}" class="form-control" required>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light" data-bs-dismiss="modal">បោះបង់</button>
                <button type="submit" class="btn btn-agri">បង្កើត QR Code</button>
            </div>
        </form>
    </div>
</div>

<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        @foreach($batches as $batch)
            new QRCode(document.getElementById("qr-{{ $batch->id }}"), {
                text: "{{ $batch->batch_code }}",
                width: 96,
                height: 96,
                colorDark: "#1B5E20",
                colorLight: "#ffffff"
            });
        @endforeach
    });
</script>
@endsection
