<?php
session_start();
if (!isset($_SESSION['role']) || $_SESSION['role'] != 'admin') {
    header("Location: index.php");
    exit();
}
require '../connect.php';

// Handle Add Pharmacy
if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['add_pharmacy'])) {
    $name = $conn->real_escape_string($_POST['name']);
    $email = $conn->real_escape_string($_POST['email']);
    $password = password_hash($_POST['password'], PASSWORD_DEFAULT);
    $phone = $conn->real_escape_string($_POST['phone']);
    $address = $conn->real_escape_string($_POST['address']);
    $governorate = $conn->real_escape_string($_POST['governorate']);
    $city = $conn->real_escape_string($_POST['city']);

    $sql = "INSERT INTO pharmacies (name, email, password, phone, address, governorate, city) VALUES ('$name', '$email', '$password', '$phone', '$address', '$governorate', '$city')";
    if ($conn->query($sql)) {
        $success = "تم إضافة الصيدلية بنجاح";
    } else {
        $error = "Error: " . $conn->error;
    }
}

// List Pharmacies
$pharmacies = [];
$res = $conn->query("SELECT * FROM pharmacies");
while ($row = $res->fetch_assoc())
    $pharmacies[] = $row;
?>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <title>Manage Pharmacies</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>

<body class="bg-light">
    <div class="container mt-5">
        <a href="dashboard.php" class="btn btn-secondary mb-3">&larr; Back to Dashboard</a>
        <h2 class="mb-4">Manage Pharmacies</h2>

        <?php if (isset($success))
            echo "<div class='alert alert-success'>$success</div>"; ?>
        <?php if (isset($error))
            echo "<div class='alert alert-danger'>$error</div>"; ?>

        <div class="card mb-4">
            <div class="card-header bg-success text-white">Add New Pharmacy</div>
            <div class="card-body">
                <form method="POST" class="row g-3">
                    <div class="col-md-6">
                        <label>Name</label>
                        <input type="text" name="name" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label>Email</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label>Password</label>
                        <input type="text" name="password" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label>Phone</label>
                        <input type="text" name="phone" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label>Governorate</label>
                        <select name="governorate" id="govSelect" class="form-select" required
                            onchange="updateCities()">
                            <option value="">Select Governorate</option>
                        </select>
                    </div>
                    <div class="col-md-6">
                        <label>City</label>
                        <select name="city" id="citySelect" class="form-select" required>
                            <option value="">Select City</option>
                        </select>
                    </div>
                    <div class="col-12">
                        <label>Address Details</label>
                        <input type="text" name="address" class="form-control" required>
                    </div>
                    <div class="col-12">
                        <button type="submit" name="add_pharmacy" class="btn btn-success">Add Pharmacy</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="card">
            <div class="card-header">Existing Pharmacies</div>
            <div class="card-body">
                <table class="table table-bordered">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>Governorate</th>
                            <th>City</th>
                            <th>Address</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($pharmacies as $p): ?>
                            <tr>
                                <td><?php echo $p['id']; ?></td>
                                <td><?php echo $p['name']; ?></td>
                                <td><?php echo $p['email']; ?></td>
                                <td><?php echo $p['phone']; ?></td>
                                <td><?php echo $p['governorate']; ?></td>
                                <td><?php echo $p['city']; ?></td>
                                <td><?php echo $p['address']; ?></td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <script>
        const egyptData = {
            "القاهرة": ["مصر الجديدة", "مدينة نصر", "المعادي", "وسط البلد", "التجمع", "حلوان", "شبرا"],
            "الجيزة": ["الدقي", "المهندسين", "الهرم", "فيصل", "6 أكتوبر", "الشيخ زايد"],
            "الإسكندرية": ["سموحة", "المنتزه", "محرم بك", "المعمورة", "العجمي", "جليم"],
            "الإسماعيلية": ["الإسماعيلية", "فايد", "القنطرة شرق", "القنطرة غرب"],
            "أسوان": ["أسوان", "كوم أمبو", "إدفو", "نصر النوبة"],
            "أسيوط": ["أسيوط", "ديروط", "منفلوط", "أبو تيج", "الغنايم"],
            "الأقصر": ["الأقصر", "إسنا", "أرمنت", "القرنة"],
            "البحر الأحمر": ["الغردقة", "سفاجا", "مرسى علم", "القصير", "رأس غارب"],
            "البحيرة": ["دمنهور", "كفر الدوار", "رشيد", "إيتاي البارود", "أبو حمص"],
            "بني سويف": ["بني سويف", "الواسطى", "ناصر", "ببا", "الفشن"],
            "بورسعيد": ["بورسعيد", "بورفؤاد", "حي العرب", "حي الشرق"],
            "جنوب سيناء": ["شرم الشيخ", "طور سيناء", "دهب", "نويبع", "رأس سدر"],
            "الدقهلية": ["المنصورة", "ميت غمر", "السنبلاوين", "طلخا", "دكرنس"],
            "دمياط": ["دمياط", "دمياط الجديدة", "رأس البر", "فارسكور"],
            "سوهاج": ["سوهاج", "أخميم", "طهطا", "جرجا", "البلينا"],
            "السويس": ["السويس", "الأربعين", "الجناين", "عتاقة"],
            "الشرقية": ["الزقازيق", "العاشر من رمضان", "منيا القمح", "بلبيس", "فاقوس"],
            "شمال سيناء": ["العريش", "الشيخ زويد", "رفح", "بئر العبد"],
            "الغربية": ["طنطا", "المحلة الكبرى", "كفر الزيات", "زفتى", "بسيون"],
            "الفيوم": ["الفيوم", "طامية", "سنورس", "أبشواي", "إطسا"],
            "قنا": ["قنا", "نجع حمادي", "دشنا", "قوص", "أبو تشت"],
            "القليوبية": ["بنها", "شبرا الخيمة", "قليوب", "الخانكة", "العبور"],
            "كفر الشيخ": ["كفر الشيخ", "دسوق", "قلين", "بلطيم", "بيلا"],
            "مطروح": ["مرسى مطروح", "العلمين", "سيوة", "الضبعة", "الحمام"],
            "المنوفية": ["شبين الكوم", "قويسنا", "بركة السبع", "السادات", "منوف"],
            "المنيا": ["المنيا", "ملوي", "مغاغة", "بني مزار", "سمالوط"],
            "الوادي الجديد": ["الخارجة", "الداخلة", "الفرافرة", "باريس"]
        };

        const govSelect = document.getElementById('govSelect');
        const citySelect = document.getElementById('citySelect');

        for (const gov in egyptData) {
            const option = document.createElement('option');
            option.value = gov;
            option.text = gov;
            govSelect.appendChild(option);
        }

        function updateCities() {
            const selectedGov = govSelect.value;
            citySelect.innerHTML = '<option value="">Select City</option>';
            if (selectedGov && egyptData[selectedGov]) {
                egyptData[selectedGov].forEach(city => {
                    const option = document.createElement('option');
                    option.value = city;
                    option.text = city;
                    citySelect.appendChild(option);
                });
            }
        }
    </script>
</body>

</html>