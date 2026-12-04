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
        Schema::table('tagihan_settings', function (Blueprint $table) {
            $table->boolean('is_split_by_yayasan')->default(false)->after('has_custom_nominal');
            $table->integer('nominal_simbang')->default(0)->after('is_split_by_yayasan');
            $table->integer('nominal_non_simbang')->default(0)->after('nominal_simbang');
        });

        DB::table('tagihan_settings')
            ->where('key', 'syahriyah')
            ->update([
                'is_split_by_yayasan' => true,
                'nominal_simbang' => 400000,
                'nominal_non_simbang' => 460000
            ]);
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('tagihan_settings', function (Blueprint $table) {
            $table->dropColumn(['is_split_by_yayasan', 'nominal_simbang', 'nominal_non_simbang']);
        });
    }
};
