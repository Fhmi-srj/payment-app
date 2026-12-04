<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PrintJob;
use App\Models\Santri;
use App\Models\TagihanSetting;
use App\Models\Transaksi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class KasirController extends Controller
{
    public function search(Request $request)
    {
        $query = Santri::where('status', 'AKTIF');
        
        $tahunAjaranId = $request->header('X-Tahun-Ajaran');
        if ($tahunAjaranId) {
            $query->where('tahun_ajaran_id', $tahunAjaranId);
        }

        if ($request->filled('q')) {
            $query->where('nama', 'like', '%' . $request->q . '%');
        }

        $santris = $query->orderBy('nama')->limit(20)->get();

        return response()->json([
            'success' => true,
            'data' => $santris,
        ]);
    }

    /**
     * Get santri detail with monthly payment status for Kasir
     */
    public function detail(Santri $santri)
    {
        $syahriyahSetting = TagihanSetting::where('key', 'syahriyah')->first();
        
        // Determine nominal per bulan based on yayasan split and tahun_ajaran_id
        if ($syahriyahSetting && $syahriyahSetting->is_split_by_yayasan) {
            $isSimbang = (strtolower(trim($santri->yayasan ?? '')) === 'simbangkulon');
            if ($santri->tahun_ajaran_id < 3) {
                // 2025/2026 or older: always use base rate (400.000)
                $nominalPerBulan = $syahriyahSetting->nominal_simbang ?? 400000;
            } else {
                // 2026/2027 or newer: apply split rate
                $nominalPerBulan = $isSimbang
                    ? ($syahriyahSetting->nominal_simbang ?? 400000)
                    : ($syahriyahSetting->nominal_non_simbang ?? 460000);
            }
        } else {
            $nominalPerBulan = $syahriyahSetting ? $syahriyahSetting->nominal : 200000;
        }

        // Get paid months
        $paidMonths = DB::table('transaksi_items')
            ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
            ->where('transaksis.santri_id', $santri->id)
            ->where('transaksi_items.nama', 'like', '%Syahriyah%')
            ->whereNotNull('transaksi_items.bulan')
            ->select('transaksi_items.bulan', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
            ->groupBy('transaksi_items.bulan')
            ->get()
            ->keyBy('bulan');

        $bulanDetail = [];
        for ($m = 0; $m < 12; $m++) {
            $paid = isset($paidMonths[$m]) ? (int) $paidMonths[$m]->total_paid : 0;
            $sisa = max(0, $nominalPerBulan - $paid);
            $bulanDetail[$m] = [
                'paid' => $paid,
                'sisa' => $sisa,
                'lunas' => $sisa <= 0,
            ];
        }

        $data = $santri->toArray();
        $data['syahriyah_bulan'] = $bulanDetail;
        $data['syahriyah_nominal_per_bulan'] = $nominalPerBulan;

        // Calculate custom billing type balances
        $customSettings = TagihanSetting::where('is_custom', true)->where('aktif', true)->get();
        foreach ($customSettings as $cs) {
            $label = $cs->label ?? $cs->key;
            $totalPaid = DB::table('transaksi_items')
                ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                ->where('transaksis.santri_id', $santri->id)
                ->where('transaksi_items.nama', 'LIKE', $label . '%')
                ->sum('transaksi_items.nominal');

            if ($cs->has_custom_nominal) {
                $nominal = ($santri->kelas == '3') 
                    ? ($cs->nominal_wisudawan ?? 0) 
                    : ($cs->nominal_non_wisudawan ?? 0);
            } else {
                $nominal = $cs->nominal ?? 0;
            }

            $data[$cs->key] = max(0, $nominal - $totalPaid);
        }

        return response()->json([
            'success' => true,
            'data' => $data,
        ]);
    }

    public function bayar(Request $request)
    {
        $request->validate([
            'santri_id' => 'required|exists:santris,id',
            'items' => 'required|array|min:1',
            'items.*.nama' => 'required|string',
            'items.*.nominal' => 'required|integer|min:1',
            'items.*.bulan' => 'nullable',
            'metode' => 'required|in:Cash,Transfer',
        ]);

        $santri = Santri::findOrFail($request->santri_id);

        // Build dynamic field map from tagihan settings
        $legacyKeys = TagihanSetting::getLegacyKeys();
        $allSettings = TagihanSetting::all();
        $fieldMap = [];
        foreach ($allSettings as $s) {
            $label = $s->label ?? ucwords(str_replace('_', ' ', $s->key));
            $fieldMap[$label] = [
                'key' => $s->key,
                'is_legacy' => in_array($s->key, $legacyKeys),
            ];
        }

        DB::beginTransaction();
        try {
            $total = collect($request->items)->sum('nominal');

            // Create transaksi
            $transaksi = Transaksi::create([
                'santri_id' => $santri->id,
                'tahun_ajaran_id' => $santri->tahun_ajaran_id,
                'user_id' => $request->user()->id,
                'tanggal' => now(),
                'total' => $total,
                'metode' => $request->metode,
            ]);

            // Create items
            foreach ($request->items as $item) {
                $transaksi->items()->create([
                    'nama' => $item['nama'],
                    'nominal' => $item['nominal'],
                    'bulan' => $item['bulan'] ?? null,
                ]);

                // Reduce santri's tagihan for legacy fields
                $itemName = $item['nama'];
                if (isset($fieldMap[$itemName]) && $fieldMap[$itemName]['is_legacy']) {
                    $field = $fieldMap[$itemName]['key'];
                    $santri->$field = max(0, $santri->$field - $item['nominal']);
                }

                // For bulanan (Syahriyah monthly), reduce from syahriyah
                if ($itemName !== 'Syahriyah' && str_starts_with($itemName, 'Syahriyah')) {
                    $santri->syahriyah = max(0, $santri->syahriyah - $item['nominal']);
                }
            }

            $santri->save();

            DB::commit();

            // Build receipt data for local print server
            $profil = TagihanSetting::where('key', 'profil_pondok')->first();
            $profilData = $profil ? (is_string($profil->value) ? json_decode($profil->value, true) : $profil->value) : [];

            $receiptData = [
                'nama_pondok' => $profilData['nama_pondok'] ?? 'Pondok Pesantren Nurul Huda An-Najjah',
                'alamat' => $profilData['alamat'] ?? '',
                'telepon' => $profilData['telepon'] ?? '',
                'no_transaksi' => 'TRX-' . str_pad($transaksi->id, 6, '0', STR_PAD_LEFT),
                'tanggal' => now()->translatedFormat('d F Y'),
                'waktu' => now()->format('H:i'),
                'santri_nama' => $santri->nama,
                'santri_kelas' => $santri->kelas ?? '-',
                'santri_lembaga' => $santri->lembaga->nama ?? '-',
                'items' => collect($request->items)->map(fn($item) => [
                    'label' => $item['nama'],
                    'nominal' => $item['nominal'],
                ])->toArray(),
                'total' => $total,
                'metode' => $request->metode,
            ];

            // Print job creation removed because printing is now handled 
            // directly by the frontend to the local print server (localhost:9100)

            return response()->json([
                'success' => true,
                'message' => 'Pembayaran berhasil disimpan',
                'data' => $transaksi->load('items', 'santri'),
                'receipt_data' => $receiptData,
            ]);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Gagal memproses pembayaran: ' . $e->getMessage(),
            ], 500);
        }
    }
}
