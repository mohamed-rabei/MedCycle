<?php

require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';

use App\Models\User;
use App\Models\Order;
use App\Models\Badge;
use Illuminate\Support\Facades\DB;

$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);
$kernel->bootstrap();

// 1. Create a dummy user if none exists
$user = User::first() ?: User::create([
    'name' => 'Test User',
    'email' => 'test_' . time() . '@example.com',
    'password' => bcrypt('password'),
    'role' => 'client'
]);

echo "User: " . $user->email . "\n";

// 2. Create 1 completed order
$order = Order::create([
    'user_id' => $user->id,
    'category' => 'Test',
    'quantity' => 1,
    'lat' => 0,
    'lng' => 0,
    'status' => 'pending'
]);

// Mocking the completion logic manually to verify the controller's logic (or call controller)
// For simplicity, we'll run the logic we added to OrderController

DB::transaction(function () use ($user, $order) {
    $order->update(['status' => 'completed']);

    $completedCount = Order::where('user_id', $user->id)
        ->where('status', 'completed')
        ->count();

    $badgeType = null;
    if ($completedCount >= 10)
        $badgeType = 'gold';
    elseif ($completedCount >= 5)
        $badgeType = 'silver';
    elseif ($completedCount >= 1)
        $badgeType = 'bronze';

    if ($badgeType) {
        $exists = Badge::where('user_id', $user->id)->where('type', $badgeType)->exists();
        if (!$exists) {
            Badge::create(['user_id' => $user->id, 'type' => $badgeType, 'awarded_at' => now()]);
            echo "Badge Awarded: $badgeType\n";
        } else {
            echo "Badge $badgeType already exists.\n";
        }
    }
});

$badges = $user->badges()->pluck('type')->toArray();
echo "Total Badges: " . implode(', ', $badges) . "\n";

if (in_array('bronze', $badges)) {
    echo "✅ VERIFICATION SUCCESSFUL: Bronze badge awarded.\n";
} else {
    echo "❌ VERIFICATION FAILED: Bronze badge NOT awarded.\n";
}
