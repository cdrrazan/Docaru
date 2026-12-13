# Deployment

Three things deploy, separately. Self-hosting the application is the default deployment, not an
afterthought: the reason to choose this over a cloud drive is that nobody else can read it.

| What | How | Config |
|---|---|---|
| Application (`web/`) | Docker Compose: the app plus MySQL 8.4 | `Dockerfile`, `compose.yaml`, `deploy/mysql-init.sql` |
| Marketing site (`marketing/`) | Cloudflare Pages | `marketing/astro.config.mjs` |
| Static playbooks (`bin/build`) | GitHub Pages, manual for now | `.github/workflows/pages.yml` |

## Application: Docker Compose

```sh
cp .env.example .env && $EDITOR .env    # generate the secrets, do not choose them
docker compose up -d --build
```

What that starts:

```mermaid
flowchart LR
  U["Browser"] -- ":8080 (PORT)" --> T["thruster :80 → Puma<br/>Rails + Solid Queue supervisor"]
  T --> DB[("db: MySQL 8.4<br/>docaru-db volume")]
  T --> ST[("docaru-storage volume<br/>encrypted attachments")]
```

- **One application process.** `SOLID_QUEUE_IN_PUMA` is set in the image, so the nightly reminder sweep
  (`DeliverRemindersJob`, 7am, `web/config/recurring.yml`) runs inside Puma. There is no worker service
  to forget.
- **The entrypoint runs `db:prepare`** before `rails server`. The app waits for MySQL's health check,
  because starting early would be a crash loop rather than a wait.
- **Four databases.** The app uses its own plus `_cache`, `_queue` and `_cable`. `deploy/mysql-init.sql`
  runs on first boot of an empty data directory and grants the app user those, scoped to its own prefix.
- **Health checks:** MySQL via `mysqladmin ping`; the app via `GET /up`.
- **Seeds never run in production.** `db/seeds.rb` is guarded to development and test, because an
  unguarded seed would plant a known password on every new instance.

Every variable is documented in [CONFIGURATION.md](CONFIGURATION.md). The minimum for a working instance
is the database passwords, `SECRET_KEY_BASE`, the three Active Record Encryption keys and SMTP.

### Backups

Back up **both** volumes, and the `.env` file:

- `docaru-db` — households, documents, expiry dates, wrapped vault keys.
- `docaru-storage` — the encrypted scans.
- `.env` — the encryption keys. Without them the encrypted columns are unreadable.

Neither volume is useful without the other. The scans themselves cannot be decrypted by whoever holds
the backup: only a household's passphrase or recovery code unwraps its vault key.

### Upgrading

```sh
git pull
docker compose up -d --build
```

Migrations run through `db:prepare` on start.

### Two things the image build taught

- **`DOCARU_RULES_DIR` must stay set in the `Dockerfile`.** The library lands at `/lib/docaru`, `/lib`
  on Debian is a symlink to `/usr/lib`, and the derived rules path comes out as `/usr/rules`. Every
  playbook then 404s while the index still answers 200 with an empty list.
- **`assets:precompile` boots production in a build layer** where no real key exists. The encryption
  initializer recognises `SECRET_KEY_BASE_DUMMY` and uses placeholders there, so no key is ever baked
  into an image.

## Marketing site: Cloudflare Pages

Build command `npm run build`, output directory `dist`, Node version from `marketing/.nvmrc`. Set
`SITE_URL` and `PUBLIC_APP_URL` for anything that is not production; both default to the live URLs.

Pages deploys on its own. The `Marketing site` workflow builds the same thing on every pull request and
fails if a `<script>` tag or a third-party host appears, because Pages reports its failures somewhere
nobody looks.

## Static playbooks: GitHub Pages

`ruby bin/build` writes the playbook site and `site/rules.json` to `site/` (never committed). The
`Publish playbooks` workflow is `workflow_dispatch` only until GitHub Pages is enabled for the
repository; once it is, add the push trigger back as the workflow's comment describes.
