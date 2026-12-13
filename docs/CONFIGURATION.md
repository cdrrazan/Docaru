# Configuration

Every environment variable the code reads, where it is read, and what happens without it. The
commented template for a self-hosted instance is [`.env.example`](../.env.example); copy it to `.env`
and generate the secrets rather than choosing them.

Development and test need **none** of these. The database defaults match a local `docaru`/`docaru`
MySQL user, and the encryption initializer uses fixed, obviously fake keys outside production.

## Application (`web/`)

### Required in production

| Variable | Read in | Purpose |
|---|---|---|
| `SECRET_KEY_BASE` | Rails | Signs sessions and cookies. Supplied from the environment because a self-hosted instance cannot decrypt the repository's credentials file. |
| `ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY` | `config/initializers/active_record_encryption.rb` | Encrypts `Document#identifier` and `#notes`. Read with `fetch`: a missing key stops boot rather than failing on the first passport number. |
| `ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY` | same | As above. |
| `ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT` | same | As above. |
| `DATABASE_PASSWORD` | `config/database.yml`, `compose.yaml` | The app user's MySQL password. Compose refuses to start without it. |
| `DATABASE_ROOT_PASSWORD` | `compose.yaml` | Root password for the bundled MySQL container. Compose only. |

Losing the three encryption keys makes every encrypted field unreadable. Back them up with the database.

### Database

| Variable | Default | Notes |
|---|---|---|
| `DATABASE_HOST` | `127.0.0.1` | Compose sets it to `db`. |
| `DATABASE_PORT` | `3306` | |
| `DATABASE_USERNAME` | `docaru` | Needs rights over four databases; see [`deploy/mysql-init.sql`](../deploy/mysql-init.sql). |
| `DATABASE_PASSWORD` | `docaru` (dev/test only) | |
| `DATABASE_NAME` | `docaru_development` / `docaru_production` | The cache, queue and cable databases take this name plus `_cache`, `_queue`, `_cable`. |

### Email — configure this first

Without SMTP no reminders are delivered, and reminders are the product.

| Variable | Default | Notes |
|---|---|---|
| `SMTP_ADDRESS` | — | SMTP is only switched on when this is set. |
| `SMTP_PORT` | `587` | |
| `SMTP_USER_NAME` | — | |
| `SMTP_PASSWORD` | — | |
| `SMTP_AUTHENTICATION` | `plain` | STARTTLS is always enabled. |
| `MAIL_FROM` | `reminders@example.com` | Sender address; also the default VAPID subject. |
| `APP_HOST` | `example.com` | Host used for links inside emails. |

### Push notifications (optional)

Without these the push toggle is hidden and email still goes out.

| Variable | Default | Notes |
|---|---|---|
| `VAPID_PUBLIC_KEY` | — | Generate once with `bin/rails runner 'k = WebPush.generate_key; puts k.public_key; puts k.private_key'` and never rotate: rotating invalidates every subscription. |
| `VAPID_PRIVATE_KEY` | — | |
| `VAPID_SUBJECT` | `mailto:<MAIL_FROM>` | |

### Billing (optional)

Without Paddle there is no checkout and every household stays on the free plan. Reminders and playbooks
are never gated by plan either way.

| Variable | Default | Notes |
|---|---|---|
| `PADDLE_API_KEY` | — | |
| `PADDLE_WEBHOOK_SECRET` | — | Verifies `POST /webhooks/paddle`. |
| `PADDLE_ENVIRONMENT` | `sandbox` | Anything other than `production` is sandbox — the default that cannot charge anybody. |
| `PADDLE_PRICE_ID_HOUSEHOLD` | — | Falls back to `PADDLE_PRICE_ID`. |
| `PADDLE_PRICE_ID` | — | Legacy name for the household price. |
| `PADDLE_PRICE_ID_ARCHIVE` | — | |

### Runtime

| Variable | Default | Notes |
|---|---|---|
| `PORT` | `3000` (Puma) · `8080` (Compose host port) | |
| `RAILS_MAX_THREADS` | `3` (Puma), `5` (DB pool) | |
| `WEB_CONCURRENCY` | — | Puma worker count. |
| `JOB_CONCURRENCY` | `1` | Solid Queue worker processes. |
| `SOLID_QUEUE_IN_PUMA` | set in the `Dockerfile` | Runs the queue supervisor inside Puma so the nightly sweep cannot be forgotten. |
| `RAILS_LOG_LEVEL` | `info` | |
| `PIDFILE` | — | |

### Build and image internals

| Variable | Notes |
|---|---|
| `DOCARU_RULES_DIR` | Where `lib/docaru/dataset.rb` looks for rules. Defaults to `<repo>/rules`; **must stay set in the `Dockerfile`**, because inside the image `/lib` is a symlink to `/usr/lib` and the derived path is wrong. |
| `SECRET_KEY_BASE_DUMMY` | Set by the `Dockerfile` for `assets:precompile` only. Tells the encryption initializer it is building an image, not serving one. Never set it on a running instance. |
| `CI` | Turns on eager loading in the test environment. |

## Marketing site (`marketing/`)

| Variable | Default | Notes |
|---|---|---|
| `SITE_URL` | `https://docaru.com` | Canonical origin for generated URLs. |
| `PUBLIC_APP_URL` | `https://app.docaru.com` | Where "sign in" and pricing links point. |

Both default to production, so a build with no environment set produces the live site.

## Dataset toolchain

The toolchain reads nothing but `DOCARU_RULES_DIR`, and only as an override. `bin/validate` takes its
options as flags: `--strict` and `--max-age-days N`.
