<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('tagihan_settings', function (Blueprint $table) {
            $table->string('label')->nullable()->after('key');
            $table->string('icon')->nullable()->after('label');
            $table->boolean('is_custom')->default(false)->after('aktif');
            $table->boolean('has_custom_nominal')->default(false)->after('is_custom');
        });

        // Seed existing records with label and icon
        $defaults = [
            'daftar_ulang' => ['label' => 'Daftar Ulang', 'icon' => 'fas fa-file-signature'],
            'syahriyah' => ['label' => 'Syahriyah (Per Bulan)', 'icon' => 'fas fa-calendar-alt'],
            'haflah' => ['label' => 'Haflah', 'icon' => 'fas fa-star', 'has_custom_nominal' => true],
            'seragam' => ['label' => 'Seragam', 'icon' => 'fas fa-tshirt'],
            'study_tour' => ['label' => 'Study Tour', 'icon' => 'fas fa-bus'],
            'kartu_santri' => ['label' => 'Kartu Santri', 'icon' => 'fas fa-id-card'],
        ];

        foreach ($defaults as $key => $data) {
            DB::table('tagihan_settings')
                ->where('key', $key)
                ->update([
                    'label' => $data['label'],
                    'icon' => $data['icon'],
                    'is_custom' => false,
                    'has_custom_nominal' => $data['has_custom_nominal'] ?? false,
                ]);
        }
    }

    public function down(): void
    {
        Schema::table('tagihan_settings', function (Blueprint $table) {
            $table->dropColumn(['label', 'icon', 'is_custom', 'has_custom_nominal']);
        });
    }
};
