<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Order;
use Illuminate\Support\Facades\DB;

class ReportsController extends Controller
{
    public function index()
    {
        // 1. Geographic Distribution (Governorate)
        $govStats = Order::select('governorate', DB::raw('SUM(quantity) as total_units'))
            ->where('status', 'completed')
            ->whereNotNull('governorate')
            ->groupBy('governorate')
            ->get();

        // 2. Geographic Distribution (City)
        $cityStats = Order::select('city', DB::raw('SUM(quantity) as total_units'))
            ->where('status', 'completed')
            ->whereNotNull('city')
            ->groupBy('city')
            ->orderBy('total_units', 'desc')
            ->limit(10)
            ->get();

        // 3. Categorical Analytics
        $categoryStats = Order::select('category', DB::raw('SUM(quantity) as total_units'))
            ->where('status', 'completed')
            ->groupBy('category')
            ->get();

        return view('admin.reports', compact(
            'govStats',
            'cityStats',
            'categoryStats'
        ));
    }
}
