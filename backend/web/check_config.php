<?php
header('Content-Type: text/html; charset=utf-8');
echo "<!DOCTYPE html><html><head><title>Diagnostic Tool</title><style>body{font-family:sans-serif;padding:20px;line-height:1.6;}.success{color:green;}.error{color:red;}code{background:#eee;padding:2px 5px;}</style></head><body>";
echo "<h1>Diagnostic Tool - Pharma Recycle</h1>";

// 1. Check if PHP is actually running
echo "<h2>1. PHP Execution Status</h2>";
echo "<p class='success'>✅ If you can see this message clearly (and not the code starting with &lt;?php), then <strong>PHP is working correctly</strong> on your server.</p>";

// 2. Check Directory Structure
echo "<h2>2. Directory Check</h2>";
$current_dir = dirname(__FILE__);
echo "<p>Current directory: <code>$current_dir</code></p>";

$files_to_check = ['../connect.php', 'index.php', 'dashboard.php'];
echo "<ul>";
foreach ($files_to_check as $f) {
    if (file_exists($f)) {
        echo "<li class='success'>✅ Found: <code>$f</code></li>";
    } else {
        echo "<li class='error'>❌ Missing: <code>$f</code> (This will cause errors!)</li>";
    }
}
echo "</ul>";

// 3. Database Connection Check
echo "<h2>3. Database Connection</h2>";
if (file_exists('../connect.php')) {
    include '../connect.php';
    if (isset($conn) && !$conn->connect_error) {
        echo "<p class='success'>✅ Connected to database <code>$db</code> successfully.</p>";
    } else {
        echo "<p class='error'>❌ Database connection failed. Check your <code>connect.php</code>.</p>";
    }
}

echo "<h2>4. Instructions</h2>";
echo "<p>If everything above is green, your dashboard should work at: <a href='index.php'>Click here to open Dashboard Login</a></p>";
echo "</body></html>";
?>