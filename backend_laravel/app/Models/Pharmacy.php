<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pharmacy extends Model
{
    protected $fillable = [
        'user_id',
        'address',
        'license_number',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
