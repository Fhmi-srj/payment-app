<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Santri;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class WaliController extends Controller
{
    /**
     * Autocomplete santri names for typeahead (public)
     */
    public function autocomplete(Request $request)
    {
        $q = $request->get('q', '');
        if (strlen($q) < 2) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $tahunAjaranId = $this->resolveTahunAjaranId($request, true);
        $santris = Santri::with('lembaga')
            ->where('status', 'AKTIF')
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
            ->where('nama', 'like', '%' . $q . '%')
            ->select('id', 'nama', 'lembaga_id', 'kelas',
                DB::raw('(daftar_ulang + syahriyah + haflah + seragam + study_tour + sekolah + kartu_santri) as total_tagihan'))
            ->orderBy('nama')
            ->limit(10)
            ->get()
            ->map(function($s) {
                return [
                    'id' => $s->id,
                    'nama' => $s->nama,
                    'lembaga' => $s->lembaga ? $s->lembaga->nama : '-',
                    'kelas' => $s->kelas,
                    'total_tagihan' => $s->total_tagihan,
                ];
            });

        return response()->json(['success' => true, 'data' => $santris]);
    }

    /**
     * Search santri by name for wali portal (public access with simple auth)
     */
    public function cekTagihan(Request $request)
    {
        $request->validate([
            'nama' => 'required|string|min:3',
        ]);

        $tahunAjaranId = $this->resolveTahunAjaranId($request, true);
        $santris = Santri::with('lembaga')
            ->where('status', 'AKTIF')
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
            ->where('nama', 'like', '%' . $request->nama . '%')
            ->select('id', 'nama', 'lembaga_id', 'kelas',
                DB::raw('(daftar_ulang + syahriyah + haflah + seragam + study_tour + sekolah + kartu_santri) as total_tagihan'))
            ->orderBy('nama')
            ->limit(10)
            ->get()
            ->map(function($s) {
                return [
                    'id' => $s->id,
                    'nama' => $s->nama,
                    'lembaga' => $s->lembaga ? $s->lembaga->nama : '-',
                    'kelas' => $s->kelas,
                    'total_tagihan' => $s->total_tagihan,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $santris,
        ]);
    }

    /**
     * Get detail tagihan for a specific santri
     */
    public function detailTagihan(Santri $santri)
    {
        $moneyFields = [
            'daftar_ulang' => 'Daftar Ulang',
            'syahriyah' => 'Syahriyah',
            'haflah' => 'Haflah',
            'seragam' => 'Seragam',
            'study_tour' => 'Study Tour',
            'sekolah' => 'Sekolah',
            'kartu_santri' => 'Kartu Santri',
        ];

        $breakdown = [];
        $totalTagihan = 0;
        foreach ($moneyFields as $field => $label) {
            $sisa = $santri->$field;
            $totalTagihan += $sisa;
            $breakdown[] = [
                'jenis' => $label,
                'sisa' => $sisa,
                'lunas' => $sisa <= 0,
            ];
        }

        // Get payment history
        $riwayat = $santri->transaksis()
            ->where('metode', '!=', 'Pemutihan')
            ->with('items:id,transaksi_id,nama,nominal,bulan')
            ->orderBy('tanggal', 'desc')
            ->limit(20)
            ->get()
            ->map(function ($t) {
                return [
                    'id' => $t->id,
                    'tanggal' => $t->tanggal,
                    'total' => $t->total,
                    'metode' => $t->metode,
                    'items' => $t->items->map(fn($i) => ['nama' => $i->nama, 'nominal' => $i->nominal]),
                ];
            });

        $santriData = $santri->only('id', 'nama', 'kelas');
        $santriData['lembaga'] = $santri->lembaga ? $santri->lembaga->nama : '-';

        return response()->json([
            'success' => true,
            'data' => [
                'santri' => $santriData,
                'breakdown' => $breakdown,
                'total_tagihan' => $totalTagihan,
                'riwayat' => $riwayat,
            ],
        ]);
    }
}
