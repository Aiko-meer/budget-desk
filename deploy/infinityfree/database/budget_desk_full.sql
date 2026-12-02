-- Budget Desk database export
-- Variant: full
-- Generated: 2026-12-02 08:03:43 (source MariaDB 10.4.32-MariaDB)
-- Import via phpMyAdmin: select the database, open Import, choose this file.

SET NAMES utf8mb4;
SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO';
SET FOREIGN_KEY_CHECKS=0;

DROP TABLE IF EXISTS `accounts`;
CREATE TABLE `accounts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  `institution` varchar(80) DEFAULT NULL,
  `type` enum('cash','checking','savings','e_wallet','investment') NOT NULL DEFAULT 'checking',
  `counts_as_savings` tinyint(1) NOT NULL DEFAULT 0,
  `opening_balance` decimal(12,2) NOT NULL DEFAULT 0.00,
  `color` varchar(20) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(10) unsigned NOT NULL DEFAULT 0,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `accounts` (`id`, `name`, `institution`, `type`, `counts_as_savings`, `opening_balance`, `color`, `is_active`, `sort_order`, `notes`, `created_at`, `updated_at`) VALUES
(1, 'BPI Checking', 'BPI', 'checking', 0, '0.00', '#0f172a', 1, 1, 'Salary lands here.', '2026-11-17 12:26:46', '2026-11-17 13:09:07'),
(2, ' Bank Savings', 'Metro Bank', 'savings', 1, '0.00', '#34d399', 1, 2, 'Payday savings go here.', '2026-11-17 12:26:46', '2026-11-17 13:15:23'),
(3, 'GCash', 'GCash', 'e_wallet', 0, '0.00', '#22d3ee', 1, 3, 'Everyday digital wallet.', '2026-11-17 12:26:46', '2026-11-17 12:53:36'),
(4, 'Cash Wallet', NULL, 'cash', 0, '0.00', '#fbbf24', 1, 4, 'Pocket money.', '2026-11-17 12:26:46', '2026-11-17 13:02:47'),
(5, 'Investment', 'Mari Bank', 'investment', 0, '0.00', '#e0ac3e', 1, 0, NULL, '2026-11-17 13:10:19', '2026-11-17 13:10:34'),
(6, 'Emergency Fund', 'Land Bank', 'checking', 0, '0.00', '#0f172a', 1, 0, NULL, '2026-11-17 13:11:35', '2026-11-17 13:11:35'),
(7, 'Maribank savings', 'Mari Bank ', 'e_wallet', 0, '0.00', '#290f0f', 1, 0, NULL, '2026-12-02 13:56:14', '2026-12-02 13:56:14');

DROP TABLE IF EXISTS `bills`;
CREATE TABLE `bills` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `category_id` bigint(20) unsigned NOT NULL,
  `account_id` bigint(20) unsigned DEFAULT NULL,
  `due_day` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bills_category_id_foreign` (`category_id`),
  KEY `bills_account_id_foreign` (`account_id`),
  CONSTRAINT `bills_account_id_foreign` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE SET NULL,
  CONSTRAINT `bills_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `bills` (`id`, `name`, `amount`, `category_id`, `account_id`, `due_day`, `is_active`, `notes`, `created_at`, `updated_at`) VALUES
(4, 'Loan Juan Hand ', '659.00', 8, 1, 16, 1, NULL, '2026-11-17 13:17:45', '2026-11-17 13:17:45'),
(5, 'Netflix ', '171.54', 5, 1, 31, 1, NULL, '2026-11-17 13:19:07', '2026-12-02 14:15:02'),
(6, 'Loan Juan Hand', '449.00', 8, 1, 4, 1, NULL, '2026-11-17 13:19:45', '2026-11-17 13:19:45');

DROP TABLE IF EXISTS `budgets`;
CREATE TABLE `budgets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint(20) unsigned NOT NULL,
  `month` char(7) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `budgets_category_id_month_unique` (`category_id`,`month`),
  KEY `budgets_month_index` (`month`),
  CONSTRAINT `budgets_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `budgets` (`id`, `category_id`, `month`, `amount`, `created_at`, `updated_at`) VALUES
(1, 1, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:08:34'),
(2, 2, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:08:35'),
(3, 3, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:01:05'),
(4, 4, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:01:05'),
(5, 5, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:01:05'),
(6, 6, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:01:05'),
(7, 7, '2026-11', '0.00', '2026-11-17 12:26:47', '2026-11-17 13:01:05'),
(8, 1, '2026-10', '6000.00', '2026-11-17 12:26:47', '2026-11-17 12:26:47'),
(9, 2, '2026-10', '2500.00', '2026-11-17 12:26:47', '2026-11-17 12:26:47'),
(10, 3, '2026-10', '11500.00', '2026-11-17 12:26:47', '2026-11-17 12:26:47'),
(11, 4, '2026-10', '8000.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(12, 5, '2026-10', '3000.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(13, 6, '2026-10', '2500.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(14, 7, '2026-10', '1500.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(15, 1, '2026-09', '6000.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(16, 2, '2026-09', '2500.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(17, 3, '2026-09', '11500.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(18, 4, '2026-09', '8000.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(19, 5, '2026-09', '3000.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(20, 6, '2026-09', '2500.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(21, 7, '2026-09', '1500.00', '2026-11-17 12:26:48', '2026-11-17 12:26:48'),
(22, 8, '2026-11', '0.00', '2026-11-17 13:01:05', '2026-11-17 13:01:05'),
(23, 1, '2026-12', '2000.00', '2026-12-02 13:57:21', '2026-12-02 13:57:21'),
(24, 2, '2026-12', '300.00', '2026-12-02 13:57:22', '2026-12-02 13:57:45'),
(25, 3, '2026-12', '0.00', '2026-12-02 13:57:22', '2026-12-02 13:57:45'),
(26, 4, '2026-12', '0.00', '2026-12-02 13:57:22', '2026-12-02 13:57:46'),
(27, 5, '2026-12', '150.00', '2026-12-02 13:57:22', '2026-12-02 13:57:46'),
(28, 6, '2026-12', '0.00', '2026-12-02 13:57:22', '2026-12-02 13:57:46'),
(29, 7, '2026-12', '0.00', '2026-12-02 13:57:22', '2026-12-02 13:57:46'),
(30, 8, '2026-12', '0.00', '2026-12-02 13:57:22', '2026-12-02 13:57:22');

DROP TABLE IF EXISTS `cache`;
CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `cache_locks`;
CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `group` enum('needs','wants','bills','other') NOT NULL DEFAULT 'other',
  `color` varchar(20) DEFAULT NULL,
  `default_monthly_budget` decimal(12,2) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(10) unsigned NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `categories_name_unique` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `categories` (`id`, `name`, `group`, `color`, `default_monthly_budget`, `is_active`, `sort_order`, `created_at`, `updated_at`) VALUES
(1, 'Food', 'needs', '#34d399', '6000.00', 1, 1, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(2, 'Transport', 'needs', '#22d3ee', '2500.00', 1, 2, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(3, 'Bills', 'bills', '#fbbf24', '11500.00', 1, 3, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(4, 'Rent', 'bills', '#fb7185', '8000.00', 1, 4, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(5, 'Entertainment', 'wants', '#a78bfa', '3000.00', 1, 5, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(6, 'Shopping', 'wants', '#60a5fa', '2500.00', 1, 6, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(7, 'Health', 'needs', '#f472b6', '1500.00', 1, 7, '2026-11-17 12:26:46', '2026-11-17 12:26:46'),
(8, 'Other', 'other', '#94a3b8', '0.00', 1, 8, '2026-11-17 12:26:46', '2026-11-17 12:26:46');

DROP TABLE IF EXISTS `expenses`;
CREATE TABLE `expenses` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `spent_on` date NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `category_id` bigint(20) unsigned NOT NULL,
  `account_id` bigint(20) unsigned NOT NULL,
  `bill_id` bigint(20) unsigned DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `expenses_category_id_foreign` (`category_id`),
  KEY `expenses_account_id_foreign` (`account_id`),
  KEY `expenses_bill_id_foreign` (`bill_id`),
  KEY `expenses_spent_on_index` (`spent_on`),
  CONSTRAINT `expenses_account_id_foreign` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `expenses_bill_id_foreign` FOREIGN KEY (`bill_id`) REFERENCES `bills` (`id`) ON DELETE SET NULL,
  CONSTRAINT `expenses_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=44 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `expenses` (`id`, `spent_on`, `amount`, `category_id`, `account_id`, `bill_id`, `note`, `created_at`, `updated_at`) VALUES
