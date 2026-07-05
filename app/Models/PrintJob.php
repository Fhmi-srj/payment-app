<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PrintJob extends Model
{
    protected $fillable = [
        'transaksi_id',
        'receipt_data',
        'status',
        'error_message',
        'attempts',
    ];

    protected $casts = [
        'receipt_data' => 'array',
        'attempts' => 'integer',
    ];

    public function transaksi()
    {
        return $this->belongsTo(Transaksi::class);
    }
}
