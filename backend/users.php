<?php
require 'connect.php';
header("Content-Type: application/json");

$action = $_POST['action'] ?? '';

if ($action == 'register') {
    $name = $_POST['name'] ?? '';
    $phone = $_POST['phone'] ?? '';
    $email = $_POST['email'] ?? '';
    $password = $_POST['password'] ?? '';
    $governorate = $_POST['governorate'] ?? '';
    $city = $_POST['city'] ?? '';

    if (empty($name) || empty($phone) || empty($email) || empty($password) || empty($governorate) || empty($city)) {
        echo json_encode(["success" => false, "message" => "جميع الحقول مطلوبة"]);
        exit;
    }

    // Check if email already exists
    $checkEmail = $conn->prepare("SELECT id FROM users WHERE email = ?");
    $checkEmail->bind_param("s", $email);
    $checkEmail->execute();
    $checkEmail->store_result();

    if ($checkEmail->num_rows > 0) {
        echo json_encode(["success" => false, "message" => "البريد الإلكتروني مسجل بالفعل"]); // "Email already registered" in Arabic
        $checkEmail->close();
        exit;
    }
    $checkEmail->close();

    $hashedPassword = password_hash($password, PASSWORD_DEFAULT);

    // Use Prepared Statement
    $stmt = $conn->prepare("INSERT INTO users (name, phone, email, password, governorate, city) VALUES (?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("ssssss", $name, $phone, $email, $hashedPassword, $governorate, $city);

    if ($stmt->execute()) {
        $id = $stmt->insert_id;
        echo json_encode([
            "success" => true,
            "message" => "تم التسجيل بنجاح",
            "user" => [
                "id" => $id,
                "name" => $name,
                "email" => $email,
                "phone" => $phone,
                "governorate" => $governorate,
                "city" => $city
            ]
        ]);
    } else {
        echo json_encode(["success" => false, "message" => "حدث خطأ أثناء التسجيل: " . $stmt->error]);
    }
    $stmt->close();

} elseif ($action == 'login') {
    $email = $_POST['email'];
    $password = $_POST['password'];

    $stmt = $conn->prepare("SELECT * FROM users WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows > 0) {
        $row = $result->fetch_assoc();
        if (password_verify($password, $row['password'])) {
            echo json_encode([
                "success" => true,
                "message" => "Login successful",
                "user" => [
                    "id" => $row['id'],
                    "name" => $row['name'],
                    "email" => $row['email'],
                    "phone" => $row['phone'],
                    "governorate" => $row['governorate'],
                    "city" => $row['city']
                ]
            ]);
        } else {
            echo json_encode(["success" => false, "message" => "كلمة السر غير صحيحة"]);
        }
    } else {
        echo json_encode(["success" => false, "message" => "المستخدم غير موجود"]);
    }
    $stmt->close();

} elseif ($action == 'update_profile') {
    // New Action
    $id = $_POST['id'];
    $name = $_POST['name'];
    $phone = $_POST['phone'];
    $governorate = $_POST['governorate'];
    $city = $_POST['city'];

    $stmt = $conn->prepare("UPDATE users SET name=?, phone=?, governorate=?, city=? WHERE id=?");
    $stmt->bind_param("ssssi", $name, $phone, $governorate, $city, $id);

    if ($stmt->execute()) {
        echo json_encode(["success" => true, "message" => "Profile updated"]);
    } else {
        echo json_encode(["success" => false, "message" => "Error updating: " . $stmt->error]);
    }
    $stmt->close();

} else {
    echo json_encode(["success" => false, "message" => "Invalid action"]);
}

$conn->close();
?>