<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\PharmacyDeliveryLog;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index()
    {
        // 4. Quantity Tracking (Total Units)
        $totalUnits = Order::where('status', 'completed')->sum('quantity');

        // 5. Efficiency KPI Calculation
        $totalTripCosts = PharmacyDeliveryLog::sum('trip_cost');
        $efficiencyKpi = $totalUnits > 0 ? ($totalTripCosts / $totalUnits) : 0;

        return view('admin.dashboard', compact(
            'totalUnits',
            'totalTripCosts',
            'efficiencyKpi'
        ));
    }
}
