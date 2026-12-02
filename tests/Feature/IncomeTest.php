<?php

namespace Tests\Feature;

use App\Livewire\Income\Index;
use App\Models\Account;
use App\Models\Income;
use App\Models\Payday;
use App\Models\User;
use App\Services\BalanceService;
use App\Services\ReportService;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class IncomeTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->withoutVite();
        $this->seed(DatabaseSeeder::class);
    }

    private function user(): User
    {
        return User::where('email', env('SEED_EMAIL', 'me@budgetdesk.local'))->firstOrFail();
    }

    private function account(): Account
    {
        return Account::where('name', 'GCash')->firstOrFail();
    }

    public function test_income_page_renders_with_seeded_entries(): void
    {
        $this->actingAs($this->user());

        $this->get('/income')
            ->assertOk()
            ->assertSee('Other income')
            ->assertSee('Freelance');
    }

    public function test_user_can_log_other_income_and_the_account_balance_updates(): void
    {
        $account = $this->account();
        $balances = app(BalanceService::class);
        $before = $balances->balance($account);

        Livewire::test(Index::class)
            ->set('received_on', now()->toDateString())
            ->set('source', 'Freelance')
            ->set('amount', 1250.75)
            ->set('account_id', $account->id)
            ->set('note', 'Landing page project')
            ->call('save')
            ->assertHasNoErrors();

        $this->assertDatabaseHas('incomes', [
            'source' => 'Freelance',
            'amount' => 1250.75,
            'account_id' => $account->id,
            'note' => 'Landing page project',
        ]);

        $this->assertSame(round($before + 1250.75, 2), $balances->balance($account));
    }

    public function test_income_requires_a_source_and_a_positive_amount(): void
    {
        Livewire::test(Index::class)
            ->set('source', '')
            ->set('amount', 0)
            ->call('save')
            ->assertHasErrors(['source', 'amount']);
    }

    public function test_income_can_be_edited_and_deleted(): void
    {
        $income = Income::create([
            'received_on' => now()->subDay()->toDateString(),
            'source' => 'From parents',
            'amount' => 1500,
            'account_id' => $this->account()->id,
            'note' => null,
        ]);

        Livewire::test(Index::class)
            ->call('openEdit', $income->id)
            ->set('amount', 1800)
            ->call('save')
            ->assertHasNoErrors();

        $this->assertSame(1800.0, (float) $income->fresh()->amount);

        Livewire::test(Index::class)
            ->call('delete', $income->id);

        $this->assertDatabaseMissing('incomes', ['id' => $income->id]);
    }

    public function test_month_summary_combines_salary_and_other_income(): void
    {
        Income::create([
            'received_on' => now()->toDateString(),
            'source' => 'Commission',
            'amount' => 900,
            'account_id' => $this->account()->id,
            'note' => 'Test commission',
        ]);

        $month = now()->format('Y-m');
        $summary = app(ReportService::class)->monthSummary($month);

        $salary = (float) Payday::whereYear('pay_date', now()->year)->whereMonth('pay_date', now()->month)->sum('net_amount');
        $other = (float) Income::forMonth($month)->sum('amount');

        $this->assertSame(round($salary, 2), $summary['salary']);
        $this->assertSame(round($other, 2), $summary['other_income']);
        $this->assertSame(round($salary + $other, 2), $summary['income']);
    }

    public function test_other_income_appears_in_recent_activity_and_account_ledger(): void
    {
        $account = $this->account();
        $income = Income::create([
            'received_on' => now()->toDateString(),
            'source' => 'Freelance',
            'amount' => 900,
            'account_id' => $account->id,
            'note' => 'Recent freelance job',
        ]);

        $recent = collect(app(ReportService::class)->recentTransactions(25));

        $this->assertTrue($recent->contains(
            fn (array $row) => $row['kind'] === 'income' && $row['label'] === 'Recent freelance job'
        ));

        $ledger = app(BalanceService::class)->ledger($account);

        $this->assertTrue($ledger->contains(
            fn (array $row) => $row['type'] === 'income' && $row['label'] === 'Other income · '.$income->source
        ));
    }
}
