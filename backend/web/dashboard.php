<?php
session_start();
// Enable error reporting
error_reporting(E_ALL);
ini_set('display_errors', 1);

if (!isset($_SESSION['role'])) {
    header("Location: index.php");
    exit();
}
require '../connect.php';

$role = $_SESSION['role'];
$name = $_SESSION['user'];

$status_filter = $_GET['status'] ?? '';
$gov_filter = $_GET['governorate'] ?? '';

$pharmacy_gov = null;
$pharmacy_city = null;

if ($role == 'pharmacy') {
    $p_id = $_SESSION['id'];
    $p_res = $conn->query("SELECT lat, lng, governorate, city FROM pharmacies WHERE id = '$p_id'");
    if ($p_res && $p_row = $p_res->fetch_assoc()) {
        $pharmacy_lat = $p_row['lat'];
        $pharmacy_lng = $p_row['lng'];
        $pharmacy_gov = $p_row['governorate'];
        $pharmacy_city = $p_row['city'];
    }
}

$sql = "SELECT orders.*, users.name as user_name, users.phone as user_phone, users.email as user_email, 
         COALESCE(NULLIF(orders.governorate, ''), users.governorate) as user_gov, 
         COALESCE(NULLIF(orders.city, ''), users.city) as user_city ";

if ($role == 'pharmacy' && isset($pharmacy_lat) && isset($pharmacy_lng)) {
    // Haversine formula to calculate distance
    $sql .= ", (6371 * acos(cos(radians($pharmacy_lat)) * cos(radians(orders.lat)) * cos(radians(orders.lng) - radians($pharmacy_lng)) + sin(radians($pharmacy_lat)) * sin(radians(orders.lat)))) AS distance ";
}

$sql .= " FROM orders 
         JOIN users ON orders.user_id = users.id";

$where_clauses = [];
if ($status_filter) {
    $where_clauses[] = "orders.status = '$status_filter'";
}
if ($gov_filter) {
    $where_clauses[] = "(orders.governorate = '$gov_filter' OR (orders.governorate = '' AND users.governorate = '$gov_filter'))";
}

if ($role == 'pharmacy') {
    if ($pharmacy_gov) {
        $where_clauses[] = "(orders.governorate = '$pharmacy_gov' OR (orders.governorate = '' AND users.governorate = '$pharmacy_gov'))";
    }
    if ($pharmacy_city) {
        $where_clauses[] = "(orders.city = '$pharmacy_city' OR (orders.city = '' AND users.city = '$pharmacy_city'))";
    }
}

if ($role == 'pharmacy' && $pharmacy_lat && $pharmacy_lng) {
    // Show all orders, sorted by distance (no distance limit)
}

if (!empty($where_clauses)) {
    $sql .= " WHERE " . implode(" AND ", $where_clauses);
}

if ($role == 'pharmacy' && $pharmacy_lat && $pharmacy_lng) {
    $sql .= " ORDER BY distance ASC, created_at DESC";
} else {
    $sql .= " ORDER BY created_at DESC";
}

$result = $conn->query($sql);
if (!$result) {
    die("خطأ في قاعدة البيانات: " . $conn->error . " <br> SQL: " . $sql);
}
?>
<!DOCTYPE html>
<html lang="ar" dir="rtl">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>لوحة التحكم - <?php echo ucfirst($role); ?></title>
    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Outfit:wght@400;500;600;700;800&family=Cairo:wght@400;600;700&display=swap" rel="stylesheet">
    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <!-- Custom Premium CSS -->
    <link rel="stylesheet" href="css/dashboard_premium.css">
    <style>
        body { font-family: 'Cairo', 'Inter', sans-serif; }
    </style>
</head>

