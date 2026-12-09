<!DOCTYPE html>
<html lang="km">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Smart Agri Admin Portal')</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Kantumruy+Pro:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Kantumruy Pro', sans-serif;
            background-color: #F4F7F5;
        }
        .sidebar {
            min-height: 100vh;
            background: linear-gradient(180deg, #1B5E20 0%, #2E7D32 100%);
            color: #fff;
        }
        .sidebar .nav-link {
            color: rgba(255,255,255,0.85);
            border-radius: 10px;
            padding: 10px 14px;
            margin-bottom: 6px;
        }
        .sidebar .nav-link:hover, .sidebar .nav-link.active {
            background-color: rgba(255,255,255,0.18);
            color: #fff;
            font-weight: 600;
        }
        .btn-agri {
            background-color: #1B5E20;
            border-color: #1B5E20;
            color: #fff;
        }
        .btn-agri:hover {
            background-color: #144718;
            color: #fff;
        }
        @media print {
            .no-print { display: none !important; }
        }
    </style>
</head>
<body>
<div class="container-fluid">
    <div class="row">
        <nav class="col-md-3 col-lg-2 d-md-block sidebar p-3 no-print">
            <div class="d-flex align-items-center mb-4 px-2">
                <i class="bi bi-flower1 fs-3 me-2"></i>
                <div>
                    <div class="fw-bold fs-5">Smart Agri</div>
                    <small class="text-white-50">Admin Web Portal</small>
                </div>
            </div>
            <ul class="nav flex-column">
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.dashboard') || request()->routeIs('admin.crops.*') ? 'active' : '' }}" href="{{ route('admin.dashboard') }}">
                        <i class="bi bi-speedometer2 me-2"></i> ផ្ទាំងគ្រប់គ្រងដំណាំ
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.batches.*') ? 'active' : '' }}" href="{{ route('admin.batches.index') }}">
                        <i class="bi bi-qr-code me-2"></i> កូដគ្រាប់ពូជ & QR
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.users.*') ? 'active' : '' }}" href="{{ route('admin.users.index') }}">
                        <i class="bi bi-people me-2"></i> គ្រប់គ្រងអ្នកប្រើប្រាស់
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.reports.*') ? 'active' : '' }}" href="{{ route('admin.reports.index') }}">
                        <i class="bi bi-file-earmark-bar-graph me-2"></i> របាយការណ៍ & Export
                    </a>
                </li>
                <li class="nav-item mt-2">
                    <a class="nav-link border border-light border-opacity-25" href="{{ route('public.home') }}" target="_blank">
                        <i class="bi bi-box-arrow-up-right me-2"></i> មើលគេហទំព័រកសិករ
                    </a>
                </li>
            </ul>
            <hr class="border-light opacity-25 mt-4">
            <div class="px-2 small text-white-50 mb-2">{{ Auth::user()->name ?? 'Admin' }}</div>
            <form action="{{ route('admin.logout') }}" method="POST">
                @csrf
                <button type="submit" class="btn btn-outline-light btn-sm w-100">
                    <i class="bi bi-box-arrow-right me-1"></i> ចាកចេញ (Logout)
                </button>
            </form>
        </nav>

        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 py-4">
            @if(session('success'))
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>{{ session('success') }}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            @endif
            @if($errors->any())
                <div class="alert alert-danger">
                    <ul class="mb-0">
                        @foreach($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif

            @yield('content')
        </main>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
