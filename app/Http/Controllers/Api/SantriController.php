<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Santri;
use App\Models\ActivityLog;
use App\Models\TagihanSetting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use PhpOffice\PhpSpreadsheet\IOFactory;

class SantriController extends Controller
{
    public function index(Request $request)
    {
        $query = Santri::with('lembaga');

        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        if ($tahunAjaranId) {
            $query->where('tahun_ajaran_id', $tahunAjaranId);
        }

        if ($request->filled('search')) {
            $query->where('nama', 'like', '%' . $request->search . '%');
        }

        if ($request->filled('lembaga')) {
            $query->where('lembaga_id', $request->lembaga);
        }

        if ($request->filled('yayasan')) {
            $query->where('yayasan', $request->yayasan);
        }

        if ($request->filled('kelas')) {
            $query->where('kelas', $request->kelas);
        }

        if ($request->filled('jenis_kelamin')) {
            $query->whereRaw('LOWER(jenis_kelamin) = ?', [strtolower($request->jenis_kelamin)]);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('sort_by')) {
            $direction = $request->get('sort_dir', 'asc');
            $query->orderBy($request->sort_by, $direction);
        } else {
            $query->orderBy('nama', 'asc');
        }

        $santris = $query->get();
        $santriIds = $santris->pluck('id');
        
        $settings = TagihanSetting::where('aktif', true)->get();
        $customSettings = $settings->where('is_custom', true);
        
        // Include syahriyah monthly detail if requested
        $paidMap = [];
        $syahriyahSetting = null;
        $defaultNominalPerBulan = 200000;
        
        if ($request->filled('include_syahriyah_detail')) {
            $syahriyahSetting = $settings->firstWhere('key', 'syahriyah');
            $defaultNominalPerBulan = $syahriyahSetting ? $syahriyahSetting->nominal : 400000;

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
        }
        
        // Include custom tags
        $customPaidMap = [];
        if ($customSettings->isNotEmpty() && $santriIds->isNotEmpty()) {
            foreach ($customSettings as $cs) {
                $label = $cs->label ?? $cs->key;
                
                $paidCustom = DB::table('transaksi_items')
                    ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                    ->whereIn('transaksis.santri_id', $santriIds)
                    ->where('transaksi_items.nama', 'like', $label . '%')
                    ->select('transaksis.santri_id', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
                    ->groupBy('transaksis.santri_id')
                    ->get();
                    
                foreach ($paidCustom as $pc) {
                    $customPaidMap[$cs->key][$pc->santri_id] = (int) $pc->total_paid;
                }
            }
        }

        $santris = $santris->map(function ($s) use ($paidMap, $syahriyahSetting, $defaultNominalPerBulan, $request, $customSettings, $customPaidMap) {
            $arr = $s->toArray();
            
            if ($request->filled('include_syahriyah_detail')) {
                // Determine nominal per bulan based on yayasan and tahun_ajaran_id
                if ($syahriyahSetting && $syahriyahSetting->is_split_by_yayasan) {
                    $isSimbang = (strtolower(trim($s->yayasan ?? '')) === 'simbangkulon');
                    if ($s->tahun_ajaran_id < 3) {
                        // 2025/2026 or older: always use base rate (400.000)
                        $nominalPerBulan = $syahriyahSetting->nominal_simbang ?? 400000;
                    } else {
                        // 2026/2027 or newer: apply split rate
                        $nominalPerBulan = $isSimbang
                            ? ($syahriyahSetting->nominal_simbang ?? 400000)
                            : ($syahriyahSetting->nominal_non_simbang ?? 460000);
                    }
                } else {
                    $nominalPerBulan = $defaultNominalPerBulan;
                }

                $paid = $paidMap[$s->id] ?? [];
                $bulanDetail = [];
                for ($m = 0; $m < 12; $m++) {
                    $paidAmount = $paid[$m] ?? 0;
                    $sisa = max(0, $nominalPerBulan - $paidAmount);
                    $bulanDetail[$m] = [
                        'paid' => $paidAmount,
                        'sisa' => $sisa,
                        'lunas' => $sisa <= 0,
                    ];
                }
                $arr['syahriyah_bulan'] = $bulanDetail;
                $arr['syahriyah_nominal_per_bulan'] = $nominalPerBulan;
            }
            
            if ($customSettings->isNotEmpty()) {
                foreach ($customSettings as $cs) {
                    $paid = $customPaidMap[$cs->key][$s->id] ?? 0;
                    if ($cs->has_custom_nominal) {
                        $target = ($s->kelas == '3') ? ($cs->nominal_wisudawan ?? 0) : ($cs->nominal_non_wisudawan ?? 0);
                    } else {
                        $target = $cs->nominal ?? 0;
                    }
                    $arr[$cs->key] = max(0, $target - $paid);
                }
            }
            
            return $arr;
        });

        return response()->json([
            'success' => true,
            'data' => $santris,
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'lembaga_id' => 'required|exists:lembagas,id',
            'nama' => 'required|string|max:255',
            'kelas' => 'nullable|string|max:50',
            'alamat' => 'nullable|string|max:255',
            'daftar_ulang' => 'nullable|integer|min:0',
            'syahriyah' => 'nullable|integer|min:0',
            'haflah' => 'nullable|integer|min:0',
            'seragam' => 'nullable|integer|min:0',
            'study_tour' => 'nullable|integer|min:0',
            'sekolah' => 'nullable|integer|min:0',
            'kartu_santri' => 'nullable|integer|min:0',
            'nis' => 'nullable|string|max:50',
            'ttl' => 'nullable|string|max:255',
            'jenis_kelamin' => 'nullable|string|max:20',
            'agama' => 'nullable|string|max:50',
            'no_hp' => 'nullable|string|max:30',
            'tahun_masuk' => 'nullable|string|max:20',
            'ayah' => 'nullable|string|max:255',
            'ibu' => 'nullable|string|max:255',
            'kerja_ayah' => 'nullable|string|max:255',
            'kerja_ibu' => 'nullable|string|max:255',
            'yayasan' => 'nullable|in:Simbangkulon,Non Simbangkulon',
            'status' => 'nullable|in:AKTIF,TIDAK AKTIF',
        ]);

        $data = $request->all();
        $data['tahun_ajaran_id'] = $this->resolveTahunAjaranId($request);

        $customKeys = TagihanSetting::where('is_custom', true)->pluck('key')->toArray();
        $custom_tagihans = [];
        foreach($customKeys as $ck) {
            if ($request->has($ck)) {
                $custom_tagihans[$ck] = intval($request->input($ck));
            }
        }
        if (!empty($custom_tagihans)) {
            $data['custom_tagihans'] = $custom_tagihans;
        }

        $santri = Santri::create($data);

        ActivityLog::log('created', "Menambahkan santri: {$santri->nama}", $santri, null, $santri->toArray());

        return response()->json([
            'success' => true,
            'message' => 'Santri berhasil ditambahkan',
            'data' => $santri,
        ], 201);
    }

    public function show(Santri $santri)
    {
        return response()->json([
            'success' => true,
            'data' => $santri,
        ]);
    }

    public function update(Request $request, Santri $santri)
    {
        $request->validate([
            'lembaga_id' => 'sometimes|exists:lembagas,id',
            'nama' => 'sometimes|string|max:255',
            'kelas' => 'nullable|string|max:50',
            'alamat' => 'nullable|string|max:255',
            'daftar_ulang' => 'nullable|integer|min:0',
            'syahriyah' => 'nullable|integer|min:0',
            'haflah' => 'nullable|integer|min:0',
            'seragam' => 'nullable|integer|min:0',
            'study_tour' => 'nullable|integer|min:0',
            'sekolah' => 'nullable|integer|min:0',
            'kartu_santri' => 'nullable|integer|min:0',
            'nis' => 'nullable|string|max:50',
            'ttl' => 'nullable|string|max:255',
            'jenis_kelamin' => 'nullable|string|max:20',
            'agama' => 'nullable|string|max:50',
            'no_hp' => 'nullable|string|max:30',
            'tahun_masuk' => 'nullable|string|max:20',
            'ayah' => 'nullable|string|max:255',
            'ibu' => 'nullable|string|max:255',
            'kerja_ayah' => 'nullable|string|max:255',
            'kerja_ibu' => 'nullable|string|max:255',
            'yayasan' => 'nullable|in:Simbangkulon,Non Simbangkulon',
            'status' => 'nullable|in:AKTIF,TIDAK AKTIF',
        ]);

        $data = $request->all();
        $customKeys = TagihanSetting::where('is_custom', true)->pluck('key')->toArray();
        $custom_tagihans = is_array($santri->custom_tagihans) ? $santri->custom_tagihans : [];
        $hasCustomUpdate = false;
        
        foreach($customKeys as $ck) {
            if ($request->has($ck)) {
                $custom_tagihans[$ck] = intval($request->input($ck));
                $hasCustomUpdate = true;
            }
        }
        if ($hasCustomUpdate) {
            $data['custom_tagihans'] = $custom_tagihans;
        }

        $oldValues = $santri->toArray();
        $santri->update($data);

        ActivityLog::log('updated', "Mengupdate santri: {$santri->nama}", $santri, $oldValues, $santri->fresh()->toArray());

        return response()->json([
            'success' => true,
            'message' => 'Santri berhasil diupdate',
            'data' => $santri,
        ]);
    }

    public function destroy(Santri $santri)
    {
        ActivityLog::log('deleted', "Menghapus santri: {$santri->nama}", $santri, $santri->toArray());
        $santri->delete();

        return response()->json([
            'success' => true,
            'message' => 'Santri berhasil dihapus',
        ]);
    }

    public function bulkDelete(Request $request)
    {
        $request->validate(['ids' => 'required|array', 'ids.*' => 'integer|exists:santris,id']);
        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $query = Santri::whereIn('id', $request->ids)->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId));
        $count = (clone $query)->count();
        $query->delete();

