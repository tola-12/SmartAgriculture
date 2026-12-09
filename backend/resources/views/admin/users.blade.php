@extends('layouts.admin')
@section('title', 'គ្រប់គ្រងអ្នកប្រើប្រាស់ - Smart Agri')

@section('content')
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h3 class="fw-bold mb-0">គ្រប់គ្រងអ្នកប្រើប្រាស់ និងសិទ្ធិ (Users & Roles)</h3>
        <p class="text-muted small mb-0">គ្រប់គ្រងគណនីកសិករ និងអ្នកគ្រប់គ្រងប្រព័ន្ធ</p>
    </div>
    <button class="btn btn-agri" data-bs-toggle="modal" data-bs-target="#addUserModal">
        <i class="bi bi-person-plus me-1"></i> បង្កើតគណនីថ្មី
    </button>
</div>

<div class="card border-0 shadow-sm rounded-4 mb-4 p-3">
    <form method="GET" class="row g-2">
        <div class="col-md-5">
            <input type="text" name="search" value="{{ request('search') }}" class="form-control" placeholder="ស្វែងរកឈ្មោះ ឬអ៊ីមែល...">
        </div>
        <div class="col-md-3">
            <select name="role" class="form-select">
                <option value="">គ្រប់តួនាទី (All Roles)</option>
                <option value="admin" {{ request('role') === 'admin' ? 'selected' : '' }}>Admin</option>
                <option value="farmer" {{ request('role') === 'farmer' ? 'selected' : '' }}>Farmer</option>
            </select>
        </div>
        <div class="col-md-auto">
            <button class="btn btn-agri">ស្វែងរក</button>
        </div>
    </form>
</div>

<div class="card border-0 shadow-sm rounded-4">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>ឈ្មោះ</th>
                    <th>អ៊ីមែល</th>
                    <th>តួនាទី (Role)</th>
                    <th>ថ្ងៃចុះឈ្មោះ</th>
                    <th class="text-end">ប្តូរសិទ្ធិ</th>
                </tr>
            </thead>
            <tbody>
                @foreach($users as $u)
                    <tr>
                        <td class="fw-bold">{{ $u->name }}</td>
                        <td>{{ $u->email }}</td>
                        <td>
                            <span class="badge {{ $u->role === 'admin' ? 'bg-success' : 'bg-secondary' }}">
                                {{ strtoupper($u->role) }}
                            </span>
                        </td>
                        <td class="small text-muted">{{ $u->created_at?->format('d/m/Y') }}</td>
                        <td class="text-end">
                            @if($u->id === Auth::id())
                                <span class="badge bg-light text-dark border">គណនីបច្ចុប្បន្ន</span>
                            @else
                                <form method="POST" action="{{ route('admin.users.role', $u->id) }}" class="d-inline">
                                    @csrf
                                    @method('PATCH')
                                    <button class="btn btn-sm btn-outline-success">
                                        {{ $u->role === 'admin' ? 'ប្តូរជា Farmer' : 'តំឡើងជា Admin' }}
                                    </button>
                                </form>
                            @endif
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>

<div class="modal fade" id="addUserModal" tabindex="-1">
    <div class="modal-dialog">
        <form class="modal-content rounded-4" method="POST" action="{{ route('admin.users.store') }}">
            @csrf
            <div class="modal-header">
                <h5 class="modal-title fw-bold">បង្កើតគណនីអ្នកប្រើប្រាស់ថ្មី</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body row g-3">
                <div class="col-12">
                    <label class="form-label">ឈ្មោះពេញ *</label>
                    <input type="text" name="name" class="form-control" required>
                </div>
                <div class="col-12">
                    <label class="form-label">អ៊ីមែល *</label>
                    <input type="email" name="email" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">ពាក្យសម្ងាត់ *</label>
                    <input type="password" name="password" class="form-control" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">តួនាទី *</label>
                    <select name="role" class="form-select">
                        <option value="farmer">Farmer (កសិករ)</option>
                        <option value="admin">Admin (អ្នកគ្រប់គ្រង)</option>
                    </select>
                </div>
            </div>
            <div class="modal-footer">
                <button type="submit" class="btn btn-agri">បង្កើតគណនី</button>
            </div>
        </form>
    </div>
</div>
@endsection
