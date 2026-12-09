@extends('layouts.public')

@section('title', 'ផ្ទៀងផ្ទាត់ប្រភពគ្រាប់ពូជ - Smart Agri Cambodia')

@section('content')
<div class="container my-5" style="max-width: 680px;">
    <div class="card border-0 shadow-sm rounded-4 p-4">
        <div class="text-center mb-4">
            <div class="d-inline-flex p-3 rounded-circle bg-success-subtle text-success mb-2">
                <i class="bi bi-qr-code-scan fs-2"></i>
            </div>
            <h3 class="fw-bold">ផ្ទៀងផ្ទាត់ប្រភពគ្រាប់ពូជ (Seed Traceability)</h3>
            <p class="text-muted small">បញ្ចូលលេខកូដ Batch Code ដែលមានលើកញ្ចប់គ្រាប់ពូជ ដើម្បីពិនិត្យភាពត្រឹមត្រូវ</p>
        </div>

        <form method="GET" action="{{ route('public.verify') }}" class="input-group input-group-lg mb-3">
            <input type="text" name="code" value="{{ $code }}" class="form-control" placeholder="ឧ. NUBB-CORN-2026-001" required>
            <button class="btn btn-agri px-4 fw-bold" type="submit">ពិនិត្យកូដ</button>
        </form>

        <div class="mb-4">
            <a href="{{ route('public.verify', ['code' => 'NUBB-CORN-2026-001']) }}" class="badge bg-light text-dark border text-decoration-none p-2">
                <i class="bi bi-lightning-charge-fill text-warning"></i> សាកល្បងកូដ៖ NUBB-CORN-2026-001
            </a>
        </div>

        @if($notFound)
            <div class="alert alert-danger rounded-3">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                រកមិនឃើញលេខកូដ <strong>{{ $code }}</strong> ក្នុងប្រព័ន្ធទេ។ សូមប្រុងប្រយ័ត្នគ្រាប់ពូជក្លែងក្លាយ!
            </div>
        @endif

        @if($batch)
            <div class="border border-2 {{ $batch->is_authentic ? 'border-success bg-success-subtle' : 'border-danger bg-danger-subtle' }} rounded-4 p-4 bg-opacity-25">
                <div class="d-flex align-items-center mb-3">
                    @if($batch->is_authentic)
                        <i class="bi bi-patch-check-fill text-success fs-2 me-2"></i>
                        <div>
                            <h5 class="fw-bold text-success mb-0">គ្រាប់ពូជមានប្រភពត្រឹមត្រូវ (Verified Authentic)</h5>
                            <small class="text-muted">Batch Code: {{ $batch->batch_code }}</small>
                        </div>
                    @else
                        <i class="bi bi-shield-exclamation text-danger fs-2 me-2"></i>
                        <div>
                            <h5 class="fw-bold text-danger mb-0">ការព្រមាន៖ គ្រាប់ពូជមិនត្រឹមត្រូវ (Not Authentic)</h5>
                            <small class="text-muted">Batch Code: {{ $batch->batch_code }}</small>
                        </div>
                    @endif
                </div>
                <table class="table table-sm table-borderless mb-3">
                    <tr><td class="text-muted">ពូជដំណាំ៖</td><td class="fw-bold text-end">{{ $batch->variety_name_kh }}</td></tr>
                    <tr><td class="text-muted">ប្រភពផលិត៖</td><td class="fw-bold text-end">{{ $batch->producer_name }}</td></tr>
                    <tr><td class="text-muted">ខេត្ត/តំបន់៖</td><td class="fw-bold text-end">{{ $batch->origin_province }}</td></tr>
                    <tr><td class="text-muted">អត្រាដំណុះ៖</td><td class="fw-bold text-success text-end">{{ $batch->germination_rate }}%</td></tr>
                    <tr><td class="text-muted">ថ្ងៃផលិត៖</td><td class="fw-bold text-end">{{ $batch->production_date }}</td></tr>
                    <tr><td class="text-muted">ថ្ងៃផុតកំណត់៖</td><td class="fw-bold text-end">{{ $batch->expiry_date }}</td></tr>
                </table>
                @if($batch->crop)
                    <a href="{{ route('public.crops.show', $batch->crop->id) }}" class="btn btn-agri w-100 rounded-pill">
                        មើលបច្ចេកទេសដាំដុះ "{{ $batch->crop->name_kh }}"
                    </a>
                @endif
            </div>
        @endif
    </div>
</div>
@endsection
