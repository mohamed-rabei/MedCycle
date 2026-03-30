<?php
require 'connect.php';
header("Content-Type: application/json");

$action = $_POST['action'] ?? '';

if ($action == 'create') {
    $user_id = $_POST['user_id'];
    $items = $_POST['items']; // JSON string: [{"name":"Panadol", "qty":2, "expiry":"2025-01-01"}]
    $location_url = $_POST['location_url'];
    $notes = $_POST['notes'] ?? '';
    $lat = $_POST['lat'] ?? null;
    $lng = $_POST['lng'] ?? null;

    // Fetch user's location to anchor the order
    $u_res = $conn->query("SELECT governorate, city FROM users WHERE id = '$user_id'");
    $u_row = $u_res->fetch_assoc();
    $governorate = $u_row['governorate'] ?? '';
    $city = $u_row['city'] ?? '';

    $sql = "INSERT INTO orders (user_id, items, location_url, notes, status, lat, lng, governorate, city) VALUES ('$user_id', '$items', '$location_url', '$notes', 'pending', '$lat', '$lng', '$governorate', '$city')";

    if ($conn->query($sql) === TRUE) {
        echo json_encode(["success" => true, "message" => "Order created successfully"]);
    } else {
        echo json_encode(["success" => false, "message" => "Error: " . $conn->error]);
    }

} elseif ($action == 'list_user') {
    $user_id = $_POST['user_id'];
    $sql = "SELECT * FROM orders WHERE user_id='$user_id' ORDER BY created_at DESC";
    $result = $conn->query($sql);

    $orders = [];
    while ($row = $result->fetch_assoc()) {
        $orders[] = $row;
    }
    echo json_encode(["success" => true, "orders" => $orders]);

} elseif ($action == 'list_all') {
    // For Pharmacy/Admin
    $status = $_POST['status'] ?? '';
    $sql = "SELECT orders.*, users.name as user_name, users.phone as user_phone FROM orders JOIN users ON orders.user_id = users.id";
    if ($status != '') {
        $sql .= " WHERE orders.status='$status'";
    }
    $sql .= " ORDER BY created_at DESC";

    $result = $conn->query($sql);
    $orders = [];
    while ($row = $result->fetch_assoc()) {
        $orders[] = $row;
    }
    echo json_encode(["success" => true, "orders" => $orders]);

} elseif ($action == 'update_status') {
    $order_id = $_POST['order_id'];
    $status = $_POST['status'];
    $points = $_POST['points'] ?? 0;

    $sql = "UPDATE orders SET status='$status', points_awarded='$points' WHERE id='$order_id'";

    if ($conn->query($sql) === TRUE) {
        if ($status == 'completed' && $points > 0) {
            // Add points to user history
            $res = $conn->query("SELECT user_id FROM orders WHERE id='$order_id'");
            $row = $res->fetch_assoc();
            $u_id = $row['user_id'];
            $conn->query("INSERT INTO points (user_id, amount, description) VALUES ('$u_id', '$points', 'Order #$order_id Reward')");
        }
        echo json_encode(["success" => true, "message" => "Order updated"]);
    } else {
        echo json_encode(["success" => false, "message" => "Error: " . $conn->error]);
    }
}

$conn->close();
?>