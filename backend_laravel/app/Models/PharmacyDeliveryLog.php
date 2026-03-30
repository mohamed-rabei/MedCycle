<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PharmacyDeliveryLog extends Model
{
    protected $fillable = [
        'pharmacy_id',
        'order_id',
        'driver_name',
        'trip_cost',
        'completed_at',
    ];

    public function pharmacy()
    {
        return $this->belongsTo(User::class, 'pharmacy_id');
    }

    public function order()
    {
        return $this->belongsTo(Order::class);
    }
}
