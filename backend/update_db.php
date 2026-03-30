<?php
require 'connect.php';

echo "<h2>Database Update Tool v2</h2>";

function addColumnIfNotExists($conn, $table, $column, $definition)
{
    $check = $conn->query("SHOW COLUMNS FROM `$table` LIKE '$column'");
    if ($check->num_rows == 0) {
        $sql = "ALTER TABLE `$table` ADD COLUMN `$column` $definition";
        if ($conn->query($sql)) {
            echo "<p style='color:green;'>✅ Success: Column '$column' added to '$table' table.</p>";
        } else {
            echo "<p style='color:red;'>❌ Error adding '$column' to '$table': " . $conn->error . "</p>";
        }
    } else {
        echo "<p style='color:blue;'>ℹ️ Info: Column '$column' already exists in '$table'.</p>";
    }
}

// Update Pharmacies
addColumnIfNotExists($conn, 'pharmacies', 'lat', 'DECIMAL(10, 8) NULL');
addColumnIfNotExists($conn, 'pharmacies', 'lng', 'DECIMAL(11, 8) NULL');
addColumnIfNotExists($conn, 'pharmacies', 'governorate', 'VARCHAR(100) NULL');
addColumnIfNotExists($conn, 'pharmacies', 'city', 'VARCHAR(100) NULL');

// Update Orders
addColumnIfNotExists($conn, 'orders', 'lat', 'DECIMAL(10, 8) NULL');
addColumnIfNotExists($conn, 'orders', 'lng', 'DECIMAL(11, 8) NULL');
addColumnIfNotExists($conn, 'orders', 'governorate', 'VARCHAR(100) NULL');
addColumnIfNotExists($conn, 'orders', 'city', 'VARCHAR(100) NULL');

// Update Users
addColumnIfNotExists($conn, 'users', 'governorate', 'VARCHAR(100) NULL');
addColumnIfNotExists($conn, 'users', 'city', 'VARCHAR(100) NULL');

echo "<br><a href='web/index.php'>Go to Login</a>";
$conn->close();
?>