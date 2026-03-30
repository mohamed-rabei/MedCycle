<?php
session_start();
// PHP Code Started Correctlly
require_once '../connect.php';

$error = "";

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $email = $conn->real_escape_string($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';

    if (empty($email) || empty($password)) {
        $error = "يرجى إدخال البريد الإلكتروني وكلمة السر";
    } else {
        // 1. Check Admin
        $stmt = $conn->prepare("SELECT * FROM admins WHERE username = ? AND password = ?");
        $stmt->bind_param("ss", $email, $password);
        $stmt->execute();
        $result = $stmt->get_result();

        if ($result && $result->num_rows > 0) {
            $_SESSION['role'] = 'admin';
            $_SESSION['user'] = $email;
            header("Location: dashboard.php");
            exit();
        }
        $stmt->close();

        // 2. Check Pharmacy
        $stmt = $conn->prepare("SELECT * FROM pharmacies WHERE email = ?");
        $stmt->bind_param("s", $email);
        $stmt->execute();
        $result = $stmt->get_result();

        if ($result && $result->num_rows > 0) {
            $row = $result->fetch_assoc();
            if (password_verify($password, $row['password']) || $password == $row['password']) {
                $_SESSION['role'] = 'pharmacy';
                $_SESSION['user'] = $row['name'];
                $_SESSION['id'] = $row['id'];
                header("Location: dashboard.php");
                exit();
            } else {
                $error = "كلمة السر غير صحيحة لهذه الصيدلية";
            }
        } else {
            $error = "هذا البريد الإلكتروني غير مسجل كصيدلية";
        }
        $stmt->close();
    }
}
?>
<!DOCTYPE html>
<html lang="ar" dir="rtl">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>تسجيل الدخول - Pharma Recycle</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;700&display=swap" rel="stylesheet">
    <style>
        body {
            background: #f0fdf4;
            font-family: 'Cairo', sans-serif;
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100vh;
            margin: 0;
        }

        .login-card {
            width: 100%;
            max-width: 400px;
            padding: 2.5rem;
            border-radius: 20px;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.05);
            background: white;
            border: 1px solid #e2e8f0;
        }

        .btn-primary {
            background: #10b981;
            border: none;
            padding: 12px;
            border-radius: 10px;
            font-weight: bold;
        }

        .btn-primary:hover {
            background: #059669;
        }

        .form-control {
            padding: 12px;
            border-radius: 10px;
            border: 1px solid #e2e8f0;
        }

        .brand-icon {
            font-size: 3rem;
            color: #10b981;
            margin-bottom: 1rem;
        }
    </style>
</head>

<body>
    <div class="login-card">
        <div class="text-center">
            <div class="brand-icon">♻️</div>
            <h3 class="mb-4 text-success fw-bold">لوحة تحكم Pharma Recycle</h3>
        </div>

        <?php if (!empty($error)): ?>
            <div class="alert alert-danger text-center py-2"><?php echo $error; ?></div>
        <?php endif; ?>

        <form method="POST" action="">
            <div class="mb-3">
                <label class="form-label">البريد الإلكتروني / اسم المستخدم</label>
                <input type="text" name="email" class="form-control" placeholder="example@mail.com" required
                    autocomplete="off">
            </div>
            <div class="mb-4">
                <label class="form-label">كلمة السر</label>
                <input type="password" name="password" class="form-control" placeholder="••••••••" required>
            </div>
            <button type="submit" class="btn btn-primary w-100 shadow-sm">دخول</button>
        </form>
    </div>
</body>

</html>