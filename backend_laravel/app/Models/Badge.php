<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Badge extends Model
{
    protected $fillable = [
        'user_id',
        'type',
        'awarded_at',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
