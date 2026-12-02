<div>    <div class="rise mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
            <p class="text-[11px] font-bold uppercase tracking-[0.18em] text-emerald-500">Extra money</p>
            <h1 class="page-title mt-1">Other income</h1>
            <p class="muted mt-1">Freelance commissions, money from parents, gifts, refunds — anything that isn't salary.</p>
        </div>
        <button type="button" wire:click="openCreate" class="btn-primary">
            <x-icon name="plus" class="h-4 w-4" /> Log income
        </button>
    </div>

    <div class="stagger mb-5 grid gap-3 sm:grid-cols-3">
        <div class="card card-hover p-4">
            <p class="text-[10px] font-bold uppercase tracking-wider text-slate-400">This month</p>
            <p class="mt-2 text-xl font-extrabold tnum text-slate-900 dark:text-white">{{ \App\Support\Money::format($thisMonth, true, 0) }}</p>
            <p class="mt-1 text-[11px] text-slate-400">{{ $monthLabel }}</p>
        </div>
        <div class="card card-hover p-4">
            <p class="text-[10px] font-bold uppercase tracking-wider text-slate-400">This year</p>
            <p class="mt-2 text-xl font-extrabold tnum text-slate-900 dark:text-white">{{ \App\Support\Money::format($thisYear, true, 0) }}</p>
            <p class="mt-1 text-[11px] text-slate-400">non-salary income in {{ now()->year }}</p>
        </div>
        <div class="card card-hover p-4">
            <p class="text-[10px] font-bold uppercase tracking-wider text-slate-400">Logged entries</p>
            <p class="mt-2 text-xl font-extrabold tnum text-slate-900 dark:text-white">{{ $entryCount }}</p>
            <p class="mt-1 text-[11px] text-slate-400">all-time extra income records</p>
        </div>
    </div>

    <div class="card rise mb-5 border-emerald-500/15 bg-emerald-500/[0.04] p-4">
        <p class="flex items-start gap-2 text-xs leading-5 text-slate-600 dark:text-slate-300">
            <x-icon name="trend-up" class="mt-0.5 h-4 w-4 shrink-0 text-emerald-500" />
            Extra income adds to the account you choose and counts in monthly cashflow. It does not reset the 15-day salary cycle or change a payday's savings target.
        </p>
    </div>

    <section class="card rise overflow-hidden">
        <div class="border-b border-slate-100 p-5 dark:border-white/[0.06]">
            <h2 class="text-base font-bold text-slate-900 dark:text-white">Income history</h2>
            <p class="text-xs text-slate-400">Latest {{ $incomes->count() }} non-salary entries</p>
        </div>

        @if ($incomes->count())
            <div class="hidden overflow-x-auto md:block">
                <table class="w-full text-sm">
                    <thead class="border-b border-slate-100 dark:border-white/[0.06]">
                        <tr>
                            <th class="table-head px-5 py-3">Date</th>
                            <th class="table-head px-5 py-3">Source</th>
                            <th class="table-head px-5 py-3">Account</th>
                            <th class="table-head px-5 py-3">Note</th>
                            <th class="table-head px-5 py-3 text-right">Amount</th>
                            <th class="table-head px-5 py-3 text-right">Actions</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100 dark:divide-white/[0.06]">
                        @foreach ($incomes as $income)
                            <tr class="group transition hover:bg-slate-50/60 dark:hover:bg-white/[0.02]">
                                <td class="whitespace-nowrap px-5 py-3.5">
                                    <p class="font-semibold text-slate-800 dark:text-slate-100">{{ $income->received_on->format('M j, Y') }}</p>
                                </td>
                                <td class="px-5 py-3.5">
                                    <span class="chip bg-emerald-400/10 text-emerald-600 dark:text-emerald-300">{{ $income->source }}</span>
                                </td>
                                <td class="px-5 py-3.5 text-xs text-slate-500 dark:text-slate-400">{{ $income->account?->name }}</td>
                                <td class="max-w-[16rem] truncate px-5 py-3.5 text-xs text-slate-500 dark:text-slate-400">{{ $income->note ?: '—' }}</td>
                                <td class="px-5 py-3.5 text-right font-semibold tnum text-emerald-600 dark:text-emerald-400">{{ \App\Support\Money::format($income->amount) }}</td>
                                <td class="px-5 py-3.5">
                                    <div class="flex justify-end gap-1 opacity-100 transition md:opacity-0 md:group-hover:opacity-100">
                                        <button class="btn-icon h-8 w-8" wire:click="openEdit({{ $income->id }})" aria-label="Edit">
                                            <x-icon name="pencil" class="h-3.5 w-3.5" />
                                        </button>
                                        <button class="btn-icon h-8 w-8 text-rose-500" wire:click="delete({{ $income->id }})" wire:confirm="Delete this income entry?" aria-label="Delete">
                                            <x-icon name="trash" class="h-3.5 w-3.5" />
                                        </button>
                                    </div>
                                </td>
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>

            <div class="divide-y divide-slate-100 md:hidden dark:divide-white/[0.06]">
                @foreach ($incomes as $income)
                    <div class="p-4">
                        <div class="flex items-start justify-between gap-2">
                            <div>
                                <p class="text-sm font-bold text-slate-800 dark:text-slate-100">{{ $income->source }}</p>
                                <p class="text-[11px] text-slate-400">{{ $income->received_on->format('M j, Y') }} · {{ $income->account?->name }}</p>
                            </div>
                            <p class="text-sm font-bold tnum text-emerald-500">+{{ \App\Support\Money::format($income->amount) }}</p>
                        </div>
                        @if ($income->note)
                            <p class="mt-2 text-xs text-slate-500 dark:text-slate-400">{{ $income->note }}</p>
                        @endif
                        <div class="mt-3 flex gap-1">
                            <button class="btn-ghost px-2 py-1 text-[11px]" wire:click="openEdit({{ $income->id }})">Edit</button>
                            <button class="btn-danger px-2 py-1 text-[11px]" wire:click="delete({{ $income->id }})" wire:confirm="Delete this income entry?">Delete</button>
                        </div>
                    </div>
                @endforeach
            </div>
        @else
            <div class="grid place-items-center px-6 py-16 text-center">
                <span class="grid h-14 w-14 place-items-center rounded-2xl bg-emerald-400/10 text-emerald-500">
                    <x-icon name="trend-up" class="h-7 w-7" />
                </span>
                <h3 class="mt-4 text-base font-bold text-slate-900 dark:text-white">No extra income yet</h3>
                <p class="mt-1 max-w-sm text-sm text-slate-400">Log a freelance commission, a gift, or money sent by family so it lands in the right account.</p>
                <button wire:click="openCreate" class="btn-primary mt-4"><x-icon name="plus" class="h-4 w-4" /> Log income</button>
            </div>
        @endif
    </section>

    @if ($showForm)
        <div class="fixed inset-0 z-[90] flex items-end justify-center p-3 sm:items-center sm:p-6">
            <div class="absolute inset-0 bg-slate-950/70 backdrop-blur-sm" wire:click="$set('showForm', false)"></div>
            <div class="card modal-pop relative w-full max-w-lg p-5 sm:p-6">
                <div class="mb-5 flex items-start justify-between">
                    <div>
                        <p class="text-[10px] font-bold uppercase tracking-[0.2em] text-emerald-500">{{ $editingId ? 'Edit' : 'New' }}</p>
                        <h2 class="mt-1 text-xl font-extrabold tracking-tight text-slate-900 dark:text-white">{{ $editingId ? 'Update income' : 'Log other income' }}</h2>
                    </div>
                    <button class="btn-icon h-8 w-8" wire:click="$set('showForm', false)" aria-label="Close"><x-icon name="x" class="h-4 w-4" /></button>
                </div>

                <form wire:submit="save" class="space-y-4">
                    <div class="grid gap-4 sm:grid-cols-2">
                        <div>
                            <label class="label">Date received</label>
                            <input type="date" wire:model="received_on" class="input">
                            @error('received_on') <p class="mt-1.5 text-xs text-rose-500">{{ $message }}</p> @enderror
                        </div>
                        <div>
                            <label class="label">Deposit account</label>
                            <select wire:model="account_id" class="input">
                                @foreach ($accounts as $account)
                                    <option value="{{ $account->id }}">{{ $account->name }}</option>
                                @endforeach
                            </select>
                            @error('account_id') <p class="mt-1.5 text-xs text-rose-500">{{ $message }}</p> @enderror
                        </div>
                        <div>
                            <label class="label">Source</label>
                            <input type="text" list="income-sources" wire:model="source" class="input" placeholder="Freelance, commission, parents...">
                            <datalist id="income-sources">
                                @foreach ($sources as $option)
                                    <option value="{{ $option }}"></option>
                                @endforeach
                            </datalist>
                            @error('source') <p class="mt-1.5 text-xs text-rose-500">{{ $message }}</p> @enderror
                        </div>
                        <div>
                            <label class="label">Amount received</label>
                            <input type="number" step="0.01" min="0.01" wire:model="amount" class="input tnum text-lg font-bold">
                            @error('amount') <p class="mt-1.5 text-xs text-rose-500">{{ $message }}</p> @enderror
                        </div>
                    </div>
                    <div>
                        <label class="label">Note <span class="normal-case tracking-normal text-slate-400">(optional)</span></label>
                        <input type="text" wire:model="note" class="input" placeholder="Logo project, allowance from Mom, refund...">
                        @error('note') <p class="mt-1.5 text-xs text-rose-500">{{ $message }}</p> @enderror
                    </div>
                    <div class="flex gap-2 pt-1">
                        <button type="button" wire:click="$set('showForm', false)" class="btn-ghost flex-1">Cancel</button>
                        <button type="submit" class="btn-primary flex-1" wire:loading.attr="disabled" wire:target="save">
                            <span wire:loading.remove wire:target="save">{{ $editingId ? 'Save changes' : 'Log income' }}</span>
                            <span wire:loading wire:target="save">Saving...</span>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    @endif
</div>
