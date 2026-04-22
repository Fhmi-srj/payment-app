<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // 1. Add lembaga_id column (nullable initially to avoid constraint errors during migration)
        Schema::table('santris', function (Blueprint $table) {
            $table->foreignId('lembaga_id')->nullable()->after('id')->constrained('lembagas')->onDelete('restrict');
        });

        // 2. Data Migration: Map string 'lembaga' to 'lembaga_id'
        $lembagas = \App\Models\Lembaga::all()->pluck('id', 'nama');
        foreach ($lembagas as $nama => $id) {
            \Illuminate\Support\Facades\DB::table('santris')
                ->where('lembaga', $nama)
                ->update(['lembaga_id' => $id]);
        }

        // 3. Drop old enum column
        Schema::table('santris', function (Blueprint $table) {
            $table->dropColumn('lembaga');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('santris', function (Blueprint $table) {
            $table->string('lembaga')->nullable()->after('lembaga_id');
        });

        // Re-populate old string column
        $lembagas = \App\Models\Lembaga::all()->pluck('nama', 'id');
        foreach ($lembagas as $id => $nama) {
            \Illuminate\Support\Facades\DB::table('santris')
                ->where('lembaga_id', $id)
                ->update(['lembaga' => $nama]);
        }

        Schema::table('santris', function (Blueprint $table) {
            $table->dropForeign(['lembaga_id']);
            $table->dropColumn('lembaga_id');
        });
    }
};
