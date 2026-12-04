<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TagihanSetting extends Model
{
    protected $fillable = [
        'key', 'label', 'icon', 'nominal', 'nominal_wisudawan', 'nominal_non_wisudawan',
        'aktif', 'is_custom', 'has_custom_nominal',
        'is_split_by_yayasan', 'nominal_simbang', 'nominal_non_simbang',
    ];

    protected $casts = [
        'nominal' => 'integer',
        'nominal_wisudawan' => 'integer',
        'nominal_non_wisudawan' => 'integer',
        'aktif' => 'boolean',
        'is_custom' => 'boolean',
        'has_custom_nominal' => 'boolean',
        'is_split_by_yayasan' => 'boolean',
        'nominal_simbang' => 'integer',
        'nominal_non_simbang' => 'integer',
    ];

    /**
     * Get all settings as a key => data map
     */
    public static function getAllAsMap()
    {
        $settings = self::all();
        $map = [];
        foreach ($settings as $s) {
            $map[$s->key] = [
                'id' => $s->id,
                'label' => $s->label,
                'icon' => $s->icon,
                'nominal' => $s->nominal,
                'nominal_wisudawan' => $s->nominal_wisudawan,
                'nominal_non_wisudawan' => $s->nominal_non_wisudawan,
                'aktif' => $s->aktif,
                'is_custom' => $s->is_custom,
                'has_custom_nominal' => $s->has_custom_nominal,
                'is_split_by_yayasan' => $s->is_split_by_yayasan,
                'nominal_simbang' => $s->nominal_simbang,
                'nominal_non_simbang' => $s->nominal_non_simbang,
            ];
        }
        return $map;
    }

    /**
     * Get all settings as a list (for frontend CRUD)
     */
    public static function getAllAsList()
    {
        return self::orderBy('id')->get()->map(function ($s) {
            return [
                'id' => $s->id,
                'key' => $s->key,
                'label' => $s->label,
                'icon' => $s->icon,
                'nominal' => $s->nominal,
                'nominal_wisudawan' => $s->nominal_wisudawan,
                'nominal_non_wisudawan' => $s->nominal_non_wisudawan,
                'aktif' => $s->aktif,
                'is_custom' => $s->is_custom,
                'has_custom_nominal' => $s->has_custom_nominal,
                'is_split_by_yayasan' => $s->is_split_by_yayasan,
                'nominal_simbang' => $s->nominal_simbang,
                'nominal_non_simbang' => $s->nominal_non_simbang,
            ];
        });
    }

    /**
     * Get the list of legacy field keys that have columns in santris table
     */
    public static function getLegacyKeys()
    {
        return ['daftar_ulang', 'syahriyah', 'haflah', 'seragam', 'study_tour', 'kartu_santri'];
    }
}