(32, '2026-11-29', '670.00', 8, 1, 4, 'Loan Juan Hand  payment', '2026-12-02 14:08:07', '2026-12-02 14:08:07'),
(33, '2026-11-30', '171.54', 5, 1, 5, 'Netflix  payment', '2026-12-02 14:08:48', '2026-12-02 14:35:07'),
(35, '2026-11-30', '539.00', 8, 1, NULL, 'Rice', '2026-12-02 14:15:43', '2026-12-02 14:15:43'),
(36, '2026-11-30', '700.00', 1, 1, NULL, NULL, '2026-12-02 14:19:14', '2026-12-02 14:26:34'),
(37, '2026-11-30', '1000.00', 1, 1, NULL, NULL, '2026-12-02 14:19:53', '2026-12-02 14:26:24'),
(38, '2026-11-30', '90.00', 8, 1, NULL, NULL, '2026-12-02 14:20:29', '2026-12-02 14:20:29'),
(39, '2026-11-30', '20.00', 8, 1, NULL, NULL, '2026-12-02 14:20:37', '2026-12-02 14:20:37'),
(40, '2026-11-30', '400.00', 3, 1, NULL, 'loan ', '2026-12-02 14:21:19', '2026-12-02 14:33:51'),
(41, '2026-11-28', '1020.00', 8, 1, NULL, 'fail transaction this is reported to the BPI ', '2026-12-02 14:22:08', '2026-12-02 14:36:13'),
(42, '2026-12-02', '1300.00', 3, 7, NULL, 'Christmas party and Office Blessing ', '2026-12-02 14:28:39', '2026-12-02 14:28:39'),
(43, '2026-12-02', '100.00', 8, 7, NULL, 'telegram', '2026-12-02 14:39:41', '2026-12-02 14:39:41');

