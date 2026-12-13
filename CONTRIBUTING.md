# Contributing a renewal rule

Every rule is one YAML file. Correcting one is editing that file and opening a pull request —
there is no build to set up, no account to make, and no user data anywhere near this repository.

**The most useful contribution is not a new country. It is verifying one that already exists.**
Most rules here are marked `draft`, meaning the numbers are estimates nobody has checked against
the issuing authority. Turning a single `draft` into a sourced `verified` is worth more than five
new drafts, because a wrong renewal date is worse than no page at all.

---

## Editing a rule

1. Find the file: `rules/<country>/<document-kind>.yml`.
2. Change it. [`SCHEMA.md`](SCHEMA.md) explains what each field means and why it exists.
3. Check your work:

   ```sh
   ruby bin/validate
   ```

   Ruby 3.4.10 or newer and nothing else — no gems, no bundler. If that command passes, CI will pass.

4. Open a pull request describing what you changed and linking the page you got it from.

To preview the pages your change produces:

```sh
ruby bin/build && open site/index.html
```

## Adding a country or a document

Copy the closest existing file and edit it. Two conventions the validator enforces, so that a rule
can always be found from its identity:

- the directory is the lowercased `country_code` — `NP` lives in `rules/np/`
- the filename is the `document_kind` with underscores as dashes — `police_clearance` is `police-clearance.yml`

`document_kind` is a closed list in [`schema/renewal-rule.schema.json`](schema/renewal-rule.schema.json).
If your document genuinely is not on it, add it there in the same pull request and say why — it is
closed so that the app consuming this data never meets a kind it has no interface for, not to keep
anyone out.

**A new country needs no application change.** Add `rules/ke/passport.yml` with `country_code: KE`
and it appears in the playbook index, gets its own pages, its own sitemap entries and its own
reminder arithmetic. The application already knows every country in ISO 3166-1 — the dataset decides
which of them have renewal answers, not which of them exist. Storing a Kenyan document has never
needed a Kenyan rule.

## Verifying a rule

This is the part that matters, so it has a bar.

To move a rule from `draft` to `verified`:

- [ ] Open the issuing authority's **own** page and read the current figures there.
- [ ] Confirm each of: the renewal window, processing time, fee, and the required document list.
- [ ] Put that page in `source_urls`. At least one source must be an official government domain —
      the validator checks this and will reject `verified` without one.
- [ ] Set `verified_on` to today and `verified_by` to your GitHub handle.
- [ ] Say in the pull request which figures changed and which you confirmed unchanged.

Blogs, visa agents, and forum posts are fine as *supporting* sources and are not sufficient on
their own. They are frequently copied from each other and are often years out of date; that is
exactly the failure this dataset exists to avoid reproducing.

Verification expires. CI fails any rule verified more than 365 days ago, which is deliberate: a
figure nobody has looked at in a year is not a verified figure, it is an old one.

## Estimating honestly

Where you cannot confirm something, leave it `draft` rather than guessing quietly. A `draft` rule
renders with a visible warning on every page and is genuinely useful; a confident wrong number is not.

Two fields decide whether the output is any good:

**`worst_case`, not typical.** Processing times are recorded as a range because reminders are
computed from the worst case. A date derived from the median is correct for the median applicant
and useless for everyone in the tail — and the tail is where a missed deadline costs someone their
job or their legal status. If you only know the typical figure, set `worst_case` to the longest
outcome you have actually seen reported.

**`obtain_lead_days` on prerequisites.** If a required document takes six weeks to get, that is six
weeks of the plan, not a checklist item. This field is what turns "renew by March" into "start in
November". Leaving it off produces a start date that is confidently too late.

## What does not belong here

- Personal documents, scans, or anybody's data. This repository is public reference data only.
- Agent, broker, or paid-service links. Link the authority.
- Legal advice, or anything phrased as a guarantee. These pages describe a process; they do not
  promise an outcome.

## Reporting something wrong without editing YAML

Open an issue saying which page is wrong, what it should say, and where you saw that. That is a
completely legitimate contribution, and it is how most corrections start.

---

# Contributing code

Rules are most of what this repository needs. Code is welcome too, under a few constraints that are
the point of the project rather than style preferences.

## Where things live

| Path | What | Toolchain |
|---|---|---|
| `rules/`, `schema/`, `lib/`, `bin/`, `test/` | The dataset and its validator | Ruby 3.4.10+ standard library. **No gems, no Bundler** — never add a dependency here. |
| `web/` | The Rails application | Bundler, MySQL 8.0+ / MariaDB 10.6+. Setup in [`web/README.md`](web/README.md). |
| `marketing/` | The static site | Node (version in `marketing/.nvmrc`). Static HTML only. |

[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) is the map; [`CLAUDE.md`](CLAUDE.md) has the reasoning
behind the decisions a change is most likely to collide with.

## Running the checks

```sh
# Dataset, from the repository root
ruby test/schema_test.rb
ruby bin/validate

# Application, from web/
bin/rails test        # Minitest with fixtures — this app does not use RSpec
bin/rubocop           # rubocop-rails-omakase, unmodified; bin/rubocop -a for safe autocorrect
bin/brakeman --no-pager
bin/ci                # everything CI runs

# Marketing site, from marketing/
npm ci && npm run build
```

## Branches and commits

- Branch from `develop` and open the pull request against `develop`. `main` is what is released.
- Branch names: `type/short-description`, e.g. `fix/playbook-canonical-url`.
- [Conventional Commits](https://www.conventionalcommits.org): `feat:`, `fix:`, `docs:`, `refactor:`,
  `test:`, `chore:`, `build:`, `ci:`, `style:`, `perf:`. One concern per commit.
- Add a line under `Unreleased` in [`CHANGELOG.md`](CHANGELOG.md) for anything a user would notice.

## Code style

- Ruby naming as usual: `snake_case` methods and files, `CamelCase` classes, `SCREAMING_SNAKE_CASE`
  constants, `?` for predicates, `!` for dangerous methods. Stimulus controllers are `kebab-case` in
  markup (`vault_controller.js` → `data-controller="vault"`).
- Public methods in `lib/docaru/` carry YARD tags.
- Comments explain *why*, often at length, and cite the spec by section. Match that; do not strip them.

## Things a pull request will be turned back for

- Server-side decryption, thumbnailing, resizing, or storing filenames of scans.
- A cap on the number of documents. Plans limit bytes, never documents.
- Gating reminders or playbooks behind a plan or billing state.
- Anything that makes a self-hosted instance depend on a hosted service.
- Anchoring a date to `processing.typical` or to the expiry date instead of `worst_case`.
- JavaScript in the marketing site's output.

## Supporting the project

If Docaru is useful to you and you would rather give money than time, the Sponsor button on the
repository funds the recurring work nobody volunteers for: re-reading every rule against the issuing
authority each year.
