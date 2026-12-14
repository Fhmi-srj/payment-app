<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\TagihanSetting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class SettingController extends Controller
{
    /**
     * Get all tagihan settings as a list for CRUD
     */
    public function tagihanIndex()
    {
        return response()->json([
            'success' => true,
            'data' => TagihanSetting::getAllAsMap(),
            'list' => TagihanSetting::getAllAsList(),
        ]);
    }

    /**
     * Create a new jenis tagihan
     */
    public function tagihanCreate(Request $request)
    {
        $request->validate([
            'label' => 'required|string|max:255',
            'icon' => 'nullable|string|max:255',
            'nominal' => 'nullable|integer|min:0',
            'has_custom_nominal' => 'nullable|boolean',
            'nominal_wisudawan' => 'nullable|integer|min:0',
            'nominal_non_wisudawan' => 'nullable|integer|min:0',
        ]);

        // Generate key from label
        $key = Str::slug($request->label, '_');
        
        // Ensure unique key
        $baseKey = $key;
        $counter = 1;
        while (TagihanSetting::where('key', $key)->exists()) {
            $key = $baseKey . '_' . $counter;
            $counter++;
        }

        $hasCustomNominal = filter_var($request->has_custom_nominal ?? false, FILTER_VALIDATE_BOOLEAN);

        $setting = TagihanSetting::create([
            'key' => $key,
            'label' => $request->label,
            'icon' => $request->icon ?? 'fas fa-money-bill-wave',
            'nominal' => $hasCustomNominal ? 0 : intval($request->nominal ?? 0),
            'nominal_wisudawan' => $hasCustomNominal ? intval($request->nominal_wisudawan ?? 0) : null,
            'nominal_non_wisudawan' => $hasCustomNominal ? intval($request->nominal_non_wisudawan ?? 0) : null,
            'aktif' => true,
            'is_custom' => true,
            'has_custom_nominal' => $hasCustomNominal,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jenis tagihan berhasil ditambahkan',
            'data' => $setting,
        ]);
    }

    /**
     * Update a jenis tagihan (label, icon, nominal, has_custom_nominal)
     */
    public function tagihanUpdateSingle(Request $request, $id)
    {
        $setting = TagihanSetting::findOrFail($id);

        $request->validate([
            'label' => 'sometimes|string|max:255',
            'icon' => 'sometimes|string|max:255',
            'nominal' => 'nullable|integer|min:0',
            'has_custom_nominal' => 'nullable|boolean',
            'nominal_wisudawan' => 'nullable|integer|min:0',
            'nominal_non_wisudawan' => 'nullable|integer|min:0',
            'aktif' => 'nullable|boolean',
        ]);

        $updates = [];

        if ($request->has('label')) {
            $updates['label'] = $request->label;
        }
        if ($request->has('icon')) {
            $updates['icon'] = $request->icon;
        }
        if ($request->has('aktif')) {
            $updates['aktif'] = filter_var($request->aktif, FILTER_VALIDATE_BOOLEAN);
        }
        if ($request->has('has_custom_nominal')) {
            $hasCustomNominal = filter_var($request->has_custom_nominal, FILTER_VALIDATE_BOOLEAN);
            $updates['has_custom_nominal'] = $hasCustomNominal;
            
            if ($hasCustomNominal) {
                $updates['nominal'] = 0;
                if ($request->has('nominal_wisudawan')) {
                    $updates['nominal_wisudawan'] = intval($request->nominal_wisudawan);
                }
                if ($request->has('nominal_non_wisudawan')) {
                    $updates['nominal_non_wisudawan'] = intval($request->nominal_non_wisudawan);
                }
            } else {
                if ($request->has('nominal')) {
                    $updates['nominal'] = intval($request->nominal);
                }
                $updates['nominal_wisudawan'] = null;
                $updates['nominal_non_wisudawan'] = null;
            }
        } else {
            if ($request->has('nominal')) {
                $updates['nominal'] = intval($request->nominal);
            }
            if ($request->has('nominal_wisudawan')) {
                $updates['nominal_wisudawan'] = intval($request->nominal_wisudawan);
            }
            if ($request->has('nominal_non_wisudawan')) {
                $updates['nominal_non_wisudawan'] = intval($request->nominal_non_wisudawan);
            }
        }

        $setting->update($updates);

        return response()->json([
            'success' => true,
            'message' => 'Jenis tagihan berhasil diperbarui',
            'data' => $setting->fresh(),
        ]);
    }

    /**
     * Save/update tagihan settings (batch update for nominal sync)
     */
    public function tagihanStore(Request $request)
    {
        $request->validate([
            'settings' => 'required|array',
        ]);

        $legacyKeys = TagihanSetting::getLegacyKeys();

        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $updateMode = $request->update_mode ?? 'reset';

        DB::beginTransaction();
        try {
            foreach ($request->settings as $key => $data) {
                $settingRecord = TagihanSetting::where('key', $key)->first();
                if (!$settingRecord) continue;

                $oldSetting = $settingRecord;
                $isChanged = false;
                
                $oldWisuda = 0; $oldNonWisuda = 0; $oldNominal = 0;

                // Determine prefix for matching transaksi_items
                $prefix = $settingRecord->label ?? $key;

                if ($settingRecord->has_custom_nominal) {
                    $oldWisuda = $oldSetting->nominal_wisudawan ?? 0;
                    $oldNonWisuda = $oldSetting->nominal_non_wisudawan ?? 0;
                    $newWisuda = intval($data['nominal_wisudawan'] ?? 0);
                    $newNonWisuda = intval($data['nominal_non_wisudawan'] ?? 0);
                    if ($oldWisuda !== $newWisuda || $oldNonWisuda !== $newNonWisuda) {
                        $isChanged = true;
                    }
                } else {
                    $oldNominal = $oldSetting->nominal ?? 0;
                    $newNominal = intval($data['nominal'] ?? 0);
                    if ($oldNominal !== $newNominal) {
                        $isChanged = true;
                    }
                }

                if ($isChanged && in_array($key, $legacyKeys)) {
                    if ($updateMode === 'reset') {
                        // Decrement total on parent transactions first (scoped to current tahun_ajaran_id)
                        $itemsToDelete = DB::table('transaksi_items')
                            ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                            ->where('transaksi_items.nama', 'LIKE', $prefix . '%')
                            ->when($tahunAjaranId, fn($q) => $q->where('transaksis.tahun_ajaran_id', $tahunAjaranId))
                            ->select('transaksi_items.id', 'transaksi_items.transaksi_id', 'transaksi_items.nominal')
                            ->get();
                        if ($itemsToDelete->isNotEmpty()) {
                            foreach ($itemsToDelete as $item) {
                                DB::table('transaksis')
                                    ->where('id', $item->transaksi_id)
                                    ->decrement('total', $item->nominal);
                            }

                            DB::table('transaksi_items')->whereIn('id', $itemsToDelete->pluck('id'))->delete();

                            DB::table('transaksis')
                                ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
                                ->where('total', '<=', 0)
                                ->delete();
                        }
                    } elseif ($updateMode === 'keep') {
                        // Penyesuaian/Pemutihan Sistem
                        if ($settingRecord->has_custom_nominal) {
                            $diffWisuda = $newWisuda - $oldWisuda;
                            $diffNonWisuda = $newNonWisuda - $oldNonWisuda;
                            if ($diffWisuda > 0 || $diffNonWisuda > 0) {
                                $paidSantris = DB::table('transaksi_items')
                                    ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                                    ->join('santris', 'santris.id', '=', 'transaksis.santri_id')
                                    ->where('transaksi_items.nama', 'LIKE', $prefix . '%')
                                    ->when($tahunAjaranId, fn($q) => $q->where('transaksis.tahun_ajaran_id', $tahunAjaranId))
                                    ->select('transaksis.santri_id', 'santris.kelas', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
                                    ->groupBy('transaksis.santri_id', 'santris.kelas')
                                    ->having('total_paid', '>', 0)
                                    ->get();

                                $pemutihanItems = [];
                                foreach ($paidSantris as $ps) {
                                    $diff = ($ps->kelas == '3') ? $diffWisuda : $diffNonWisuda;
                                    if ($diff > 0) {
                                        $transaksiId = DB::table('transaksis')->insertGetId([
                                            'santri_id' => $ps->santri_id,
                                            'user_id' => auth()->id() ?? 1,
                                            'tahun_ajaran_id' => $tahunAjaranId,
                                            'tanggal' => now(),
                                            'total' => $diff,
                                            'metode' => 'Pemutihan',
                                            'created_at' => now(),
                                            'updated_at' => now(),
                                        ]);
                                        $pemutihanItems[] = [
                                            'transaksi_id' => $transaksiId,
                                            'nama' => "{$prefix} (Pemutihan)",
                                            'nominal' => $diff,
                                            'bulan' => null,
                                        ];
                                    }
                                }
                                if (count($pemutihanItems) > 0) {
                                    DB::table('transaksi_items')->insert($pemutihanItems);
                                }
                            }
                        } else {
                            $diff = $newNominal - $oldNominal;
                            if ($diff > 0) {
                                if ($key === 'syahriyah') {
                                    $paidMonths = DB::table('transaksi_items')
                                        ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                                        ->where('transaksi_items.nama', 'LIKE', $prefix . '%')
                                        ->when($tahunAjaranId, fn($q) => $q->where('transaksis.tahun_ajaran_id', $tahunAjaranId))
                                        ->whereNotNull('transaksi_items.bulan')
                                        ->select('transaksis.santri_id', 'transaksi_items.bulan', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
                                        ->groupBy('transaksis.santri_id', 'transaksi_items.bulan')
                                        ->having('total_paid', '>', 0)
                                        ->get();

                                    $pemutihanItems = [];
                                    $bulanNames = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
                                    foreach ($paidMonths as $pm) {
                                        $transaksiId = DB::table('transaksis')->insertGetId([
                                            'santri_id' => $pm->santri_id,
                                            'user_id' => auth()->id() ?? 1,
                                            'tahun_ajaran_id' => $tahunAjaranId,
                                            'tanggal' => now(),
                                            'total' => $diff,
                                            'metode' => 'Pemutihan',
                                            'created_at' => now(),
                                            'updated_at' => now(),
                                        ]);
                                        $bName = $bulanNames[$pm->bulan] ?? $pm->bulan;
                                        $pemutihanItems[] = [
                                            'transaksi_id' => $transaksiId,
                                            'nama' => "Syahriyah {$bName} (Pemutihan)",
                                            'nominal' => $diff,
                                            'bulan' => $pm->bulan,
                                        ];
                                    }
                                    if (count($pemutihanItems) > 0) {
                                        DB::table('transaksi_items')->insert($pemutihanItems);
                                    }
                                } else {
                                    $paidSantris = DB::table('transaksi_items')
                                        ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                                        ->where('transaksi_items.nama', 'LIKE', $prefix . '%')
                                        ->when($tahunAjaranId, fn($q) => $q->where('transaksis.tahun_ajaran_id', $tahunAjaranId))
                                        ->select('transaksis.santri_id', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
                                        ->groupBy('transaksis.santri_id')
                                        ->having('total_paid', '>', 0)
                                        ->get();

                                    $pemutihanItems = [];
                                    foreach ($paidSantris as $ps) {
                                        $transaksiId = DB::table('transaksis')->insertGetId([
                                            'santri_id' => $ps->santri_id,
                                            'user_id' => auth()->id() ?? 1,
                                            'tahun_ajaran_id' => $tahunAjaranId,
                                            'tanggal' => now(),
                                            'total' => $diff,
                                            'metode' => 'Pemutihan',
                                            'created_at' => now(),
                                            'updated_at' => now(),
                                        ]);
                                        $pemutihanItems[] = [
                                            'transaksi_id' => $transaksiId,
                                            'nama' => "{$prefix} (Pemutihan)",
                                            'nominal' => $diff,
                                            'bulan' => null,
                                        ];
                                    }
                                    if (count($pemutihanItems) > 0) {
                                        DB::table('transaksi_items')->insert($pemutihanItems);
                                    }
                                }
                            }
                        }
                    }
                }

                // Update the setting record
                $updateData = [
                    'aktif' => filter_var($data['aktif'] ?? true, FILTER_VALIDATE_BOOLEAN),
                ];

                if ($settingRecord->has_custom_nominal) {
                    $updateData['nominal_wisudawan'] = isset($data['nominal_wisudawan']) ? intval($data['nominal_wisudawan']) : $settingRecord->nominal_wisudawan;
                    $updateData['nominal_non_wisudawan'] = isset($data['nominal_non_wisudawan']) ? intval($data['nominal_non_wisudawan']) : $settingRecord->nominal_non_wisudawan;
                } else {
                    $updateData['nominal'] = intval($data['nominal'] ?? $settingRecord->nominal);
                }

                $settingRecord->update($updateData);
            }
            DB::commit();
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['success' => false, 'message' => 'Gagal update: ' . $e->getMessage()], 500);
        }

        return response()->json([
            'success' => true,
            'message' => 'Pengaturan tagihan berhasil disimpan',
            'data' => TagihanSetting::getAllAsMap(),
        ]);
    }

    /**
     * Get all lembagas
     */
    public function lembagaIndex()
    {
        return response()->json([
            'success' => true,
            'data' => \App\Models\Lembaga::orderBy('nama')->get(),
        ]);
    }

    /**
     * Add new lembaga
     */
    public function lembagaStore(Request $request)
    {
        $request->validate([
            'nama' => 'required|string|max:255|unique:lembagas,nama',
        ]);

        $lembaga = \App\Models\Lembaga::create($request->all());

        return response()->json([
            'success' => true,
            'message' => 'Lembaga berhasil ditambahkan',
            'data' => $lembaga,
        ]);
    }

    /**
     * Delete lembaga
     */
    public function lembagaDestroy(\App\Models\Lembaga $lembaga)
    {
        if ($lembaga->santris()->count() > 0) {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat menghapus lembaga yang masih memiliki data santri.',
            ], 422);
        }

        $lembaga->delete();

        return response()->json([
            'success' => true,
            'message' => 'Lembaga berhasil dihapus',
        ]);
    }

    /**
     * Update lembaga
     */
    public function lembagaUpdate(Request $request, \App\Models\Lembaga $lembaga)
    {
        $request->validate([
            'nama' => 'required|string|max:255|unique:lembagas,nama,' . $lembaga->id,
        ]);

        $lembaga->update($request->all());

        return response()->json([
            'success' => true,
            'message' => 'Lembaga berhasil diperbarui',
            'data' => $lembaga,
        ]);
    }
}
