<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Santri;
use App\Models\TagihanSetting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TagihanController extends Controller
{
    private function buildTotalTagihanSql()
    {
        $legacyKeys = TagihanSetting::getLegacyKeys();
        $legacySum = implode(' + ', $legacyKeys);
        
        $customSettings = TagihanSetting::where('is_custom', true)->where('aktif', true)->get();
        $customSumParts = [];
        
        foreach ($customSettings as $cs) {
            $label = $cs->label ?? $cs->key;
            
            $jsonExtract = "CAST(JSON_UNQUOTE(JSON_EXTRACT(santris.custom_tagihans, '$.\"{$cs->key}\"')) AS UNSIGNED)";
            
            if ($cs->has_custom_nominal) {
                $wisuda = $cs->nominal_wisudawan ?? 0;
                $nonWisuda = $cs->nominal_non_wisudawan ?? 0;
                $baseTargetSql = "IF(santris.kelas = '3', {$wisuda}, {$nonWisuda})";
                $targetSql = "COALESCE({$jsonExtract}, {$baseTargetSql})";
            } else {
                $nominal = $cs->nominal ?? 0;
                $targetSql = "COALESCE({$jsonExtract}, {$nominal})";
            }
            
            $paidSql = "(SELECT COALESCE(SUM(ti.nominal), 0) FROM transaksi_items ti INNER JOIN transaksis t ON t.id = ti.transaksi_id WHERE t.santri_id = santris.id AND ti.nama LIKE '{$label}%')";
            
            $customSumParts[] = "GREATEST(0, {$targetSql} - {$paidSql})";
        }
        
        $totalTagihanSql = "({$legacySum})";
        if (count($customSumParts) > 0) {
            $totalTagihanSql = "({$legacySum}) + " . implode(' + ', $customSumParts);
        }
        
        return $totalTagihanSql;
    }

    public function index(Request $request)
    {
        $totalTagihanSql = $this->buildTotalTagihanSql();

        $query = Santri::where('status', 'AKTIF')
            ->select('*', DB::raw("{$totalTagihanSql} as total_tagihan"));

        // Filter lembaga
        if ($request->filled('lembaga')) {
            $query->where('lembaga_id', $request->lembaga);
        }

        // Filter kelas
        if ($request->filled('kelas')) {
            $query->where('kelas', $request->kelas);
        }

        // Filter status bayar
        if ($request->filled('status_bayar')) {
            if ($request->status_bayar === 'lunas') {
                $query->whereRaw("{$totalTagihanSql} <= 0");
            } elseif ($request->status_bayar === 'nunggak') {
                $query->whereRaw("{$totalTagihanSql} > 0");
            }
        }

        // Search
        if ($request->filled('search')) {
            $query->where('nama', 'like', '%' . $request->search . '%');
        }

        $santris = $query->orderByDesc('total_tagihan')->get();

        return response()->json([
            'success' => true,
            'data' => $santris,
        ]);
    }

    public function show(Santri $santri)
    {
        $settings = TagihanSetting::where('aktif', true)->get();
        $legacyKeys = TagihanSetting::getLegacyKeys();
        
        $syahriyahSetting = $settings->firstWhere('key', 'syahriyah');
        $nominalPerBulan = $syahriyahSetting ? $syahriyahSetting->nominal : 200000;

        // Get paid months for this santri (for Syahriyah)
        $paidMonths = DB::table('transaksi_items')
            ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
            ->where('transaksis.santri_id', $santri->id)
            ->where('transaksi_items.nama', 'like', '%Syahriyah%')
            ->whereNotNull('transaksi_items.bulan')
            ->select('transaksi_items.bulan', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
            ->groupBy('transaksi_items.bulan')
            ->get()
            ->keyBy('bulan');

        $bulanNames = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];

        $breakdown = [];
        $totalTagihan = 0;
        
        foreach ($settings as $setting) {
            $label = $setting->label ?? ucwords(str_replace('_', ' ', $setting->key));
            
            if (in_array($setting->key, $legacyKeys)) {
                $sisa = $santri->{$setting->key};
            } else {
                $paidSql = DB::table('transaksi_items')
                    ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                    ->where('transaksis.santri_id', $santri->id)
                    ->where('transaksi_items.nama', 'LIKE', $label . '%')
                    ->sum('transaksi_items.nominal');
                
                $override = is_array($santri->custom_tagihans) && isset($santri->custom_tagihans[$setting->key]) 
                            ? (int) $santri->custom_tagihans[$setting->key] 
                            : null;
                
                if ($override !== null) {
                    $target = $override;
                } else if ($setting->has_custom_nominal) {
                    $target = ($santri->kelas == '3') ? ($setting->nominal_wisudawan ?? 0) : ($setting->nominal_non_wisudawan ?? 0);
                } else {
                    $target = $setting->nominal ?? 0;
                }
                
                $sisa = max(0, $target - $paidSql);
            }
            
            $totalTagihan += $sisa;
            
            $item = [
                'jenis' => $label,
                'field' => $setting->key,
                'sisa' => $sisa,
                'lunas' => $sisa <= 0,
            ];

            // Add monthly detail for syahriyah
            if ($setting->key === 'syahriyah') {
                $bulanDetail = [];
                for ($m = 0; $m < 12; $m++) {
                    $paid = isset($paidMonths[$m]) ? (int) $paidMonths[$m]->total_paid : 0;
                    $sisaBulan = max(0, $nominalPerBulan - $paid);
                    $bulanDetail[] = [
                        'bulan' => $m,
                        'nama' => $bulanNames[$m],
                        'nominal' => $nominalPerBulan,
                        'paid' => $paid,
                        'sisa' => $sisaBulan,
                        'lunas' => $sisaBulan <= 0,
                    ];
                }
                $item['bulan_detail'] = $bulanDetail;
                $item['nominal_per_bulan'] = $nominalPerBulan;
            }

            $breakdown[] = $item;
        }

        // Get payment history for this santri
        $riwayat = $santri->transaksis()
            ->where('metode', '!=', 'Pemutihan')
            ->with('items')
            ->orderBy('tanggal', 'desc')
            ->limit(10)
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

        return response()->json([
            'success' => true,
            'data' => [
                'santri' => $santri,
                'breakdown' => $breakdown,
                'total_tagihan' => $totalTagihan,
                'riwayat' => $riwayat,
            ],
        ]);
    }

    public function summary()
    {
        $aktif = Santri::where('status', 'AKTIF');
        $totalSantri = (clone $aktif)->count();
        
        $totalTagihanSql = $this->buildTotalTagihanSql();
        $santriNunggak = (clone $aktif)->whereRaw("{$totalTagihanSql} > 0")->count();
        $santriLunas = $totalSantri - $santriNunggak;

        $totalTunggakan = (clone $aktif)->sum(DB::raw($totalTagihanSql));

        $settings = TagihanSetting::where('aktif', true)->get();
        $legacyKeys = TagihanSetting::getLegacyKeys();
        
        $breakdownJenis = [];
        
        foreach ($settings as $setting) {
            $label = $setting->label ?? ucwords(str_replace('_', ' ', $setting->key));
            
            if (in_array($setting->key, $legacyKeys)) {
                $sisa = (clone $aktif)->where($setting->key, '>', 0)->sum($setting->key);
                $jumlah = (clone $aktif)->where($setting->key, '>', 0)->count();
            } else {
                // For custom setting, we must sum GREATEST(0, Target - Paid) for all active santri
                
                $jsonExtract = "CAST(JSON_UNQUOTE(JSON_EXTRACT(santris.custom_tagihans, '$.\"{$setting->key}\"')) AS UNSIGNED)";
                
                if ($setting->has_custom_nominal) {
                    $wisuda = $setting->nominal_wisudawan ?? 0;
                    $nonWisuda = $setting->nominal_non_wisudawan ?? 0;
                    $baseTargetSql = "IF(santris.kelas = '3', {$wisuda}, {$nonWisuda})";
                    $targetSql = "COALESCE({$jsonExtract}, {$baseTargetSql})";
                } else {
                    $nominal = $setting->nominal ?? 0;
                    $targetSql = "COALESCE({$jsonExtract}, {$nominal})";
                }
                $paidSql = "(SELECT COALESCE(SUM(ti.nominal), 0) FROM transaksi_items ti INNER JOIN transaksis t ON t.id = ti.transaksi_id WHERE t.santri_id = santris.id AND ti.nama LIKE '{$label}%')";
                
                $fieldSisaSql = "GREATEST(0, {$targetSql} - {$paidSql})";
                
                $result = DB::table('santris')
                    ->where('status', 'AKTIF')
                    ->whereRaw("{$fieldSisaSql} > 0")
                    ->selectRaw("SUM({$fieldSisaSql}) as total_sisa, COUNT(*) as jumlah_santri")
                    ->first();
                    
                $sisa = $result->total_sisa ?? 0;
                $jumlah = $result->jumlah_santri ?? 0;
            }
            
            if ($sisa > 0) {
                $breakdownJenis[] = [
                    'jenis' => $label,
                    'field' => $setting->key,
                    'total_sisa' => (int) $sisa,
                    'jumlah_santri' => $jumlah,
                ];
            }
        }

        return response()->json([
            'success' => true,
            'data' => [
                'total_santri' => $totalSantri,
                'santri_nunggak' => $santriNunggak,
                'santri_lunas' => $santriLunas,
                'total_tunggakan' => (int) $totalTunggakan,
                'breakdown_jenis' => $breakdownJenis,
            ],
        ]);
    }

    public function report(Request $request)
    {
        $query = Santri::where('status', 'AKTIF');
        $totalTagihanSql = $this->buildTotalTagihanSql();

        if ($request->filled('lembaga')) {
            $query->where('lembaga_id', $request->lembaga);
        }
        if ($request->filled('kelas')) {
            $query->where('kelas', $request->kelas);
        }
        if ($request->filled('status_bayar')) {
            if ($request->status_bayar === 'lunas') {
                $query->whereRaw("{$totalTagihanSql} <= 0");
            } elseif ($request->status_bayar === 'nunggak') {
                $query->whereRaw("{$totalTagihanSql} > 0");
            }
        }
        if ($request->filled('search')) {
            $query->where('nama', 'like', '%' . $request->search . '%');
        }

        $santris = $query->with('lembaga')->orderBy('nama')->get();

        // Get paid months from transaksi_items for these santris
        $santriIds = $santris->pluck('id');
        
        $paidMap = [];
        if ($santriIds->isNotEmpty()) {
            $paidMonths = DB::table('transaksi_items')
                ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                ->whereIn('transaksis.santri_id', $santriIds)
                ->where('transaksi_items.nama', 'like', '%Syahriyah%')
                ->whereNotNull('transaksi_items.bulan')
                ->select('transaksis.santri_id', 'transaksi_items.bulan', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
                ->groupBy('transaksis.santri_id', 'transaksi_items.bulan')
                ->get();
                
            foreach ($paidMonths as $pm) {
                $paidMap[$pm->santri_id][$pm->bulan] = (int) $pm->total_paid;
            }
        }

        // Get nominal per bulan from settings database
        $syahriyahSetting = TagihanSetting::where('key', 'syahriyah')->first();
        $perBulan = $syahriyahSetting ? $syahriyahSetting->nominal : ($request->filled('nominal_syahriyah') ? (int) $request->nominal_syahriyah : 400000);

        $reportData = $santris->map(function ($s) use ($paidMap, $perBulan) {
            $months = [];
            $paid = $paidMap[$s->id] ?? [];
            for ($m = 0; $m < 12; $m++) {
                $paidAmount = $paid[$m] ?? 0;
                $sisa = max(0, $perBulan - $paidAmount);
                $months[$m] = [
                    'paid' => $paidAmount,
                    'sisa' => $sisa,
                ];
            }
            return [
                'id' => $s->id,
                'nama' => $s->nama,
                'lembaga' => $s->lembaga ? $s->lembaga->nama : '-',
                'kelas' => $s->kelas,
                'months' => $months,
                'syahriyah_sisa' => $s->syahriyah,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $reportData,
        ]);
    }
}
