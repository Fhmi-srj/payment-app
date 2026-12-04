<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\TahunAjaran;
use Illuminate\Http\Request;

class TahunAjaranController extends Controller
{
    public function index()
    {
        $tahunAjarans = TahunAjaran::orderByDesc('is_active')->orderByDesc('nama')->get();
        return response()->json(['success' => true, 'data' => $tahunAjarans]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'nama' => 'required|string|max:20|unique:tahun_ajarans,nama',
        ]);

        $isFirst = TahunAjaran::count() === 0;
        
        // Find the currently active one BEFORE we create the new one (if any)
        $currentActive = TahunAjaran::where('is_active', true)->first();

        $tahunAjaran = TahunAjaran::create([
            'nama' => $request->nama,
            'is_active' => $isFirst, // first one is active
        ]);

        $message = 'Tahun ajaran berhasil ditambahkan';

        // Auto-migrate from the currently active one
        if (!$isFirst && $currentActive) {
            $migratedCount = $this->doMigrateSantri($currentActive->id, $tahunAjaran->id);
            $message .= ". Sebanyak $migratedCount santri berhasil disalin dan naik kelas secara otomatis dari tahun ajaran sebelumnya.";
        }

        return response()->json(['success' => true, 'message' => $message, 'data' => $tahunAjaran], 201);
    }

    public function update(Request $request, TahunAjaran $tahunAjaran)
    {
        $request->validate([
            'nama' => 'sometimes|string|max:20|unique:tahun_ajarans,nama,' . $tahunAjaran->id,
        ]);

        $tahunAjaran->update($request->only('nama'));

        return response()->json(['success' => true, 'message' => 'Tahun ajaran berhasil diupdate', 'data' => $tahunAjaran]);
    }

    public function destroy(TahunAjaran $tahunAjaran)
    {
        if ($tahunAjaran->is_active) {
            return response()->json(['success' => false, 'message' => 'Tidak dapat menghapus tahun ajaran yang sedang aktif'], 422);
        }

        $tahunAjaran->delete();
        return response()->json(['success' => true, 'message' => 'Tahun ajaran berhasil dihapus']);
    }

    public function setActive(TahunAjaran $tahunAjaran)
    {
        TahunAjaran::where('is_active', true)->update(['is_active' => false]);
        $tahunAjaran->update(['is_active' => true]);

        return response()->json(['success' => true, 'message' => "Tahun ajaran {$tahunAjaran->nama} diaktifkan", 'data' => $tahunAjaran]);
    }

    public function active()
    {
        $active = TahunAjaran::where('is_active', true)->first();
        return response()->json(['success' => true, 'data' => $active]);
    }

    public function migrateSantri(Request $request, TahunAjaran $tahunAjaran)
    {
        $request->validate([
            'from_tahun_ajaran_id' => 'required|exists:tahun_ajarans,id',
        ]);

        if ($tahunAjaran->id == $request->from_tahun_ajaran_id) {
            return response()->json(['success' => false, 'message' => 'Tahun ajaran asal dan tujuan tidak boleh sama'], 422);
        }

        $migratedCount = $this->doMigrateSantri($request->from_tahun_ajaran_id, $tahunAjaran->id);

        return response()->json([
            'success' => true, 
            'message' => "Berhasil memigrasi $migratedCount santri ke tahun ajaran {$tahunAjaran->nama}"
        ]);
    }

    private function doMigrateSantri($fromId, $toId)
    {
        $santris = \App\Models\Santri::where('tahun_ajaran_id', $fromId)
            ->where('status', 'AKTIF')
            ->get();

        $settings = \App\Models\TagihanSetting::all()->keyBy('key');

        $migratedCount = 0;

        foreach ($santris as $santri) {
            $kelasLama = trim($santri->kelas);
            $kelasBaru = $kelasLama;
            
            // Logika naik kelas
            if ($kelasLama === '1') $kelasBaru = '2';
            else if ($kelasLama === '2') $kelasBaru = '3';
            else if ($kelasLama === '3') continue; // Lulus, jangan di-copy

            // Duplicate santri
            $newSantri = $santri->replicate();
            $newSantri->tahun_ajaran_id = $toId;
            $newSantri->kelas = $kelasBaru;
            
            // Calculate new full debt (Tunggakan)
            $isSimbang = (strtolower(trim($santri->yayasan ?? '')) === 'simbangkulon');
            $isWisuda = ($kelasBaru === '3');
            
            $getNominal = function($key) use ($settings, $isSimbang, $isWisuda) {
                $setting = $settings->get($key);
                if (!$setting) return 0;
                
                if ($setting->is_split_by_yayasan) {
                    $nom = $isSimbang ? ($setting->nominal_simbang ?? 0) : ($setting->nominal_non_simbang ?? 0);
                } else if ($setting->has_custom_nominal) {
                    $nom = $isWisuda ? ($setting->nominal_wisudawan ?? 0) : ($setting->nominal_non_wisudawan ?? 0);
                } else {
                    $nom = $setting->nominal ?? 0;
                }
                
                if ($key === 'syahriyah') {
                    return $nom * 12; // 12 months for syahriyah target
                }
                
                return $nom;
            };

            // Reset tagihan menjadi TARGET PENUH sesuai pengaturan
            $newSantri->daftar_ulang = $getNominal('daftar_ulang');
            $newSantri->syahriyah = $getNominal('syahriyah');
            $newSantri->haflah = $getNominal('haflah');
            $newSantri->seragam = $getNominal('seragam');
            $newSantri->study_tour = $getNominal('study_tour');
            $newSantri->sekolah = $getNominal('sekolah');
            $newSantri->kartu_santri = $getNominal('kartu_santri');
            
            $newSantri->created_at = now();
            $newSantri->updated_at = now();
            $newSantri->save();
            
            $migratedCount++;
        }

        return $migratedCount;
    }
}
