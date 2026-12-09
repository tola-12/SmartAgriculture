<!DOCTYPE html>
<html lang="km">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Smart Agri</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Kantumruy+Pro:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Kantumruy Pro', sans-serif;
            background: linear-gradient(135deg, #1B5E20 0%, #43A047 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
    </style>
</head>
<body>
<div class="card shadow-lg border-0 rounded-4 p-4" style="max-width: 420px; width: 100%;">
    <div class="text-center mb-4">
        <div class="badge bg-success-subtle text-success px-3 py-2 rounded-pill mb-2">SMART SEED & AGRI PORTAL</div>
        <h4 class="fw-bold text-dark">ចូលគ្រប់គ្រងប្រព័ន្ធ (Admin)</h4>
        <p class="text-muted small">ប្រើប្រាស់គណនីអ្នកគ្រប់គ្រងដើម្បីបន្ត</p>
    </div>

    @if($errors->any())
        <div class="alert alert-danger py-2 small">{{ $errors->first() }}</div>
    @endif

    <form method="POST" action="{{ route('admin.login.post') }}">
        @csrf
        <div class="mb-3">
            <label class="form-label fw-semibold">អ៊ីមែល (Email)</label>
            <input type="email" name="email" value="{{ old('email', 'admin@smartagri.com') }}" class="form-control" required autofocus>
        </div>
        <div class="mb-3">
            <label class="form-label fw-semibold">ពាក្យសម្ងាត់ (Password)</label>
            <input type="password" name="password" class="form-control" required>
        </div>
        <button type="submit" class="btn btn-success w-100 py-2 fw-bold" style="background-color:#1B5E20;">
            ចូលប្រព័ន្ធ (Sign In)
        </button>
    </form>
</div>
</body>
</html>
