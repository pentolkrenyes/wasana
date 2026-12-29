<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('bookings', function (Blueprint $table) {
            $table->string('idempotency_hash', 64)->nullable()->after('idempotency_key');
            $table->date('confirmed_event_date')->nullable()->unique()->after('status');
        });
    }

    public function down(): void
    {
        Schema::table('bookings', function (Blueprint $table) {
            $table->dropUnique(['confirmed_event_date']);
            $table->dropColumn(['idempotency_hash', 'confirmed_event_date']);
        });
    }
};
