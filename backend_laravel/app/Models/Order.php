<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    protected $fillable = [
        'user_id',
        'pharmacy_id',
        'category',
        'quantity',
        'governorate',
        'city',
        'image_path',
        'location_url',
        'lat',
        'lng',
        'status',
        'notes',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function pharmacy()
    {
        return $this->belongsTo(User::class, 'pharmacy_id');
    }

    public function deliveryLog()
    {
        return $this->hasOne(PharmacyDeliveryLog::class);
    }
}
