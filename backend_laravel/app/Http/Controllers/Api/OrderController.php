<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\PharmacyDeliveryLog;
use App\Models\WasteInventory;
use App\Models\Badge;
use Illuminate\Support\Facades\DB;

class OrderController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        if ($user->role == 'pharmacy') {
            $lat = $user->lat;
            $lng = $user->lng;

            if (!$lat || !$lng) {
                return response()->json(['message' => 'Pharmacy location not set'], 400);
            }

            $orders = Order::where('status', 'pending')
                ->get()
                ->filter(function ($order) use ($lat, $lng) {
                    $distance = $this->calculateDistance($lat, $lng, $order->lat, $order->lng);
                    return $distance <= 5; // 5km radius
                });

            return response()->json($orders->values());
        }

        return response()->json($user->orders()->latest()->get());
    }

    public function store(Request $request)
    {
        $request->validate([
            'category' => 'required|string',
            'quantity' => 'required|numeric',
            'governorate' => 'nullable|string',
            'city' => 'nullable|string',
            'lat' => 'required|numeric',
            'lng' => 'required|numeric',
            'location_url' => 'nullable|string',
            'image' => 'nullable|image|max:2048',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('orders', 'public');
        }

        $order = Order::create([
            'user_id' => $request->user()->id,
            'category' => $request->category,
            'quantity' => $request->quantity,
            'governorate' => $request->governorate,
            'city' => $request->city,
            'lat' => $request->lat,
            'lng' => $request->lng,
            'location_url' => $request->location_url,
            'image_path' => $imagePath,
            'status' => 'pending',
            'notes' => $request->notes,
        ]);

        return response()->json($order, 201);
    }

    public function claim(Request $request, $id)
    {
        $order = Order::findOrFail($id);

        if ($order->status != 'pending') {
            return response()->json(['message' => 'Order already claimed or processed'], 400);
        }

        $order->update([
            'pharmacy_id' => $request->user()->id,
            'status' => 'claimed',
        ]);

        return response()->json($order);
    }

    public function complete(Request $request, $id)
    {
        $order = Order::findOrFail($id);
        $request->validate([
            'trip_cost' => 'required|numeric',
            'driver_name' => 'nullable|string',
        ]);

        DB::transaction(function () use ($order, $request) {
            $order->update(['status' => 'completed']);

            PharmacyDeliveryLog::create([
                'pharmacy_id' => $request->user()->id,
                'order_id' => $order->id,
                'driver_name' => $request->driver_name,
                'trip_cost' => $request->trip_cost,
                'completed_at' => now(),
            ]);

            WasteInventory::create([
                'pharmacy_id' => $request->user()->id,
                'category' => $order->category,
                'quantity' => $order->quantity,
            ]);

            $user = $order->user;
            $points = ceil($order->quantity * 10);
            $user->pointsTransactions()->create([
                'amount' => $points,
                'description' => 'Disposal request #' . $order->id,
            ]);

            // Award Badges Logic
            $completedCount = Order::where('user_id', $user->id)
                ->where('status', 'completed')
                ->count();

            $badgeType = null;
            if ($completedCount >= 10) {
                $badgeType = 'gold';
            } elseif ($completedCount >= 5) {
                $badgeType = 'silver';
            } elseif ($completedCount >= 1) {
                $badgeType = 'bronze';
            }

            if ($badgeType) {
                // Ensure the user doesn't already have this badge type
                $exists = Badge::where('user_id', $user->id)
                    ->where('type', $badgeType)
                    ->exists();

                if (!$exists) {
                    Badge::create([
                        'user_id' => $user->id,
                        'type' => $badgeType,
                        'awarded_at' => now(),
                    ]);
                }
            }
        });

        return response()->json(['message' => 'Order completed successfully']);
    }

    private function calculateDistance($lat1, $lon1, $lat2, $lon2)
    {
        if (!$lat1 || !$lon1 || !$lat2 || !$lon2)
            return floatval('INF');
        $theta = $lon1 - $lon2;
        $dist = sin(deg2rad($lat1)) * sin(deg2rad($lat2)) + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * cos(deg2rad($theta));
        $dist = acos($dist);
        $dist = rad2deg($dist);
        $miles = $dist * 60 * 1.1515;
        return ($miles * 1.609344);
    }
}