DROP TABLE IF EXISTS `failed_jobs`;
CREATE TABLE `failed_jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `incomes`;
CREATE TABLE `incomes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `received_on` date NOT NULL,
  `source` varchar(60) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `account_id` bigint(20) unsigned NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `incomes_account_id_foreign` (`account_id`),
  KEY `incomes_received_on_index` (`received_on`),
  CONSTRAINT `incomes_account_id_foreign` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `incomes` (`id`, `received_on`, `source`, `amount`, `account_id`, `note`, `created_at`, `updated_at`) VALUES
(1, '2026-12-02', 'From parents', '5000.00', 7, NULL, '2026-12-02 13:55:02', '2026-12-02 13:56:36');

DROP TABLE IF EXISTS `job_batches`;
CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `jobs`;
CREATE TABLE `jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) unsigned NOT NULL,
  `reserved_at` int(10) unsigned DEFAULT NULL,
  `available_at` int(10) unsigned NOT NULL,
  `created_at` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `migrations`;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_01_01_000001_create_budget_tables', 1),
(5, '2026_12_02_000001_create_incomes_table', 2);

DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `paydays`;
CREATE TABLE `paydays` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `pay_date` date NOT NULL,
  `gross_amount` decimal(12,2) DEFAULT NULL,
  `net_amount` decimal(12,2) NOT NULL,
  `account_id` bigint(20) unsigned NOT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `paydays_pay_date_unique` (`pay_date`),
  KEY `paydays_account_id_foreign` (`account_id`),
  CONSTRAINT `paydays_account_id_foreign` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `paydays` (`id`, `pay_date`, `gross_amount`, `net_amount`, `account_id`, `notes`, `created_at`, `updated_at`) VALUES
(10, '2026-11-27', '6704.50', '5136.26', 1, NULL, '2026-12-02 14:07:11', '2026-12-02 14:07:11');

DROP TABLE IF EXISTS `savings_goals`;
CREATE TABLE `savings_goals` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  `target_amount` decimal(12,2) DEFAULT NULL,
  `target_date` date DEFAULT NULL,
  `is_emergency_fund` tinyint(1) NOT NULL DEFAULT 0,
  `color` varchar(20) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `savings_goals` (`id`, `name`, `target_amount`, `target_date`, `is_emergency_fund`, `color`, `is_active`, `notes`, `created_at`, `updated_at`) VALUES
(1, 'Emergency Fund', NULL, NULL, 1, '#fbbf24', 1, 'Three months of expenses, auto-calculated.', '2026-11-17 12:26:47', '2026-11-17 13:27:40'),
(2, 'Helmet', '6000.00', NULL, 0, '#22d3ee', 1, 'For rides and safety ', '2026-11-17 12:26:47', '2026-11-17 13:24:24'),
(3, 'PC', '45000.00', NULL, 0, '#a78bfa', 1, 'A machine that keeps up.', '2026-11-17 12:26:47', '2026-11-17 13:24:26');

DROP TABLE IF EXISTS `sessions`;
CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `settings`;
CREATE TABLE `settings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `currency_code` char(3) NOT NULL DEFAULT 'PHP',
  `currency_symbol` varchar(8) NOT NULL DEFAULT '₱',
  `savings_rate` decimal(5,2) NOT NULL DEFAULT 20.00,
  `savings_rounding` int(10) unsigned NOT NULL DEFAULT 100,
  `emergency_fund_months` tinyint(3) unsigned NOT NULL DEFAULT 3,
  `timezone` varchar(64) NOT NULL DEFAULT 'Asia/Manila',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `settings` (`id`, `currency_code`, `currency_symbol`, `savings_rate`, `savings_rounding`, `emergency_fund_months`, `timezone`, `created_at`, `updated_at`) VALUES
