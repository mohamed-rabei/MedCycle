<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class WasteInventory extends Model
{
    protected $fillable = [
        'pharmacy_id',
        'category',
        'quantity',
    ];

    public function pharmacy()
    {
        return $this->belongsTo(User::class, 'pharmacy_id');
    }
}
