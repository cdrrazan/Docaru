# Architecture

Docaru is a self-hosted, browser-encrypted vault for a household's documents, with a renewal engine on
top for the ones that expire. This page is the map. The *why* behind most decisions lives in code
comments, which cite the product spec ([`renewal-vault-spec.md`](../renewal-vault-spec.md)) by section.

## Three deployables, two data planes

One repository holds three things that deploy separately, and keeps them apart on purpose.

| Part | Path | Runtime | Deployed as |
|---|---|---|---|
| Renewal-rule dataset + toolchain | `rules/`, `schema/`, `lib/`, `bin/`, `test/` | Ruby standard library only — no gems, no Bundler | Static playbook site (`bin/build`) and a library the app loads |
| Application | `web/` | Rails 8.1, MySQL, Solid Queue inside Puma | Docker image (`Dockerfile`, `compose.yaml`) |
| Marketing site | `marketing/` | Astro, static HTML, no JavaScript | Cloudflare Pages |

The split that matters most is between the **public plane** and the **private plane**:

```mermaid
flowchart LR
  subgraph Public["Public plane — flat files, edited by PR, no user data"]
    R["rules/**/*.yml"] --> S["schema/renewal-rule.schema.json"]
    R --> L["lib/docaru<br/>Dataset · Rule · Timeline · Playbook"]
    L --> B["bin/build → site/ + rules.json"]
    L --> V["bin/validate"]
  end

  subgraph Private["Private plane — the app's MySQL database"]
    RC["RuleCatalog"] --> D["Document · Household · Member"]
    D --> RS["ReminderSchedule"]
    RS --> J["DeliverRemindersJob"]
    J --> M["ReminderMailer"]
    J --> P["DeliverPushJob"]
  end

  L -- "required explicitly by<br/>config/initializers/docaru_dataset.rb" --> RC
```

Rules are never loaded into ActiveRecord. The dataset is public data anyone can correct by pull request;
the database holds one household's private records. Keeping them in different stores is what keeps
them from leaking into each other.

## The dataset (`lib/docaru/`)

```mermaid
flowchart LR
  G["Dataset.load<br/>globs rules/**/*.yml"] --> Ru["Rule<br/>one YAML file"]
  Ru -- "resolve(context)" --> Re["Rule::Resolved<br/>override wins field by field"]
  Re --> T["Timeline<br/>start_by, feasible?, verdict"]
  T --> Pb["Playbook<br/>server-rendered HTML"]
```

- **`Rule`** — one YAML file. Its contexts are `"domestic"` plus every key of `abroad_overrides`; each
  (rule, context) pair is one playbook page.
- **`Rule::Resolved`** — the override wins field by field and the base rule fills the rest. An override
  cannot inherit `verified` from its parent.
- **`Timeline`** — computes the one number everything else renders:

  ```
  start_by = expires_on − processing.worst_case − max(prerequisite obtain_lead_days) − buffer_days
  ```

  Always `worst_case`, never `typical`. Verdict sentences live here so no two renderers can phrase the
  same rule differently.
- **`Playbook`** — one resolved rule as complete HTML, no JavaScript, no external requests.
- **`SchemaValidator`** — a hand-rolled JSON Schema 2020-12 subset, so validation needs no gems.
- **`Countries`** — names every ISO 3166-1 country. It does **not** decide which pages exist; that is
  `Rule#origins`.

`bin/validate` adds what JSON Schema cannot express: official-domain sourcing before `verified`,
staleness, path/field consistency, and feasibility (reported, not rejected — an impossible deadline is a
true fact about the world).

## The application (`web/`)

### Request side

| Area | Controllers | Notes |
|---|---|---|
| Public, crawlable | `PagesController`, `PlaybooksController`, `CalculationsController` | Server-rendered. Playbooks declare canonical URLs; answered calculator results are `noindex`. |
| Account | `RegistrationsController`, `SessionsController`, `PasswordsController`, `MembersController` | Rails 8 authentication generator, scoped to a household. |
| Vault | `DashboardController`, `DocumentsController`, `AttachmentsController`, `ScansController`, `VaultKeysController` | Records are always found *through* `Authentication#household`, so cross-household access is a 404 by construction. |
| Billing | `PlansController`, `PaddleWebhooksController` | The plan changes on the webhook, never on the redirect back. |
| Notifications | `PushSubscriptionsController` | Push is additive; email is always sent first. |

### Models worth knowing

- **`Document`** — `kind`, `issuing_country` and `expires_on` in the clear (the server computes dates);
  `identifier` and `notes` encrypted with Active Record Encryption. `expires_on` is nullable: a document
  without one is `:stored`, a finished state and the most common one.
- **`Household`** — the tenant. `STORAGE_LIMITS` meters bytes, never documents.
- **`RuleCatalog`** — the only bridge to the dataset. An unknown origin falls back to generic *abroad*
  timings, never to domestic.
- **`ReminderSchedule`** — derived on every sweep, never persisted, so correcting an expiry reshapes every
  future reminder with no backfill.
- **`PrerequisiteChain`** — joins dataset dependency edges to what the household holds, and flags when one
  lapsed document blocks another's renewal.
- **`RenewalCalculation`** — ActiveModel, not ActiveRecord: the anonymous calculator stores nothing.
- **`MachineReadableZone`** — ICAO 9303 TD3/TD1 parser with check-digit validation.
- **`Paddle`**, **`Subscription`**, **`WebhookEvent`** — idempotent by event id, ordered by `last_event_at`.

### Background work

```mermaid
sequenceDiagram
  participant Q as Solid Queue (inside Puma)
  participant J as DeliverRemindersJob
  participant S as ReminderSchedule
  participant R as Reminder
  participant Mail as ReminderMailer
  participant Push as DeliverPushJob
  Q->>J: every day at 7am (config/recurring.yml)
  loop each watched document
    J->>S: which stage is due?
    J->>R: claim the stage (transaction)
    J->>Mail: send email (always)
    J->>Push: enqueue push (if subscribed)
  end
```

At most one message per document per sweep; a failure on one document is logged and the sweep moves on.

## Encryption

Scans are encrypted in the browser by `app/javascript/controllers/vault_controller.js` (AES-GCM) under a
random **vault key**. The passphrase wraps that key, and so does a recovery code; the server stores both
wrapped copies and can open neither.

```mermaid
flowchart LR
  PP["Passphrase"] -- wraps --> VK["Vault key"]
  RC["Recovery code"] -- wraps --> VK
  VK -- "AES-GCM in the browser" --> C["Ciphertext"]
  C --> AC["AttachmentsController<br/>opaque bytes only"]
```

The server never decrypts, thumbnails, resizes or stores filenames. The service worker caches by
allowlist, so a private route can never land in CacheStorage by default.

## The marketing site (`marketing/`)

Astro with `output: "static"`. CI fails the build if a `<script>` tag or a third-party host appears in
the output. The renewal calculator stays in Rails rather than being reimplemented in JavaScript, so
`Timeline` remains the single place verdicts are phrased.