(1, 'PHP', '₱', '20.00', 100, 6, 'Asia/Manila', '2026-11-17 12:26:46', '2026-11-17 13:04:39');

DROP TABLE IF EXISTS `transfers`;
CREATE TABLE `transfers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `transferred_on` date NOT NULL,
  `from_account_id` bigint(20) unsigned NOT NULL,
  `to_account_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `goal_id` bigint(20) unsigned DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `transfers_from_account_id_foreign` (`from_account_id`),
  KEY `transfers_to_account_id_foreign` (`to_account_id`),
  KEY `transfers_goal_id_foreign` (`goal_id`),
  KEY `transfers_transferred_on_index` (`transferred_on`),
  CONSTRAINT `transfers_from_account_id_foreign` FOREIGN KEY (`from_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `transfers_goal_id_foreign` FOREIGN KEY (`goal_id`) REFERENCES `savings_goals` (`id`) ON DELETE SET NULL,
  CONSTRAINT `transfers_to_account_id_foreign` FOREIGN KEY (`to_account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `users` (`id`, `name`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Zed Cervantes', 'zedcervantes4@gmail.com', NULL, '$2y$12$ikB/QmOR.V0k7asC/4bsD.4mAUpNkUrfFhVzoIXHcV2Wqaj04x2ZW', NULL, '2026-11-17 12:26:45', '2026-12-02 14:36:27');

SET FOREIGN_KEY_CHECKS=1;
