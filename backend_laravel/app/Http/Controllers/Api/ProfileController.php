<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        // Calculate total points
        $points = $user->pointsTransactions()->sum('amount');

        return response()->json([
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'role' => $user->role,
            'points' => (int) $points,
            'badges' => $user->badges()->latest()->get(),
        ]);
    }

    public function points(Request $request)
    {
        $transactions = $request->user()
            ->pointsTransactions()
            ->latest()
            ->get();

        return response()->json($transactions);
    }
}
