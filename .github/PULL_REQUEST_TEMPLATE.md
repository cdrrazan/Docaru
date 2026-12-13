## Summary

<!-- What changed, and why. The why matters more: the diff already says what. -->

## Type of change

- [ ] Rule data (`rules/`)
- [ ] Application (`web/`)
- [ ] Dataset toolchain (`lib/`, `bin/`, `schema/`)
- [ ] Marketing site (`marketing/`)
- [ ] Docs, CI or config

<!-- ───── Rule changes: fill this in, delete the rest ───── -->

## Where it came from

<!-- Link the page you read. The issuing authority's own page carries the most weight. -->

### Rule checks

- [ ] `ruby bin/validate` passes
- [ ] Any figure I could not confirm is left as `draft` rather than guessed

<!-- Only if this PR moves a rule from draft to verified: -->

- [ ] I opened the authority's own page and read the current figures there
- [ ] `source_urls` includes that official page
- [ ] `verified_on` is today and `verified_by` is my GitHub handle

<!-- ───── Code changes: fill this in ───── -->

### Code checks

- [ ] Tests added or updated, and passing (`ruby test/schema_test.rb` / `bin/rails test`)
- [ ] Lint clean (`bin/rubocop`)
- [ ] Docs updated if behaviour, config or commands changed (README, `docs/`, `.env.example`)
- [ ] `CHANGELOG.md` `Unreleased` entry for anything a user would notice
