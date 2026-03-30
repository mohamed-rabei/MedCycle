<?php
require 'connect.php';

header('Content-Type: application/json');

$action = $_GET['action'] ?? $_POST['action'] ?? '';

if ($action == 'get_notifications') {
    $user_id = $_GET['user_id'];
    $sql = "SELECT * FROM notifications WHERE user_id = '$user_id' ORDER BY created_at DESC LIMIT 50";
    $result = $conn->query($sql);
    
    $notifications = [];
    while($row = $result->fetch_assoc()) {
        $notifications[] = $row;
    }
    echo json_encode(['success' => true, 'notifications' => $notifications]);
} 
else if ($action == 'mark_as_read') {
    $notif_id = $_POST['notification_id'];
    $sql = "UPDATE notifications SET is_read = 1 WHERE id = '$notif_id'";
    if ($conn->query($sql) === TRUE) {
        echo json_encode(['success' => true]);
    } else {
        echo json_encode(['success' => false, 'message' => $conn->error]);
    }
}
else if ($action == 'get_unread_count') {
    $user_id = $_GET['user_id'];
    $sql = "SELECT COUNT(*) as count FROM notifications WHERE user_id = '$user_id' AND is_read = 0";
    $result = $conn->query($sql);
    $row = $result->fetch_assoc();
    echo json_encode(['success' => true, 'count' => (int)$row['count']]);
}
?>
