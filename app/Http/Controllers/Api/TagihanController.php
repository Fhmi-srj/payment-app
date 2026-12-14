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
            $targetSql = $this->buildCustomTargetSql($cs);
            $paidSql = $this->buildCustomPaidSql($label);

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
        $tahunAjaranId = $this->resolveTahunAjaranId($request);

        $query = Santri::with('lembaga')
            ->where('status', 'AKTIF')
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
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
        $santri->load(['lembaga', 'tahunAjaran']);
        $settings = TagihanSetting::where('aktif', true)->get();
        $legacyKeys = TagihanSetting::getLegacyKeys();
        
        // Get paid months for this santri
        $paidMonths = DB::table('transaksi_items')
            ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
            ->where('transaksis.santri_id', $santri->id)
            ->where('transaksi_items.nama', 'like', '%Syahriyah%')
            ->whereNotNull('transaksi_items.bulan')
            ->select('transaksi_items.bulan', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
            ->groupBy('transaksi_items.bulan')
            ->get();

        $paidMap = [];
        foreach ($paidMonths as $pm) {
            $paidMap[(int) $pm->bulan] = (int) $pm->total_paid;
        }

        $syahriyahSetting = TagihanSetting::where('key', 'syahriyah')->first();
        $syahriyahData = $this->buildSyahriyahMonths($santri, $paidMap, $syahriyahSetting);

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
                $item['bulan_detail'] = $syahriyahData['months'];
                $item['nominal_per_bulan'] = $syahriyahData['nominal_per_bulan'];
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

    public function summary(Request $request)
    {
        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $aktif = Santri::where('status', 'AKTIF')
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId));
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
                
                $targetSql = $this->buildCustomTargetSql($setting);
                $paidSql = $this->buildCustomPaidSql($label);
                
                $fieldSisaSql = "GREATEST(0, {$targetSql} - {$paidSql})";
                
                $result = DB::table('santris')
                    ->where('status', 'AKTIF')
                    ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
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
        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $query = Santri::where('status', 'AKTIF')
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId));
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
                $paidMap[$pm->santri_id][(int) $pm->bulan] = (int) $pm->total_paid;
            }
        }

        // Get syahriyah settings (supports split nominal by yayasan)
        $syahriyahSetting = TagihanSetting::where('key', 'syahriyah')->first();
        $fallbackNominal = $request->filled('nominal_syahriyah') ? (int) $request->nominal_syahriyah : 400000;

        $reportData = $santris->map(function ($s) use ($paidMap, $syahriyahSetting, $fallbackNominal) {
            $syahriyahData = $this->buildSyahriyahMonths($s, $paidMap[$s->id] ?? [], $syahriyahSetting, $fallbackNominal);
            return [
                'id' => $s->id,
                'nama' => $s->nama,
                'lembaga' => $s->lembaga ? $s->lembaga->nama : '-',
                'kelas' => $s->kelas,
                'months' => array_map(fn($m) => ['paid' => $m['paid'], 'sisa' => $m['sisa']], $syahriyahData['months']),
                'syahriyah_sisa' => $s->syahriyah,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $reportData,
        ]);
    }

    /**
     * Build JSON target-amount SQL expression for a custom tagihan setting.
     */
    private function buildCustomTargetSql(TagihanSetting $setting): string
    {
        $safeKey = preg_replace('/[^a-zA-Z0-9_]/', '', (string) $setting->key);
        $jsonPath = DB::getPdo()->quote('$.' . '"' . $safeKey . '"');
        $jsonExtract = "CAST(JSON_UNQUOTE(JSON_EXTRACT(santris.custom_tagihans, {$jsonPath})) AS UNSIGNED)";

        if ($setting->has_custom_nominal) {
            $wisuda = (int) ($setting->nominal_wisudawan ?? 0);
            $nonWisuda = (int) ($setting->nominal_non_wisudawan ?? 0);
            $baseTargetSql = "IF(santris.kelas = '3', {$wisuda}, {$nonWisuda})";
            return "COALESCE({$jsonExtract}, {$baseTargetSql})";
        }

        $nominal = (int) ($setting->nominal ?? 0);
        return "COALESCE({$jsonExtract}, {$nominal})";
    }

    /**
     * Build escaped paid-amount SQL subquery for a custom tagihan label.
     */
    private function buildCustomPaidSql(string $label): string
    {
        $quotedLike = DB::getPdo()->quote(addcslashes($label, '\\%_') . '%');
        return "(SELECT COALESCE(SUM(ti.nominal), 0) FROM transaksi_items ti INNER JOIN transaksis t ON t.id = ti.transaksi_id WHERE t.santri_id = santris.id AND ti.nama LIKE {$quotedLike})";
    }

    /**
     * Build 12-month Syahriyah breakdown respecting yayasan tariff split and santri.syahriyah balance.
     */
    private function buildSyahriyahMonths(Santri $santri, array $paidMapForSantri, ?TagihanSetting $setting, int $fallbackNominal = 400000): array
    {
        $nominalPerBulan = $setting?->nominal ?: $fallbackNominal;
        if ($setting && !empty($setting->is_split_by_yayasan)) {
            $isNonSimbang = stripos((string) $santri->yayasan, 'non') !== false;
            $nominalPerBulan = $isNonSimbang
                ? ($setting->nominal_non_simbang ?: $nominalPerBulan)
                : ($setting->nominal_simbang ?: $nominalPerBulan);
        }

        $totalSisaTarget = max(0, (int) $santri->syahriyah);
        $bulanNames = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];

        $months = [];
        $rawSum = 0;
        for ($m = 0; $m < 12; $m++) {
            $paid = (int) ($paidMapForSantri[$m] ?? 0);
            $sisa = $totalSisaTarget <= 0 ? 0 : max(0, $nominalPerBulan - $paid);
            $rawSum += $sisa;
            $months[$m] = [
                'bulan' => $m,
                'nama' => $bulanNames[$m],
                'nominal' => $nominalPerBulan,
                'paid' => $paid,
                'sisa' => $sisa,
                'lunas' => $sisa <= 0,
            ];
        }

        // Reconcile per-month sum with actual santri.syahriyah when yayasan switched mid-year or a month was paid twice
        if ($totalSisaTarget > 0 && $rawSum !== $totalSisaTarget) {
            if ($rawSum > $totalSisaTarget) {
                $excess = $rawSum - $totalSisaTarget;
                for ($m = 0; $m < 12 && $excess > 0; $m++) {
                    if ($months[$m]['sisa'] <= 0) continue;
                    $deduct = min($months[$m]['sisa'], $excess);
                    $months[$m]['sisa'] -= $deduct;
                    $months[$m]['lunas'] = $months[$m]['sisa'] <= 0;
                    $excess -= $deduct;
                }
            } else {
                $deficit = $totalSisaTarget - $rawSum;
                $altNominal = $setting?->nominal_non_simbang ?: $nominalPerBulan;
                if ($altNominal > $nominalPerBulan) {
                    for ($m = 0; $m < 12 && $deficit > 0; $m++) {
                        $room = max(0, $altNominal - $months[$m]['paid'] - $months[$m]['sisa']);
                        if ($room <= 0) continue;
                        $add = min($room, $deficit);
                        $months[$m]['sisa'] += $add;
                        $months[$m]['lunas'] = false;
                        $deficit -= $add;
                    }
                }
                if ($deficit > 0) {
                    $targetMonth = 11;
                    for ($m = 0; $m < 12; $m++) {
                        if ($months[$m]['sisa'] > 0) {
                            $targetMonth = $m;
                            break;
                        }
                    }
                    $months[$targetMonth]['sisa'] += $deficit;
                    $months[$targetMonth]['lunas'] = false;
                }
            }
        }

        return [
            'nominal_per_bulan' => $nominalPerBulan,
            'months' => $months,
        ];
    }
}
