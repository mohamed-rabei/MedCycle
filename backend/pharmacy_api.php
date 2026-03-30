<?php
require 'connect.php';
header("Content-Type: application/json");

$action = $_POST['action'] ?? '';

if ($action == 'update_location') {
    $pharmacy_id = $_POST['pharmacy_id'];
    $lat = $_POST['lat'];
    $lng = $_POST['lng'];

    if (empty($pharmacy_id) || empty($lat) || empty($lng)) {
        echo json_encode(["success" => false, "message" => "All fields are required"]);
        exit;
    }

    $sql = "UPDATE pharmacies SET lat='$lat', lng='$lng' WHERE id='$pharmacy_id'";

    if ($conn->query($sql) === TRUE) {
        echo json_encode(["success" => true, "message" => "Location updated successfully"]);
    } else {
        echo json_encode(["success" => false, "message" => "Error update: " . $conn->error]);
    }

} else {
    echo json_encode(["success" => false, "message" => "Invalid action"]);
}

$conn->close();
?>