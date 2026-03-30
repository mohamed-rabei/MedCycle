<?php
header('Content-Type: text/html; charset=utf-8');
?>
<!DOCTYPE html>
<html lang="ar">

<head>
    <meta charset="UTF-8">
    <title>فحص تشغيل السيرفر</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            text-align: center;
            padding: 50px;
            background: #f4f4f4;
        }

        .box {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            display: inline-block;
        }

        .ok {
            color: green;
            font-weight: bold;
            font-size: 24px;
        }

        .btn {
            display: inline-block;
            margin-top: 20px;
            padding: 10px 20px;
            background: #10b981;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }
    </style>
</head>

<body>
    <div class="box">
        <div class="ok">✅ مبروك! محرك PHP يعمل الآن بنجاح على جهازك.</div>
        <p>يمكنك الآن العودة واستخدام الداش بورد بشكل طبيعي.</p>
        <a href="index.php" class="btn">فتح الداش بورد</a>
    </div>
</body>

</html>