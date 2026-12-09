<!DOCTYPE html>
<html lang="km">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Smart Agri Cambodia - ប្រព័ន្ធកសិកម្មឆ្លាតវៃ')</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Kantumruy+Pro:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Kantumruy Pro', sans-serif; background-color: #F4F7F5; }
        .navbar-agri { background-color: #1B5E20; }
        .btn-agri { background-color: #1B5E20; border-color: #1B5E20; color: #fff; }
        .btn-agri:hover { background-color: #144718; color: #fff; }
        .crop-card { transition: transform 0.15s ease, box-shadow 0.15s ease; }
        .crop-card:hover { transform: translateY(-4px); box-shadow: 0 10px 24px rgba(0,0,0,0.08) !important; }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">
<nav class="navbar navbar-expand-lg navbar-dark navbar-agri sticky-top shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold d-flex align-items-center" href="{{ route('public.home') }}">
            <i class="bi bi-flower1 fs-4 me-2"></i> Smart Agri Cambodia
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#publicNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="publicNav">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('public.home') ? 'active fw-bold' : '' }}" href="{{ route('public.home') }}">
                        <i class="bi bi-grid me-1"></i> បញ្ជីដំណាំ
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('public.verify') ? 'active fw-bold' : '' }}" href="{{ route('public.verify') }}">
                        <i class="bi bi-qr-code-scan me-1"></i> ផ្ទៀងផ្ទាត់គ្រាប់ពូជ
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('public.my_farm') ? 'active fw-bold' : '' }}" href="{{ route('public.my_farm') }}">
                        <i class="bi bi-calendar2-check me-1"></i> កសិដ្ឋានរបស់ខ្ញុំ (My Farm)
                    </a>
                </li>
            </ul>

            <div class="d-flex align-items-center gap-2">
                @auth
                    <span class="text-white small me-1"><i class="bi bi-person-circle"></i> {{ Auth::user()->name }}</span>
                    @if(Auth::user()->role === 'admin')
                        <a href="{{ route('admin.dashboard') }}" class="btn btn-warning btn-sm rounded-pill fw-bold">Admin Dashboard</a>
                    @endif
                    <form action="{{ route('admin.logout') }}" method="POST" class="d-inline">
                        @csrf
                        <button class="btn btn-outline-light btn-sm rounded-pill">ចាកចេញ</button>
                    </form>
                @else
                    <a href="{{ route('login') }}" class="btn btn-light text-success fw-bold btn-sm rounded-pill px-3">
                        <i class="bi bi-person me-1"></i> គណនីកសិករ
                    </a>
                    <a href="{{ route('admin.login') }}" class="btn btn-outline-light btn-sm rounded-pill px-3">
                        Admin
                    </a>
                @endauth
            </div>
        </div>
    </div>
</nav>

<main class="flex-grow-1">
    @yield('content')
</main>

<footer class="bg-white border-top py-4 mt-5">
    <div class="container text-center text-muted small">
        <div class="fw-bold text-success mb-1">Smart Seed Traceability & Agricultural Advisory System</div>
        <div>អភិវឌ្ឍសម្រាប់កសិករកម្ពុជា និងការសិក្សាស្រាវជ្រាវ • Battambang, Cambodia</div>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
