@extends('layouts.public')
@section('title', 'គណនីកសិករ - Smart Agri Cambodia')

@section('content')
<div class="container my-5" style="max-width: 860px;">
    @if($errors->any())
        <div class="alert alert-danger">{{ $errors->first() }}</div>
    @endif
    <div class="row g-4">
        <div class="col-md-6">
            <div class="card border-0 shadow-sm rounded-4 p-4 h-100">
                <h4 class="fw-bold text-success mb-3">ចូលគណនីកសិករ (Login)</h4>
                <form method="POST" action="{{ route('public.login.post') }}">
                    @csrf
                    <div class="mb-3">
                        <label class="form-label">អ៊ីមែល</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">ពាក្យសម្ងាត់</label>
                        <input type="password" name="password" class="form-control" required>
                    </div>
                    <button class="btn btn-agri w-100 fw-bold">ចូលប្រើប្រាស់</button>
                </form>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card border-0 shadow-sm rounded-4 p-4 h-100">
                <h4 class="fw-bold mb-3">ចុះឈ្មោះគណនីថ្មី (Register)</h4>
                <form method="POST" action="{{ route('public.register.post') }}">
                    @csrf
                    <div class="mb-2">
                        <label class="form-label">ឈ្មោះកសិករ</label>
                        <input type="text" name="name" class="form-control" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">អ៊ីមែល</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">ពាក្យសម្ងាត់</label>
                        <input type="password" name="password" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">បញ្ជាក់ពាក្យសម្ងាត់</label>
                        <input type="password" name="password_confirmation" class="form-control" required>
                    </div>
                    <button class="btn btn-outline-success w-100 fw-bold">បង្កើតគណនី</button>
                </form>
            </div>
        </div>
    </div>
</div>
@endsection
