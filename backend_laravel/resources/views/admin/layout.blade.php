<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Admin Dashboard') - SafeDose BI</title>
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Lucide Icons -->
    <script src="https://unpkg.com/lucide@latest"></script>
    <style>
        :root {
            --sidebar-width: 260px;
            --primary-color: #2563eb;
            --bg-light: #f8fafc;
            --text-dark: #1e293b;
        }

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--bg-light);
            color: var(--text-dark);
            overflow-x: hidden;
        }

        /* Sidebar Styling */
        .sidebar {
            width: var(--sidebar-width);
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            background: #ffffff;
            border-right: 1px solid #e2e8f0;
            z-index: 1000;
            padding: 1.5rem;
            transition: all 0.3s;
        }

        .sidebar-brand {
            font-weight: 700;
            font-size: 1.25rem;
            color: var(--primary-color);
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 0.75rem 1rem;
            color: #64748b;
            border-radius: 0.5rem;
            margin-bottom: 0.5rem;
            transition: all 0.2s;
            font-weight: 500;
        }

        .nav-link:hover,
        .nav-link.active {
            background: #eff6ff;
            color: var(--primary-color);
        }

        /* Main Content Styling */
        .main-content {
            margin-left: var(--sidebar-width);
            padding: 2rem;
            min-height: 100vh;
        }

        .card {
            border-radius: 1rem;
            border: none;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
        }

        .header-section {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }

        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
            }

            .main-content {
                margin-left: 0;
            }

            .sidebar.active {
                transform: translateX(0);
            }
        }
    </style>
    @yield('styles')
</head>

<body>
    <aside class="sidebar" id="sidebar">
        <div class="sidebar-brand">
            <i data-lucide="shield-plus"></i>
            <span>SafeDose BI</span>
        </div>
        <nav class="nav flex-column">
            <a href="{{ route('admin.dashboard') }}"
                class="nav-link {{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">
                <i data-lucide="layout-dashboard"></i> Dashboard
            </a>
            <a href="{{ route('admin.reports') }}"
                class="nav-link {{ request()->routeIs('admin.reports') ? 'active' : '' }}">
                <i data-lucide="bar-chart-3"></i> Reports
            </a>
            <a href="#" class="nav-link">
                <i data-lucide="package"></i> Inventory
            </a>
            <a href="#" class="nav-link">
                <i data-lucide="users"></i> Team
            </a>
            <hr class="my-3 text-muted">
            <a href="#" class="nav-link">
                <i data-lucide="settings"></i> Settings
            </a>
        </nav>
    </aside>

    <main class="main-content">
        <div class="header-section">
            <h2 class="fw-bold">@yield('page_title')</h2>
            <div class="user-profile d-flex align-items-center gap-3">
                <div class="text-end d-none d-sm-block">
                    <div class="fw-semibold">Admin User</div>
                    <small class="text-muted">Super Admin</small>
                </div>
                <div class="bg-primary text-white rounded-circle d-flex align-items-center justify-content-center"
                    style="width: 40px; height: 40px;">
                    <i data-lucide="user" size="20"></i>
                </div>
            </div>
        </div>

        @yield('content')
    </main>

    <script>
        // Initialize Lucide Icons
        lucide.createIcons();
    </script>
    @yield('scripts')
</body>

</html>