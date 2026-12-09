@extends('layouts.admin')
@section('title', 'របាយការណ៍ & Export - Smart Agri')

@section('content')
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h3 class="fw-bold mb-0">របាយការណ៍ប្រព័ន្ធ និងទាញយកទិន្នន័យ</h3>
        <p class="text-muted small mb-0">ពិនិត្យកូដគ្រាប់ពូជជិតផុតកំណត់ និងទាញយកឯកសារ CSV សម្រាប់ Excel</p>
    </div>
    <a href="{{ route('admin.reports.export_batches') }}" class="btn btn-agri">
        <i class="bi bi-file-earmark-spreadsheet me-1"></i> Export Seed Batches (CSV)
    </a>
</div>

<div class="card border-0 shadow-sm rounded-4 mb-4">
    <div class="card-header bg-white fw-bold py-3 text-warning-emphasis">
        <i class="bi bi-exclamation-triangle-fill me-1"></i> កូដគ្រាប់ពូជជិតផុតកំណត់ក្នុងរយៈពេល ៦០ ថ្ងៃខាងមុខ ({{ $expiringSoon->count() }})
    </div>
    <div class="table-responsive">
        <table class="table align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>Batch Code</th>
                    <th>ដំណាំ</th>
                    <th>ពូជ</th>
                    <th>អត្រាដំណុះ</th>
                    <th>ថ្ងៃផុតកំណត់</th>
                </tr>
            </thead>
            <tbody>
                @forelse($expiringSoon as $b)
                    <tr>
                        <td><span class="badge bg-warning text-dark">{{ $b->batch_code }}</span></td>
                        <td>{{ $b->crop->name_kh ?? '' }}</td>
                        <td>{{ $b->variety_name_kh }}</td>
                        <td>{{ $b->germination_rate }}%</td>
                        <td class="text-danger fw-bold">{{ $b->expiry_date }}</td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="text-center text-muted py-4">គ្មានកូដគ្រាប់ពូជជិតផុតកំណត់ទេ។</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
