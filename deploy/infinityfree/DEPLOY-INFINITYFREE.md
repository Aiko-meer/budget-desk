# Deploy Budget Desk to InfinityFree

This folder is a ready-to-upload production build of Budget Desk. Nothing here has been
uploaded yet — you do the upload with your own InfinityFree login.

| Path | What it is | Upload to server? |
|---|---|---|
| `htdocs/` | The whole Laravel app, production `vendor/`, compiled CSS/JS, production `.env` template, root `.htaccess` | **Yes** — contents go inside the remote `htdocs/` |
| `database/budget_desk_full.sql` | Schema + all your current rows (7 accounts, payday, 11 expenses, 30 budgets, 3 goals, 3 bills, other income) | Import in phpMyAdmin only |
| `database/budget_desk_baseline.sql` | Schema + login + 8 categories + settings (fresh start, no financial rows) | Import in phpMyAdmin only |
| `tools/export-mysql.php` | Regenerates both SQL files from your local database | **No** |
| `DEPLOY-INFINITYFREE.md` | This guide | **No** |

**Never upload `database/`, `tools/`, or this guide into `htdocs/`.** Only the contents of
`htdocs/` belong on the server.

---

## 0. Before you start

You need:

- An InfinityFree account with an active hosting account that has a free subdomain
  (for example `budgetdesk.infinityfreeapp.com`).
- FileZilla (or any FTP client) for the app upload.
- The app is PHP 8.2 — the same version InfinityFree free hosting runs.

The login account in both SQL files is:

```
email:    zedcervantes4@gmail.com
password: Cervantes2123
```

Change it after deployment if you plan to share the URL (see section 8).

---

## 1. Create the hosting account

1. Sign in at <https://dash.infinityfree.com> (Client Area).
2. **Create Account** → pick a free subdomain → choose "Free" plan → create.
3. Wait until the account status is **Active**, then open **Control Panel**
   (this is VistaPanel, not cPanel).

---

## 2. Create the MySQL database

1. In VistaPanel open **MySQL Databases**.
2. Database name: `budget_desk` → **Create Database**.
   InfinityFree prefixes your account ID, so the real name becomes
   `if0_XXXXXXXX_budget_desk` (8 digits).
3. Copy the four values it shows. If you closed the page, get them again from
   **Client Area → your account → MySQL Details**:

   | Setting | Looks like |
   |---|---|
   | MySQL hostname | `sqlXXX.infinityfree.com` |
   | Database name | `if0_XXXXXXXX_budget_desk` |
   | Username | `if0_XXXXXXXX` |
   | Password | your hosting account password |

The hostname only works from inside InfinityFree's network — it will not connect from
your PC. That is normal.

---

## 3. Upload the app with FTP

1. In FileZilla: **File → Site Manager → New site**
   - Host: the FTP hostname from **Client Area → your account → FTP Details**
     (usually `ftpupload.net` or `ftp.infinityfree.com`)
   - Port: `21`
   - Protocol: FTP
   - Encryption: "Use explicit FTP over TLS if available"
   - Logon type: Normal
   - User: `if0_XXXXXXXX`
   - Password: your hosting account password
2. **Turn on hidden files**: Server → **Force showing hidden files**.
   Without this, `.env` and `.htaccess` will be skipped.
3. Open the remote `htdocs/` folder (it must be `htdocs`, not `public_html`).
4. Select **everything inside** the local `htdocs/` folder and upload it into remote
   `htdocs/`. Do not create an extra nesting level — remote `htdocs/index.php`
   should not exist, but remote `htdocs/artisan`, `htdocs/app/`, `htdocs/public/`,
   `htdocs/vendor/`, `htdocs/.env`, `htdocs/.htaccess` must.

What is transferred: about 6,600 files, ~46 MB. The largest single file is 1 MB, so it is
within InfinityFree's 10 MB per-file limit. The first upload will take a while; keep
FileZilla open until the queue is empty.

Do **not** upload `database/`, `tools/`, or `DEPLOY-INFINITYFREE.md`.

> File Manager alternative: VistaPanel's online File Manager accepts files up to 10 MB,
> so all files qualify — but uploading 6,600 files one by one through the browser is not
> practical. Use FTP.

`budget-desk-htdocs.zip` in this folder is the same `htdocs` tree as a single archive
(9.44 MB, 6,626 files, no top-level folder). It is just under the 10 MB per-file limit.
If your File Manager has an **Extract** action, you can upload the zip inside `htdocs/`
and extract it there instead of using FTP — but FTP is the reliable method, and the zip
must be deleted from the server afterwards so it is not downloadable.

---

## 4. Edit `.env` on the server

In VistaPanel → **File Manager** → `htdocs` → right-click `.env` → **Edit**.

Replace only these lines (keep `APP_KEY` exactly as it is):

```dotenv
APP_URL=https://YOUR-SUBDOMAIN.infinityfreeapp.com

DB_HOST=sqlXXX.infinityfree.com
DB_DATABASE=if0_XXXXXXXX_budget_desk
DB_USERNAME=if0_XXXXXXXX
DB_PASSWORD="your hosting account password"
```

Notes:

- Keep the quotes around `DB_PASSWORD` if the password contains `#`, spaces, or `$`.
- `APP_ENV=production` and `APP_DEBUG=false` are already set. Leave them.
- `APP_KEY` is already generated. Do not change it.
- Timezone is already `Asia/Manila`; pay periods stay 15th / last day.

