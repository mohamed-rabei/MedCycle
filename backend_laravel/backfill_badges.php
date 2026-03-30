<?php

require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';

use App\Models\User;
use App\Models\Order;
use App\Models\Badge;

$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);
$kernel->bootstrap();

echo "Starting Badge Backfill...\n";

$users = User::where('role', 'client')->get();

foreach ($users as $user) {
    $completedCount = Order::where('user_id', $user->id)
        ->where('status', 'completed')
        ->count();

    if ($completedCount == 0)
        continue;

    echo "User: {$user->email} - Completed Orders: {$completedCount}\n";

    $badgesToAward = [];
    if ($completedCount >= 10)
        $badgesToAward[] = 'gold';
    if ($completedCount >= 5)
        $badgesToAward[] = 'silver';
    if ($completedCount >= 1)
        $badgesToAward[] = 'bronze';

    foreach ($badgesToAward as $type) {
        $exists = Badge::where('user_id', $user->id)
            ->where('type', $type)
            ->exists();

        if (!$exists) {
            Badge::create([
                'user_id' => $user->id,
                'type' => $type,
                'awarded_at' => now(),
            ]);
            echo "  -> Awarded {$type} badge\n";
        }
    }
}

echo "Backfill Complete.\n";
