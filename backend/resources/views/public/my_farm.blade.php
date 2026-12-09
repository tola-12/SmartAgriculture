@extends('layouts.public')
@section('title', 'កសិដ្ឋានរបស់ខ្ញុំ - Smart Agri Cambodia')

@section('content')
<div class="container my-5">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3 class="fw-bold mb-0"><i class="bi bi-calendar2-check text-success me-2"></i>ផែនការដាំដុះរបស់ខ្ញុំ (My Farm Planner)</h3>
            <p class="text-muted small mb-0">ជ្រើសរើសដំណាំ និងថ្ងៃចាប់ផ្តើមដាំ ដើម្បីគណនាកាលវិភាគថែទាំដោយស្វ័យប្រវត្តិ</p>
        </div>
    </div>

    <div class="card border-0 shadow-sm rounded-4 p-4 mb-4">
        <div class="row g-3 align-items-end">
            <div class="col-md-5">
                <label class="form-label fw-bold">ជ្រើសរើសដំណាំ</label>
                <select id="cropSelect" class="form-select" onchange="generateSchedule()">
                    @foreach($crops as $c)
                        <option value="{{ $c->id }}">{{ $c->name_kh }} ({{ $c->name_en }})</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-bold">ថ្ងៃចាប់ផ្តើមដាំ (Planting Date)</label>
                <input type="date" id="plantDate" value="{{ date('Y-m-d') }}" class="form-control" onchange="generateSchedule()">
            </div>
            <div class="col-md-3">
                <button onclick="window.print()" class="btn btn-outline-success w-100">
                    <i class="bi bi-printer me-1"></i> បោះពុម្ពកាលវិភាគ
                </button>
            </div>
        </div>
    </div>

    <div id="scheduleTimeline" class="row g-3"></div>
</div>

<script>
const cropsData = @json($crops);

function generateSchedule() {
    const cropId = parseInt(document.getElementById('cropSelect').value);
    const startVal = document.getElementById('plantDate').value;
    const container = document.getElementById('scheduleTimeline');
    const crop = cropsData.find(c => c.id === cropId);

    if (!crop || !startVal || !crop.cultivation_guides.length) {
        container.innerHTML = '<div class="col-12"><div class="alert alert-light border">មិនទាន់មានទិន្នន័យជំហានដាំដុះសម្រាប់ដំណាំនេះទេ។</div></div>';
        return;
    }

    let cursor = new Date(startVal);
    container.innerHTML = crop.cultivation_guides.map(g => {
        const days = g.duration_days || 7;
        const stageStart = new Date(cursor);
        cursor.setDate(cursor.getDate() + days);
        const stageEnd = new Date(cursor);

        return `
        <div class="col-md-6">
            <div class="card border-0 shadow-sm rounded-4 p-3 h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="badge bg-success">ជំហាន ${g.step_order}</span>
                    <span class="small fw-bold text-primary">
                        <i class="bi bi-calendar-event me-1"></i> ${stageStart.toLocaleDateString('en-GB')} - ${stageEnd.toLocaleDateString('en-GB')}
                    </span>
                </div>
                <h5 class="fw-bold">${g.stage_name_kh}</h5>
                <p class="small text-muted mb-0">${g.instructions_kh}</p>
            </div>
        </div>`;
    }).join('');
}

document.addEventListener('DOMContentLoaded', generateSchedule);
</script>
@endsection
