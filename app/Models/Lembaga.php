<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Lembaga extends Model
{
    protected $fillable = ['nama'];

    public function santris()
    {
        return $this->hasMany(Santri::class);
    }
}