Save the file.

---

## 5. Import the database

1. VistaPanel → **phpMyAdmin** (opens in a new tab).
2. In the left sidebar click your database `if0_XXXXXXXX_budget_desk`.
   Import into the database itself, **not** into the server root.
3. Open the **Import** tab → **Choose File** → pick one:
   - `database/budget_desk_full.sql` — keeps your current records
   - `database/budget_desk_baseline.sql` — clean start (login + categories + settings)
4. Leave format **SQL**, character set **utf-8**, click **Go**.

You should see *"Import has been successfully finished"*. Both files were tested by
importing them into an empty MariaDB database; all 19 tables and the login row import
without errors.

Which file should you use?

- **Full** — you want the same dashboard you have locally (accounts, payday, expenses,
  budgets, savings goals, bills, other income). The data includes personal amounts; it is
  behind your login, but InfinityFree staff technically have server access.
- **Baseline** — you want a clean public deployment; sign in, add accounts, then add your
  payday and start fresh.

---

## 6. First visit

Open `https://YOUR-SUBDOMAIN.infinityfreeapp.com`.

- A new account can take a few minutes to resolve. If you see an InfinityFree parking page
  or "site not found", wait 5–10 minutes and hard-refresh (Ctrl+F5).
- `https://YOUR-SUBDOMAIN.infinityfreeapp.com/up` should return a plain 200 page. That
  proves PHP + Laravel boot correctly.
- Sign in with `zedcervantes4@gmail.com` / `Cervantes2123`.
- If you imported the full dump, the dashboard shows your accounts and recent activity.
  With the baseline dump, add an account first, then record your payday.

Free SSL: VistaPanel → **SSL Certificates** → request a free certificate for the
subdomain. `APP_URL` already uses `https://`.

---

## 7. Troubleshooting

**500 error or blank page**

1. File Manager → edit `htdocs/.env` → set `APP_DEBUG=true` → save → reload the page.
   The real error message will appear.
2. Common causes:
   - "Access denied for user" → wrong `DB_USERNAME` / `DB_PASSWORD` in `.env`
   - "Connection refused" / "getaddrinfo failed" → wrong `DB_HOST`, or you are testing
     the hostname from outside InfinityFree
   - "Unknown database" → wrong `DB_DATABASE` (it needs the `if0_XXXXXXXX_` prefix)
   - The app loads but every page is unstyled → `public/build/` did not upload
3. Set `APP_DEBUG=false` again after fixing.
4. Log file: `htdocs/storage/logs/laravel.log` (view/download via File Manager).

**The page shows PHP source code or a directory listing**

`.htaccess` did not upload (hidden file). Re-upload `htdocs/.htaccess` and
`htdocs/public/.htaccess` with hidden files enabled, then reload.

**"403 Forbidden" on every page**

The root `.htaccess` rewrite is not active. Confirm `mod_rewrite` is on (it is by
default) and that the file is named exactly `.htaccess` in `htdocs/`, not
`htaccess.txt`.

**Login redirects back to the login page**

Sessions cannot be written. Make sure `htdocs/storage/framework/sessions/` exists
(it does in this package) and that `SESSION_DRIVER=file` is still in `.env`.

**Buttons do nothing on the very first visit**

InfinityFree runs a browser security check that can swallow the first asynchronous
request. Reload the page once (the check cookie is then set) and try again. If Livewire
actions still fail, open the browser console and check for 403 responses.

---

## 8. Security and housekeeping

- The root `.htaccess` returns 404 for `/.env`, `/.git`, `/vendor`, `/app`,
  `/config`, `/database`, `/storage`, `/routes`, `/resources`, `/tests`, `composer.json`,
  `artisan`, and other source files, so secrets are not reachable over HTTP.
- InfinityFree free hosting has no SSH, Composer, or Artisan. Everything the app needs
  is already compiled and included; do not try to run `php artisan` on the server.
- To change the login password later, generate a bcrypt hash and update the `users` table
  in phpMyAdmin (or change `SEED_PASSWORD` locally, re-seed, and re-export with
  `tools/export-mysql.php`). Do not store the password in the repository.
- Free hosting limits: 10 MB per uploaded file, no cron, ~50k hits/day. Budget Desk does
  not need cron because all balances are calculated on page load.
- Future code updates: upload only the changed files (`app/`, `resources/views/`,
  `routes/`, and a rebuilt `public/build/`). Future database changes must be applied as
  SQL in phpMyAdmin because migrations cannot be run on the server.

---

## 9. What was verified locally

- Production package boots with `php artisan serve` from `deploy/infinityfree/htdocs`
  (login page returns 200, `/` redirects to `/login`).
- `budget_desk_full.sql` and `budget_desk_baseline.sql` both import into empty MariaDB
  databases with no errors; row counts match the source (full: 1 user, 7 accounts,
  1 payday, 11 expenses, 30 budgets, 3 goals, 3 bills, 1 income; baseline: login,
  8 categories, settings only).
- The login hash in both dumps validates against `Cervantes2123`.
- Largest packaged file is 1.0 MB; total ~46 MB; 6,626 files.
- `budget-desk-htdocs.zip` was extracted to a clean folder and booted there:
  `php artisan --version` reports Laravel 12.72.0 and the `/income` route resolves.
