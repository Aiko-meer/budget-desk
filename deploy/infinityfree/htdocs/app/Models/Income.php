<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Income extends Model
{
    use HasFactory;

    protected $guarded = [];

    protected $casts = [
        'received_on' => 'date',
        'amount' => 'decimal:2',
    ];

    public function account()
    {
        return $this->belongsTo(Account::class);
    }

    public function scopeForMonth($query, string $month)
    {
        [$year, $monthNumber] = array_map('intval', explode('-', $month));

        return $query->whereYear('received_on', $year)->whereMonth('received_on', $monthNumber);
    }

    public function scopeBetweenDates($query, $start, $end)
    {
        return $query->whereDate('received_on', '>=', $start)
            ->whereDate('received_on', '<=', $end);
    }
}
