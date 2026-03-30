<?php
require '../connect.php';

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $order_id = $_POST['order_id'];
    $status = $_POST['status'];
    $points = $_POST['points'];

    // Update API logic reuse
    // We can call the API or direct SQL
    
    // Direct SQL for simplicity in web
    $sql = "UPDATE orders SET status='$status', points_awarded='$points' WHERE id='$order_id'";
    if ($conn->query($sql) === TRUE) {
        if ($status == 'completed' && $points > 0) {
            // Check if points already given to avoid duplicate (simple check)
            $chk = $conn->query("SELECT * FROM points WHERE description LIKE 'Order #$order_id%'");
            if ($chk->num_rows == 0) {
                 $res = $conn->query("SELECT user_id FROM orders WHERE id='$order_id'");
                 $row = $res->fetch_assoc();
                 $u_id = $row['user_id'];
                 $conn->query("INSERT INTO points (user_id, amount, description) VALUES ('$u_id', '$points', 'Order #$order_id Reward')");
                  
                  // Add notification
                  $title = "نقاط جديدة! 🎁";
                  $msg = "مبروك! لقد حصلت على $points نقطة مقابل طلبك رقم #$order_id. تفقد رصيدك الآن.";
                  $conn->query("INSERT INTO notifications (user_id, title, message) VALUES ('$u_id', '$title', '$msg')");
            }
        }
    }
    header("Location: dashboard.php");
}
?>