        ActivityLog::log('deleted', "Menghapus {$count} santri secara bulk");

        return response()->json([
            'success' => true,
            'message' => "{$count} santri berhasil dihapus",
        ]);
    }

    public function bulkUpdateStatus(Request $request)
    {
        $request->validate([
            'ids' => 'required|array',
            'ids.*' => 'integer|exists:santris,id',
            'status' => 'required|in:AKTIF,TIDAK AKTIF',
        ]);

        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $count = Santri::whereIn('id', $request->ids)
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
            ->update(['status' => $request->status]);

        ActivityLog::log('updated', "Mengubah status {$count} santri menjadi {$request->status} secara bulk");

        return response()->json([
            'success' => true,
            'message' => "{$count} santri berhasil diupdate",
        ]);
    }

    public function bulkUpdateTagihan(Request $request)
    {
        $request->validate([
            'settings' => 'required|array'
        ]);

        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $updatedCount = 0;
        $legacyKeys = TagihanSetting::getLegacyKeys();
        
        foreach ($request->settings as $key => $data) {
            // Only update legacy tagihans on santris table
            if (in_array($key, $legacyKeys)) {
                $nominal = intval($data['nominal'] ?? 0);
                $aktif = filter_var($data['aktif'] ?? true, FILTER_VALIDATE_BOOLEAN);

                $prefix = ucwords(str_replace('_', ' ', $key));
                $subquery = "(SELECT COALESCE(SUM(ti.nominal), 0) FROM transaksi_items ti INNER JOIN transaksis t ON t.id = ti.transaksi_id WHERE t.santri_id = santris.id AND ti.nama LIKE '{$prefix}%')";

                if ($key === 'haflah' && $aktif) {
                    $nominalWisudawan = intval($data['nominal_wisudawan'] ?? 0);
                    $nominalNonWisudawan = intval($data['nominal_non_wisudawan'] ?? 0);
                    
                    if ($nominalWisudawan >= 0) {
                        $count = Santri::where('status', 'AKTIF')
                            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
                            ->where('kelas', '3')
                            ->update(['haflah' => DB::raw("GREATEST(0, $nominalWisudawan - $subquery)")]);
                        $updatedCount += $count;
                    }
                    if ($nominalNonWisudawan >= 0) {
                        $count = Santri::where('status', 'AKTIF')
                            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
                            ->whereIn('kelas', ['1', '2'])
                            ->update(['haflah' => DB::raw("GREATEST(0, $nominalNonWisudawan - $subquery)")]);
                        $updatedCount += $count;
                    }
                } else if ($aktif && ($data['is_split_by_yayasan'] ?? false)) {
                    $nomSimbang = intval($data['nominal_simbang'] ?? 0);
                    $nomNonSimbang = intval($data['nominal_non_simbang'] ?? 0);
                    
                    if ($key === 'syahriyah') {
                        $nomSimbang *= 12;
                        $nomNonSimbang *= 12;
                    }
                    
                    if ($nomSimbang >= 0) {
                        $count = Santri::where('status', 'AKTIF')
                            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
                            ->where('yayasan', 'Simbangkulon')
                            ->update([$key => DB::raw("GREATEST(0, $nomSimbang - $subquery)")]);
                        $updatedCount += $count;
                    }
                    if ($nomNonSimbang >= 0) {
                        $count = Santri::where('status', 'AKTIF')
                            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
                            ->where(function($q) {
                                $q->whereNull('yayasan')->orWhere('yayasan', '!=', 'Simbangkulon');
                            })->update([$key => DB::raw("GREATEST(0, $nomNonSimbang - $subquery)")]);
                        $updatedCount += $count;
                    }
                } else if ($aktif && $nominal >= 0) {
                    $nominalToSet = ($key === 'syahriyah') ? $nominal * 12 : $nominal;
                    $count = Santri::where('status', 'AKTIF')
                        ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId))
                        ->update([$key => DB::raw("GREATEST(0, $nominalToSet - $subquery)")]);
                    $updatedCount += $count;
                }
            }
        }

        ActivityLog::log('updated', "Melakukan update massal penyesuaian nominal tagihan default");

        return response()->json([
            'success' => true,
            'message' => "Update massal berhasil disinkronisasi ke data santri",
        ]);
    }

    public function import(Request $request)
    {
        $request->validate([
            'file' => 'required|file|mimes:xlsx,xls',
        ]);

        $file = $request->file('file');
        $spreadsheet = IOFactory::load($file->getPathname());
        $settings = \App\Models\TagihanSetting::where('aktif', true)->get()->keyBy('key');

        $imported = 0;

        foreach ($spreadsheet->getAllSheets() as $sheet) {
            $rows = $sheet->toArray();

            // Cari baris header (yang mengandung kolom 'Nama')
            $headerRow = null;
            $headerIndex = -1;
            foreach ($rows as $index => $row) {
                foreach ($row as $cell) {
                    if (is_string($cell) && strtolower(trim($cell)) === 'nama') {
                        $headerRow = $row;
                        $headerIndex = $index;
                        break 2;
                    }
                }
            }

            if (!$headerRow) continue; // Lanjut ke sheet berikutnya jika tidak ada kolom header

            $colMap = [];
            foreach ($headerRow as $idx => $colName) {
                if (is_string($colName) && trim($colName) !== '') {
                    $colMap[strtolower(trim($colName))] = $idx;
                }
            }

            $getValue = function($row, array $possibleHeaders) use ($colMap) {
                foreach ($possibleHeaders as $header) {
                    if (isset($colMap[$header]) && isset($row[$colMap[$header]])) {
                        return $row[$colMap[$header]];
                    }
                }
                return null;
            };

            for ($i = $headerIndex + 1; $i < count($rows); $i++) {
                $row = $rows[$i];
                
                $nama = $getValue($row, ['nama']);
                if (empty(trim($nama))) continue;
                
                $lembagaName = $getValue($row, ['lembaga']) ?: 'MTS';
                $lembaga = \App\Models\Lembaga::where('nama', $lembagaName)->first();
                
                $alamat = $getValue($row, ['alamat']);
                if (!$alamat) {
                    $parts = [];
                    if ($kel = $getValue($row, ['kelurahan'])) $parts[] = $kel;
                    if ($kec = $getValue($row, ['kecamatan'])) $parts[] = $kec;
                    if ($kota = $getValue($row, ['kota/kab', 'kota', 'kabupaten'])) $parts[] = $kota;
                    if ($prov = $getValue($row, ['provinsi'])) $parts[] = $prov;
                    $alamat = implode(', ', $parts);
                }

                $statusRaw = (string)$getValue($row, ['status']);
                $status = trim(strtoupper($statusRaw)) === 'TIDAK AKTIF' ? 'TIDAK AKTIF' : 'AKTIF';
                $kelas = (string)$getValue($row, ['kelas']);

                $yayasan = $getValue($row, ['yayasan', 'status mukim']) ?: 'Simbangkulon';
                
                $tagihanDefaults = [];
                $legacyKeys = ['daftar_ulang', 'syahriyah', 'haflah', 'seragam', 'study_tour', 'sekolah', 'kartu_santri'];
                foreach ($legacyKeys as $k) {
                    $valFromExcel = $getValue($row, [str_replace('_', ' ', $k)]);
                    // Jika ada nilai dari file Excel, pakai nilai tersebut (asalkan dia > 0). Jika kosong, ambil dari setting full.
                    if ($valFromExcel !== null && $valFromExcel !== '' && is_numeric($valFromExcel) && $valFromExcel > 0) {
                        $tagihanDefaults[$k] = intval($valFromExcel);
                    } else {
                        $s = $settings->get($k);
                        if ($s) {
                            $baseNominal = 0;
                            if ($s->is_split_by_yayasan) {
                                $baseNominal = (strtolower(trim($yayasan)) === 'simbangkulon') ? ($s->nominal_simbang ?? 0) : ($s->nominal_non_simbang ?? 0);
                            } else if ($s->has_custom_nominal) {
                                $baseNominal = ($kelas == '3') ? ($s->nominal_wisudawan ?? 0) : ($s->nominal_non_wisudawan ?? 0);
                            } else {
                                $baseNominal = $s->nominal ?? 0;
                            }
                            
                            if ($k === 'syahriyah') {
                                $tagihanDefaults[$k] = $baseNominal * 12;
                            } else {
                                $tagihanDefaults[$k] = $baseNominal;
                            }
                        } else {
                            $tagihanDefaults[$k] = 0;
                        }
                    }
                }

                $tahunAjaranId = $this->resolveTahunAjaranId($request);

                Santri::create([
                    'tahun_ajaran_id'=> $tahunAjaranId,
                    'lembaga_id'   => $lembaga ? $lembaga->id : null,
                    'nama'         => $nama,
                    'kelas'        => $kelas ?: null,
                    'alamat'       => $alamat ?: null,
                    'yayasan'      => in_array(strtolower(trim($yayasan)), ['non-simbangkulon', 'non simbangkulon']) ? 'Non Simbangkulon' : 'Simbangkulon',
                    'daftar_ulang' => $tagihanDefaults['daftar_ulang'],
                    'syahriyah'    => $tagihanDefaults['syahriyah'],
                    'haflah'       => $tagihanDefaults['haflah'],
                    'seragam'      => $tagihanDefaults['seragam'],
                    'study_tour'   => $tagihanDefaults['study_tour'],
                    'sekolah'      => $tagihanDefaults['sekolah'],
                    'kartu_santri' => $tagihanDefaults['kartu_santri'],
                    'nis'          => $getValue($row, ['nis', 'nisn']),
                    'ttl'          => $getValue($row, ['ttl', 'tempat tanggal lahir']),
                    'jenis_kelamin'=> $getValue($row, ['jenis kelamin', 'jk']),
                    'agama'        => $getValue($row, ['agama']),
                    'no_hp'        => $getValue($row, ['no hp', 'no hp wali']),
                    'tahun_masuk'  => $getValue($row, ['tahun masuk']),
                    'ayah'         => $getValue($row, ['ayah', 'nama ayah']),
                    'ibu'          => $getValue($row, ['ibu', 'nama ibu']),
                    'kerja_ayah'   => $getValue($row, ['kerja ayah', 'pekerjaan ayah']),
                    'kerja_ibu'    => $getValue($row, ['kerja ibu', 'pekerjaan ibu']),
                    'status'       => $status,
                ]);
                $imported++;
            }
        }

        ActivityLog::log('imported', "Mengimport {$imported} data santri dari Excel");

        return response()->json([
            'success' => true,
            'message' => "$imported data santri berhasil diimport",
            'count'   => $imported,
        ]);
    }

    public function export(Request $request)
    {
        $tahunAjaranId = $this->resolveTahunAjaranId($request);
        $query = Santri::query()
            ->when($tahunAjaranId, fn($q) => $q->where('tahun_ajaran_id', $tahunAjaranId));

        if ($request->filled('search')) {
            $query->where('nama', 'like', '%' . $request->search . '%');
        }
        if ($request->filled('lembaga')) {
            $query->where('lembaga_id', $request->lembaga);
        }
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }
        if ($request->filled('kelas')) {
            $query->where('kelas', $request->kelas);
        }
        if ($request->filled('yayasan')) {
            $query->where('yayasan', $request->yayasan);
        }
        if ($request->filled('jenis_kelamin')) {
            $query->where('jenis_kelamin', $request->jenis_kelamin);
        }

        if ($request->filled('sort_by')) {
            $direction = $request->get('sort_dir', 'asc');
            $query->orderBy($request->sort_by, $direction);
        } else {
            $query->orderBy('nama', 'asc');
        }

        $santris = $query->with('lembaga')->get();
        $santriIds = $santris->pluck('id');

        $settings = TagihanSetting::where('aktif', true)->get();
        
        $customSettings = $settings->where('is_custom', true);
        $legacyKeys = TagihanSetting::getLegacyKeys();
        
        $customPaidMap = [];
        if ($customSettings->isNotEmpty() && $santriIds->isNotEmpty()) {
            foreach ($customSettings as $cs) {
                $label = $cs->label ?? $cs->key;
                $paidCustom = DB::table('transaksi_items')
                    ->join('transaksis', 'transaksis.id', '=', 'transaksi_items.transaksi_id')
                    ->whereIn('transaksis.santri_id', $santriIds)
                    ->where('transaksi_items.nama', 'like', $label . '%')
                    ->select('transaksis.santri_id', DB::raw('SUM(transaksi_items.nominal) as total_paid'))
                    ->groupBy('transaksis.santri_id')
                    ->get();
                    
                foreach ($paidCustom as $pc) {
                    $customPaidMap[$cs->key][$pc->santri_id] = (int) $pc->total_paid;
                }
            }
        }

        $spreadsheet = new Spreadsheet();
        $sheet = $spreadsheet->getActiveSheet();

        // Header
        $headers = ['Lembaga', 'Nama', 'Kelas', 'Alamat'];
        foreach ($settings as $s) {
            $headers[] = $s->label ?? ucwords(str_replace('_', ' ', $s->key));
        }
        $headers = array_merge($headers, ['NIS', 'TTL', 'Jenis Kelamin', 'Agama', 'No HP', 'Tahun Masuk', 'Ayah', 'Ibu', 'Kerja Ayah', 'Kerja Ibu', 'Status']);
        
        foreach ($headers as $col => $header) {
            $sheet->setCellValue([$col + 1, 1], $header);
        }

        // Data
        foreach ($santris as $idx => $santri) {
            $row = $idx + 2;
            $col = 1;
            
            $sheet->setCellValue([$col++, $row], $santri->lembaga ? $santri->lembaga->nama : '-');
            $sheet->setCellValue([$col++, $row], $santri->nama);
            $sheet->setCellValue([$col++, $row], $santri->kelas);
            $sheet->setCellValue([$col++, $row], $santri->alamat);
            
            foreach ($settings as $s) {
                if ($s->is_custom) {
                    $paid = $customPaidMap[$s->key][$santri->id] ?? 0;
                    if ($s->has_custom_nominal) {
                        $target = ($santri->kelas == '3') ? ($s->nominal_wisudawan ?? 0) : ($s->nominal_non_wisudawan ?? 0);
                    } else {
                        $target = $s->nominal ?? 0;
                    }
                    $sisa = max(0, $target - $paid);
                    $sheet->setCellValue([$col++, $row], $sisa);
                } else {
                    $sheet->setCellValue([$col++, $row], $santri->{$s->key} ?? 0);
                }
            }
            
            $sheet->setCellValue([$col++, $row], $santri->nis);
            $sheet->setCellValue([$col++, $row], $santri->ttl);
            $sheet->setCellValue([$col++, $row], $santri->jenis_kelamin);
            $sheet->setCellValue([$col++, $row], $santri->agama);
            $sheet->setCellValue([$col++, $row], $santri->no_hp);
            $sheet->setCellValue([$col++, $row], $santri->tahun_masuk);
            $sheet->setCellValue([$col++, $row], $santri->ayah);
            $sheet->setCellValue([$col++, $row], $santri->ibu);
            $sheet->setCellValue([$col++, $row], $santri->kerja_ayah);
            $sheet->setCellValue([$col++, $row], $santri->kerja_ibu);
            $sheet->setCellValue([$col++, $row], $santri->status);
        }

        ActivityLog::log('exported', "Mengexport {$santris->count()} data santri ke Excel");

        $filename = 'data_santri_' . date('Y-m-d') . '.xlsx';
        $writer = new Xlsx($spreadsheet);

        return response()->streamDownload(function () use ($writer) {
            $writer->save('php://output');
        }, $filename, [
            'Content-Type' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ]);
    }
}
