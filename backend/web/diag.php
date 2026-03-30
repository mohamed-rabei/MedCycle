<?php
require '../connect.php';

echo "<h2>Diagnostic Data</h2>";

echo "<h3>Users</h3>";
$res = $conn->query("SELECT id, name, email, governorate, city FROM users");
echo "<table border='1'><tr><th>ID</th><th>Name</th><th>Email</th><th>Gov</th><th>City</th></tr>";
while ($row = $res->fetch_assoc()) {
    echo "<tr><td>{$row['id']}</td><td>{$row['name']}</td><td>{$row['email']}</td><td>[{$row['governorate']}]</td><td>[{$row['city']}]</td></tr>";
}
echo "</table>";

echo "<h3>Pharmacies</h3>";
$res = $conn->query("SELECT id, name, email, governorate, city FROM pharmacies");
echo "<table border='1'><tr><th>ID</th><th>Name</th><th>Email</th><th>Gov</th><th>City</th></tr>";
while ($row = $res->fetch_assoc()) {
    echo "<tr><td>{$row['id']}</td><td>{$row['name']}</td><td>{$row['email']}</td><td>[{$row['governorate']}]</td><td>[{$row['city']}]</td></tr>";
}
echo "</table>";

echo "<h3>Orders</h3>";
$res = $conn->query("SELECT id, user_id, status FROM orders");
echo "<table border='1'><tr><th>ID</th><th>User ID</th><th>Status</th></tr>";
while ($row = $res->fetch_assoc()) {
    echo "<tr><td>{$row['id']}</td><td>{$row['user_id']}</td><td>{$row['status']}</td></tr>";
}
echo "</table>";

$conn->close();
?>