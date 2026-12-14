<?php

namespace App\Http\Controllers;

use App\Models\TahunAjaran;
use Illuminate\Http\Request;

abstract class Controller
{
    /**
     * Resolve selected Tahun Ajaran ID from header/query, defaulting to active year.
     */
    protected function resolveTahunAjaranId(Request $request, bool $activeOnly = false): ?int
    {
        if (!$activeOnly) {
            $selected = $request->header('X-Tahun-Ajaran') ?: $request->input('tahun_ajaran_id');
            if ($selected !== null && $selected !== '') {
                return (int) $selected;
            }
        }

        return TahunAjaran::where('is_active', true)->value('id');
    }
}
