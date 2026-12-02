<?php

namespace App\Livewire\Income;

use App\Models\Account;
use App\Models\Income;
use Livewire\Attributes\Title;
use Livewire\Component;

#[Title('Other income')]
class Index extends Component
{
    public bool $showForm = false;

    public ?int $editingId = null;

    public $received_on = '';

    public $source = '';

    public $amount = '';

    public $account_id = '';

    public $note = '';

    public function mount(): void
    {
        $this->received_on = now()->toDateString();
        $this->account_id = Account::query()->where('is_active', true)->orderBy('sort_order')->value('id') ?? '';
    }

    public function openCreate(): void
    {
        $this->resetValidation();
        $this->editingId = null;
        $this->received_on = now()->toDateString();
        $this->source = '';
        $this->amount = '';
        $this->note = '';
        $this->account_id = Account::query()->where('is_active', true)->orderBy('sort_order')->value('id') ?? '';
        $this->showForm = true;
    }

    public function openEdit(int $id): void
    {
        $income = Income::findOrFail($id);
        $this->resetValidation();
        $this->editingId = $income->id;
        $this->received_on = $income->received_on->toDateString();
        $this->source = $income->source;
        $this->amount = (float) $income->amount;
        $this->account_id = $income->account_id;
        $this->note = $income->note;
        $this->showForm = true;
    }

    public function save(): void
    {
        $validated = $this->validate([
            'received_on' => ['required', 'date'],
            'source' => ['required', 'string', 'max:60'],
            'amount' => ['required', 'numeric', 'min:0.01', 'max:99999999'],
            'account_id' => ['required', 'exists:accounts,id'],
            'note' => ['nullable', 'string', 'max:255'],
        ]);

        $validated['source'] = trim($validated['source']);
        $validated['note'] = $validated['note'] ?: null;

        if ($this->editingId) {
            Income::findOrFail($this->editingId)->update($validated);
            $message = 'Other income updated.';
        } else {
            Income::create($validated);
            $message = 'Other income logged.';
        }

        $this->showForm = false;
        $this->dispatch('income-saved');
        $this->dispatch('toast', message: $message);
    }

    public function delete(int $id): void
    {
        Income::findOrFail($id)->delete();
        $this->dispatch('income-saved');
        $this->dispatch('toast', message: 'Other income deleted.');
    }

    public function render()
    {
        $month = now()->format('Y-m');

        $incomes = Income::query()
            ->with('account')
            ->orderByDesc('received_on')
            ->orderByDesc('id')
            ->limit(24)
            ->get();

        $presetSources = ['Freelance', 'Commission', 'From parents', 'From family', 'Gift', 'Refund', 'Other'];
        $usedSources = Income::query()->distinct()->orderBy('source')->pluck('source')->all();

        return view('livewire.income.index', [
            'incomes' => $incomes,
            'accounts' => Account::query()->where('is_active', true)->orderBy('sort_order')->get(),
            'sources' => collect($presetSources)->merge($usedSources)->unique()->values(),
            'thisMonth' => round((float) Income::query()->forMonth($month)->sum('amount'), 2),
            'thisYear' => round((float) Income::query()->whereYear('received_on', now()->year)->sum('amount'), 2),
            'entryCount' => Income::query()->count(),
            'monthLabel' => now()->format('F Y'),
        ]);
    }
}