<body>
    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="sidebar-logo">
            <i class="bi bi-recycle"></i>
            <span>مد سيكل</span>
        </div>
        
        <nav class="nav flex-column">
            <a href="dashboard.php" class="nav-link-custom active">
                <i class="bi bi-grid-1x2-fill"></i>
                <span>الرئيسية</span>
            </a>
            
            <?php if ($role == 'admin'): ?>
                <a href="admin_pharmacies.php" class="nav-link-custom">
                    <i class="bi bi-hospital"></i>
                    <span>الصيدليات</span>
                </a>
                <a href="admin_users.php" class="nav-link-custom">
                    <i class="bi bi-people"></i>
                    <span>المستخدمين</span>
                </a>
                <a href="admin_reports.php" class="nav-link-custom">
                    <i class="bi bi-file-earmark-bar-graph"></i>
                    <span>التقارير</span>
                </a>
                <a href="diag.php" class="nav-link-custom">
                    <i class="bi bi-tools"></i>
                    <span>التشخيص</span>
                </a>
            <?php endif; ?>
            
            <div class="mt-auto pt-5">
                <a href="logout.php" class="nav-link-custom text-danger">
                    <i class="bi bi-box-arrow-right"></i>
                    <span>تسجيل الخروج</span>
                </a>
            </div>
        </nav>
    </aside>

    <!-- Main Content -->
    <main class="main-content">
        <header class="dashboard-header fade-in-up">
            <div>
                <h2 class="fw-bold mb-0">مرحباً، <?php echo $name; ?> 👋</h2>
                <p class="text-muted">مرحباً بك في لوحة تحكم <?php echo ($role == 'admin' ? 'المدير' : 'الصيدلية'); ?></p>
            </div>
            
            <div class="d-flex align-items-center gap-3">
                <div class="glass-card px-3 py-2 d-flex align-items-center gap-2">
                    <div class="bg-success rounded-circle" style="width: 10px; height: 10px;"></div>
                    <span class="small fw-semibold"><?php echo ucfirst($role); ?> Mode</span>
                </div>
            </div>
        </header>

        <!-- Stats Overview -->
        <?php
        // Fetch stats if not already available
        $stats_sql = "SELECT 
            COUNT(*) as total,
            SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
            SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed
            FROM orders";
        if ($role == 'pharmacy' && $pharmacy_gov) {
            $stats_sql .= " WHERE governorate = '$pharmacy_gov'";
        }
        $stats_res = $conn->query($stats_sql);
        $stats = $stats_res->fetch_assoc();
        ?>
        <div class="row g-4 mb-5 fade-in-up" style="animation-delay: 0.1s;">
            <div class="col-md-4">
                <div class="glass-card stat-card">
                    <div class="stat-icon"><i class="bi bi-box-seam"></i></div>
                    <span class="stat-label">إجمالي الطلبات</span>
                    <span class="stat-value"><?php echo $stats['total'] ?? 0; ?></span>
                </div>
            </div>
            <div class="col-md-4">
                <div class="glass-card stat-card">
                    <div class="stat-icon text-warning" style="background: rgba(255, 193, 7, 0.15);"><i class="bi bi-clock-history"></i></div>
                    <span class="stat-label">طلبات معلقة</span>
                    <span class="stat-value text-warning"><?php echo $stats['pending'] ?? 0; ?></span>
                </div>
            </div>
            <div class="col-md-4">
                <div class="glass-card stat-card">
                    <div class="stat-icon text-success" style="background: rgba(40, 167, 69, 0.15);"><i class="bi bi-check2-all"></i></div>
                    <span class="stat-label">طلبات مكتملة</span>
                    <span class="stat-value text-success"><?php echo $stats['completed'] ?? 0; ?></span>
                </div>
            </div>
        </div>

        <?php if($role == 'pharmacy'): ?>
            <div class="glass-card p-3 mb-4 d-flex justify-content-between align-items-center fade-in-up" style="animation-delay: 0.2s;">
                <div class="d-flex align-items-center gap-3">
                    <div class="stat-icon mb-0" style="width: 40px; height: 40px;"><i class="bi bi-geo-alt"></i></div>
                    <div>
                        <strong class="d-block">موقعي الحالي:</strong> 
                        <span class="text-muted small"><?php echo ($pharmacy_lat ? "$pharmacy_lat, $pharmacy_lng" : "لم يتم التحديد (مطلوب لعرض الطلبات القريبة)"); ?></span>
                    </div>
                </div>
                <button onclick="updateMyLocation()" class="btn btn-primary rounded-pill px-4">
                    <i class="bi bi-crosshair-2 me-1"></i> تحديث الموقع (GPS)
                </button>
            </div>
            
            <script>
            function updateMyLocation() {
                if (navigator.geolocation) {
                    navigator.geolocation.getCurrentPosition(function(position) {
                        const lat = position.coords.latitude;
                        const lng = position.coords.longitude;
                        
                        const formData = new FormData();
                        formData.append('action', 'update_location');
                        formData.append('pharmacy_id', '<?php echo $_SESSION['id']; ?>');
                        formData.append('lat', lat);
                        formData.append('lng', lng);
                        
                        fetch('../pharmacy_api.php', {
                            method: 'POST',
                            body: formData
                        })
                        .then(response => response.json())
                        .then(data => {
                            if(data.success) {
                                alert("تم تحديث الموقع بنجاح!");
                                location.reload();
                            } else {
                                alert("Error: " + data.message);
                            }
                        })
                        .catch(error => {
                            console.error('Error:', error);
                            alert("حدث خطأ أثناء تحديث الموقع");
                        });
                    }, function(error) {
                        alert("Error getting location: " + error.message);
                    });
                } else {
                    alert("Geolocation is not supported by this browser.");
                }
            }
            </script>
        <?php endif; ?>

        <!-- Content Area -->
        <div class="d-flex justify-content-between align-items-center mb-4 fade-in-up" style="animation-delay: 0.3s;">
            <h4 class="fw-bold mb-0">آخر الطلبات</h4>
            <form method="GET" class="d-flex gap-2">
                <?php if ($role == 'admin'): ?>
                <select name="governorate" class="form-select border-0 shadow-sm rounded-pill px-4" onchange="this.form.submit()">
                    <option value="">كل المحافظات</option>
                    <?php
                    $govs = [
                        "القاهرة", "الجيزة", "الإسكندرية", "الدقهلية", "البحر الأحمر", 
                        "البحيرة", "الفيوم", "الغربية", "الإسماعيلية", "المنوفية", 
                        "المنيا", "القليوبية", "الوادي الجديد", "الشرقية", "السويس", 
                        "أسوان", "أسيوط", "بني سويف", "بورسعيد", "دمياط", 
                        "جنوب سيناء", "كفر الشيخ", "مطروح", "الأقصر", "قنا", 
                        "شمال سيناء", "سوهاج"
                    ];
                    foreach ($govs as $g) {
                        $sel = ($gov_filter == $g) ? 'selected' : '';
                        echo "<option value='$g' $sel>$g</option>";
                    }
                    ?>
                </select>
                <?php endif; ?>
                <select name="status" class="form-select border-0 shadow-sm rounded-pill px-4" onchange="this.form.submit()">
                    <option value="">كل الحالات</option>
                    <option value="pending" <?php if ($status_filter == 'pending') echo 'selected'; ?>>قيد الانتظار</option>
                    <option value="in_progress" <?php if ($status_filter == 'in_progress') echo 'selected'; ?>>جاري التنفيذ</option>
                    <option value="completed" <?php if ($status_filter == 'completed') echo 'selected'; ?>>مكتمل</option>
                </select>
            </form>
        </div>

        <div class="row fade-in-up" style="animation-delay: 0.4s;">
            <?php if ($result->num_rows > 0): ?>
                <?php while ($row = $result->fetch_assoc()): ?>
                    <div class="col-md-6 mb-4">
                        <div class="glass-card order-card overflow-hidden">
                            <div class="p-4">
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div>
                                        <h5 class="fw-bold text-success mb-1">طلب رقم #<?php echo $row['id']; ?></h5>
                                        <span class="text-muted small"><i class="bi bi-calendar3 me-1"></i> <?php echo date('Y-m-d H:i', strtotime($row['created_at'])); ?></span>
                                    </div>
                                    <span class="badge-premium badge bg-<?php echo ($row['status'] == 'completed' ? 'success' : ($row['status'] == 'in_progress' ? 'warning' : 'secondary')); ?>">
                                        <?php 
                                        $status_ar = [
                                            'pending' => 'قيد الانتظار',
                                            'in_progress' => 'جاري التنفيذ',
                                            'completed' => 'مكتمل'
                                        ];
                                        echo $status_ar[$row['status']] ?? $row['status']; 
                                        ?>
                                    </span>
                                </div>
                                
                                <div class="mb-3">
                                    <div class="d-flex align-items-center gap-2 mb-1">
                                        <i class="bi bi-person-circle text-primary"></i>
                                        <strong><?php echo $row['user_name']; ?></strong>
                                    </div>
                                    <div class="d-flex align-items-center gap-2 text-muted small">
                                        <i class="bi bi-telephone"></i>
                                        <span><?php echo $row['user_phone']; ?></span>
                                    </div>
                                    <div class="d-flex align-items-center gap-2 text-muted small mt-1">
                                        <i class="bi bi-geo-alt"></i>
                                        <span><?php echo $row['user_gov'] . " - " . $row['user_city']; ?></span>
                                    </div>
                                </div>

                                <div class="order-items-list">
                                    <h6 class="small fw-bold mb-2">الأدوية المرفقة:</h6>
                                    <ul class="list-unstyled mb-0 small">
                                        <?php
                                        $items = json_decode($row['items'], true);
                                        foreach ($items as $item) {
                                            echo "<li class='mb-1'><i class='bi bi-capsule me-2 text-success'></i>" . $item['name'] . " <span class='badge bg-light text-dark'>" . $item['qty'] . "</span>";
                                            if(isset($item['type'])) echo " - <span class='text-muted'>" . $item['type'] . "</span>";
                                            echo "</li>";
                                        }
                                        ?>
                                    </ul>
                                </div>

                                <div class="d-flex justify-content-between align-items-center mt-3">
                                    <?php if (isset($row['distance'])): ?>
                                        <span class="text-primary small fw-bold">
                                            <i class="bi bi-cursor me-1"></i> المسافة: <?php echo round($row['distance'], 2); ?> كم
                                        </span>
                                    <?php endif; ?>
                                    <a href="<?php echo $row['location_url']; ?>" target="_blank" class="btn btn-sm btn-outline-primary rounded-pill">
                                        <i class="bi bi-map me-1"></i> الموقع على الخريطة
                                    </a>
                                </div>

                                <?php if ($role == 'pharmacy' || $role == 'admin'): ?>
                                    <div class="mt-4 pt-3 border-top">
                                        <form action="update_order.php" method="POST" class="row g-2 align-items-center">
                                            <input type="hidden" name="order_id" value="<?php echo $row['id']; ?>">
                                            
                                            <?php if ($row['status'] == 'pending'): ?>
                                                <input type="hidden" name="status" value="completed">
                                                <div class="col-8">
                                                    <div class="input-group input-group-sm">
                                                        <span class="input-group-text bg-white border-0">النقاط</span>
                                                        <input type="number" name="points" class="form-control border-0 shadow-sm" value="10" required>
                                                    </div>
                                                </div>
                                                <div class="col-4">
                                                    <button type="submit" class="btn btn-sm btn-success w-100 rounded-pill">تأكيد الاستلام</button>
                                                </div>
                                            <?php else: ?>
                                                <div class="col-5">
                                                    <select name="status" class="form-select form-select-sm border-0 shadow-sm rounded-pill">
                                                        <option value="pending" <?php echo ($row['status'] == 'pending' ? 'selected' : ''); ?>>قيد الانتظار</option>
                                                        <option value="in_progress" <?php echo ($row['status'] == 'in_progress' ? 'selected' : ''); ?>>جاري التنفيذ</option>
                                                        <option value="completed" <?php echo ($row['status'] == 'completed' ? 'selected' : ''); ?>>مكتمل</option>
                                                    </select>
                                                </div>
                                                <div class="col-4">
                                                    <input type="number" name="points" class="form-control form-control-sm border-0 shadow-sm rounded-pill"
                                                        placeholder="النقاط" value="<?php echo $row['points_awarded']; ?>">
                                                </div>
                                                <div class="col-3">
                                                    <button type="submit" class="btn btn-sm btn-primary w-100 rounded-pill">تحديث</button>
                                                </div>
                                            <?php endif; ?>
                                        </form>
                                    </div>
                                <?php endif; ?>
                            </div>
                        </div>
                    </div>
                <?php endwhile; ?>
            <?php else: ?>
                <div class="col-12 text-center py-5">
                    <img src="https://illustrations.popsy.co/emerald/box-empty.svg" alt="Empty" style="width: 200px; opacity: 0.5;">
                    <h5 class="text-muted mt-3">لا توجد طلبات حالية</h5>
                </div>
            <?php endif; ?>
        </div>
    </main>
</body>

</html>

</html>