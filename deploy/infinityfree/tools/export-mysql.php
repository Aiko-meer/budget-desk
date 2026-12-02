<?php

declare(strict_types=1);

/**
 * One-off export helper for the InfinityFree deployment.
 *
 * Reads the local database credentials from the app's .env (so no credentials are
 * hard-coded here) and writes two SQL files into deploy/infinityfree/database:
 *
 *   budget_desk_full.sql      schema + every business row (accounts, paydays, expenses,
 *                             budgets, goals, bills, incomes, transfers, settings, login)
 *   budget_desk_baseline.sql  schema + login + categories + settings only (fresh start)
 *
 * Runtime tables (cache, sessions, jobs, failed_jobs, ...) are created but their rows
 * are never exported. Foreign key checks are disabled during import, so table order
 * does not matter.
 *
 * Usage: php deploy/infinityfree/tools/export-mysql.php
 */

$root = dirname(__DIR__, 3);
$outDir = dirname(__DIR__).'/database';

if (! is_dir($outDir) && ! mkdir($outDir, 0775, true) && ! is_dir($outDir)) {
    fwrite(STDERR, "Cannot create output directory: {$outDir}\n");
    exit(1);
}

function readEnvFile(string $path): array
{
    $vars = [];
    if (! is_file($path)) {
        return $vars;
    }

    foreach (preg_split("/\r?\n/", (string) file_get_contents($path)) as $line) {
        $line = trim($line);
        if ($line === '' || $line[0] === '#' || ! str_contains($line, '=')) {
            continue;
        }

        [$key, $value] = explode('=', $line, 2);
        $key = trim($key);
        $value = trim($value);

        if ($value !== '' && ($value[0] === '"' || $value[0] === "'")) {
            $value = trim($value, $value[0]);
        }

        $vars[$key] = $value;
    }

    return $vars;
}

function sqlValue(PDO $pdo, mixed $value): string
{
    if ($value === null) {
        return 'NULL';
    }

    if (is_int($value) || is_float($value)) {
        return (string) $value;
    }

    return $pdo->quote((string) $value);
}

/**
 * @param  list<string>  $tables
 * @param  list<string>  $skipData
 */
function dumpDatabase(PDO $pdo, array $tables, array $skipData, string $path, string $label): void
{
    $version = $pdo->query('SELECT VERSION()')->fetchColumn();

    $sql = "-- Budget Desk database export\n";
    $sql .= "-- Variant: {$label}\n";
    $sql .= '-- Generated: '.date('Y-m-d H:i:s')." (source MariaDB {$version})\n";
    $sql .= "-- Import via phpMyAdmin: select the database, open Import, choose this file.\n\n";
    $sql .= "SET NAMES utf8mb4;\n";
    $sql .= "SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO';\n";
    $sql .= "SET FOREIGN_KEY_CHECKS=0;\n\n";

    foreach ($tables as $table) {
        $create = $pdo->query("SHOW CREATE TABLE `{$table}`")->fetch(PDO::FETCH_ASSOC)['Create Table'];
        $sql .= "DROP TABLE IF EXISTS `{$table}`;\n";
        $sql .= $create.";\n\n";

        if (in_array($table, $skipData, true)) {
            continue;
        }

        $rows = $pdo->query("SELECT * FROM `{$table}`")->fetchAll(PDO::FETCH_ASSOC);
        if ($rows === []) {
            continue;
        }

        $columns = array_keys($rows[0]);
        $columnList = '`'.implode('`, `', $columns).'`';

        foreach (array_chunk($rows, 100) as $chunk) {
            $values = [];
            foreach ($chunk as $row) {
                $values[] = '('.implode(', ', array_map(
                    static fn (mixed $value): string => sqlValue($pdo, $value),
                    array_values($row)
                )).')';
            }

            $sql .= "INSERT INTO `{$table}` ({$columnList}) VALUES\n";
            $sql .= implode(",\n", $values).";\n";
        }

        $sql .= "\n";
    }

    $sql .= "SET FOREIGN_KEY_CHECKS=1;\n";

    file_put_contents($path, $sql);

    printf(
        "Wrote %-10s %s (%s bytes, %d tables)\n",
        $label,
        basename($path),
        number_format(strlen($sql)),
        count($tables)
    );
}

$env = readEnvFile($root.'/.env');

$dsn = sprintf(
    'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
    $env['DB_HOST'] ?? '127.0.0.1',
    $env['DB_PORT'] ?? '3306',
    $env['DB_DATABASE'] ?? 'budget_desk'
);

$pdo = new PDO($dsn, $env['DB_USERNAME'] ?? 'root', $env['DB_PASSWORD'] ?? '', [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);

$allTables = $pdo->query('SHOW TABLES')->fetchAll(PDO::FETCH_COLUMN);

// Tables the app rebuilds on its own; keep the schema, never copy the rows.
$ephemeral = ['cache', 'cache_locks', 'jobs', 'job_batches', 'failed_jobs', 'sessions', 'password_reset_tokens'];

// Baseline keeps only these rows; everything else starts empty.
$baselineKeep = ['users', 'categories', 'settings', 'migrations'];
$baselineSkipData = array_values(array_diff($allTables, $baselineKeep));

dumpDatabase($pdo, $allTables, $ephemeral, $outDir.'/budget_desk_full.sql', 'full');
dumpDatabase($pdo, $allTables, $baselineSkipData, $outDir.'/budget_desk_baseline.sql', 'baseline');

echo "Done.\n";
