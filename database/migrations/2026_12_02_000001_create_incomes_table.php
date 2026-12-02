<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('incomes', function (Blueprint $table) {
            $table->id();
            $table->date('received_on');
            $table->string('source', 60);
            $table->decimal('amount', 12, 2);
            $table->foreignId('account_id')->constrained()->restrictOnDelete();
            $table->string('note', 255)->nullable();
            $table->timestamps();
            $table->index('received_on');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('incomes');
    }
};
