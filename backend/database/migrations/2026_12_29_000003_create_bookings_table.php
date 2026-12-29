<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bookings', function (Blueprint $table) {
            $table->id();
            $table->string('booking_code', 32)->unique();
            $table->string('idempotency_key', 64)->nullable();
            $table->foreignId('user_id')
                ->constrained('users')
                ->restrictOnDelete();
            $table->foreignId('package_id')
                ->constrained('packages')
                ->restrictOnDelete();
            $table->string('bride_name');
            $table->string('groom_name');
            $table->string('phone', 20)->index();
            $table->string('event_type', 100);
            $table->date('event_date')->index();
            $table->time('event_time');
            $table->string('venue');
            $table->text('venue_address');
            $table->text('notes')->nullable();
            $table->text('internal_note')->nullable();
            $table->string('package_name_snapshot');
            $table->unsignedBigInteger('package_price_snapshot');
            $table->json('package_features_snapshot');
            $table->string('status', 32)->default('pending')->index();
            $table->timestamps();

            $table->unique(['user_id', 'idempotency_key']);
            $table->index(['event_date', 'status']);
            $table->index(['user_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bookings');
    }
};
