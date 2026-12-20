# Numerologie

**English** | [Polski](README.pl.md)

A private Ruby on Rails web app. It takes a name and a date and time of birth, calculates a set of numerology indicators, and draws them on an SVG diagram. The interface is in Polish. Only users whose accounts were created by an administrator can sign in.

> **Written by AI.** This README was written by an AI assistant (Claude, by Anthropic) in December 2026, based on the source code, the git history and the repository configuration. Its purpose is to help a new developer understand the project quickly and start working on it safely. The bugs described here were verified against the code. The numerology rules themselves (what counts as a "correct" result) should still be confirmed with the author.

## Contents

- [Project history](#project-history)
- [What the app does](#what-the-app-does)
- [Architecture](#architecture)
- [Calculation logic](#calculation-logic)
- [Work in progress: "personal day" mode](#work-in-progress-personal-day-mode)
- [Running locally](#running-locally)
- [Configuration](#configuration)
- [Tests](#tests)
- [Deployment](#deployment)
- [Security and private data](#security-and-private-data)
- [To do and to improve](#to-do-and-to-improve)

## Project history

All of the code was written by one author, **Marcin Zadka** ([@mrz944](https://github.com/mrz944)), who appears as "MZ" in the git history. The core of the app was built in about 10 days in August 2023. Since then the project has only been maintained.

| Period | What was built |
| --- | --- |
| July 2025 | Alternative "Dzień osobisty" (personal day) calculation mode: migration, form field, service changes (work in progress, see below) |
| 5 March 2024 | Change to the numerology calculation formula |
| 24–26 August 2023 | Sign-in (Devise) without registration, results visible only to their owner, privacy policy, tooltips for abbreviations, Polish flash messages, layout polish |
| 18–22 August 2023 | Name numerology (classic and Chaldean), validation, service refactoring, Iowan Old Style font, RSpec tests for the service |
| 17 August 2023 | Project start: Rails skeleton, calculation service, SVG generator, Tailwind, deployment to Fly.io |

## What the app does

- **Users:** a closed group of people. There is no public registration. Sign-in uses email and password (Devise).
- **Main flow:** sign in → form (name, date and time, calculation mode) → "Oblicz" (Calculate) button → result page with a diagram and numbers.
- **The home page** (`/`) is the form for a new calculation. Every result is saved to the database and is visible only to its owner.
- **A result contains:** a diagram of soul cycles and family cycles, life path (DŻ), full shaman age (PWS), great gift number (WLD), and the soul, personality and goal numbers (LD, LO, LC) in classic and Chaldean numerology.

## Architecture

This is a small Rails monolith: 2 models, 1 main controller and 2 services, with no background jobs and no external APIs. **Results are not stored in the database.** Only the inputs are stored, and the result is recalculated every time the result page is opened.

```mermaid
flowchart LR
    B[Browser<br/>form and result] -->|request| C[NumerologiesController<br/>Devise: signed-in users only]
    C <-->|read / write| DB[(PostgreSQL<br/>users, numerologies)]
    C -->|show action| S[NumerologyService<br/>all calculations]
    S --> G[SvgGeneratorService<br/>fills numerology.svg]
    G --> V[show view<br/>SVG diagram and numbers]
    V -->|HTML| B
```

| Layer | Technology / file |
| --- | --- |
| Language and framework | Ruby 3.2.2, Rails 7.0.7 |
| Database | PostgreSQL; tables `users` and `numerologies` |
| Authentication | Devise: sign-in and validation only (no registration, no password reset) |
| Frontend | ERB, Tailwind CSS, Hotwire (Turbo, Stimulus), importmap; Iowan Old Style font |
| Logic | `app/services/numerology_service.rb`, `app/services/svg_generator_service.rb` |
| Diagram template | `app/templates/numerology.svg` (source: `numerology.sketch`) |
| Tests | RSpec (`spec/`); outdated Minitest in `test/` |
| Infrastructure | Docker, Fly.io, Sentry |

Key files:

```
app/
  controllers/numerologies_controller.rb  # CRUD for calculations, ownership check
  models/numerology.rb                    # name, date, calculation mode, personal day date
  models/user.rb                          # Devise
  services/numerology_service.rb          # all of the numerology (no database dependency)
  services/svg_generator_service.rb       # writes results into the SVG template (Nokogiri)
  templates/numerology.svg                # diagram template, fields by id (e.g. soul_cycle_1_1)
  views/numerologies/                     # form, result (_numerology.html.erb)
spec/services/numerology_service_spec.rb  # formula tests for a sample date
```

## Calculation logic

All of the numerology lives in one class, `NumerologyService`. It does not depend on the database: it takes a name, a date and a mode, and returns a hash of results. It is the most important and best-tested file in the project.

The basic operation is **reduction**: summing a number's digits until the result is below 10 or is a master number (11, 22, …, 99). The `reduce` method returns the whole path, e.g. `[32, 5]`. Views usually show the first and the last element.

The project uses Polish names for the indicators. The English names below are translations for orientation.

| Indicator (hash key) | In the UI (Polish) | Calculated from |
| --- | --- | --- |
| `life_path` | DŻ – droga życia (life path) | sum of the digits of DDMMYYYY |
| `incarnation_key` | diagram | sum of the digits of DDMM (a different formula in "personal day" mode) |
| `incarnation_key_negative` | diagram | difference between day and month |
| `soul_cycles`, `family_cycles` | diagram | incarnation key + successive digits of year, hour and minute, then pairwise sums (8 → 4 → 2 → 1) |
| `full_shaman_age` | PWS – pełny wiek szamański (full shaman age) | difference and sum of the last soul and family cycles |
| `full_gift_number` (+ `_negative`) | WLD – wielka liczba daru (great gift number) | gift number from the cycles + last two digits of the year |
| `incarnation_cross` | second number next to DŻ | life path minus incarnation key |
| `classic_numerology`, `chaldean_numerology` | LD, LO, LC (soul, personality, goal) | letters of the name: vowels (soul), consonants (personality), all (goal) |
| `destiny_number`, `turning_points`, `gift_number` | not displayed | calculated but not used in views |

The service also knows a second diagram layout, `:circle_mechanics` ("mechanika koła", wheel mechanics), but the app always uses `:primal_matrix` ("pierwotna matryca stworzenia", primal matrix of creation).

## Work in progress: "personal day" mode

Work on an **alternative** calculation mode started in July 2025. It is in the repository, but treat it as experimental. Comments marked `ALTERNATYWA` (alternative) point to it in the code.

| Mode (`calculation_mode`) | Status | Description |
| --- | --- | --- |
| `cykl_formujacy` (formative cycle) | default, verified | the original calculation; all existing records use it |
| `dzien_osobisty` (personal day) | alternative, in progress | requires a second date (`personal_day_datetime`); changes the incarnation key and its negative aspect, and therefore all cycles |

What the change includes:

- migration `db/migrate/20250723092310_add_calculation_mode_to_numerologies.rb` (columns `calculation_mode`, defaulting to `cykl_formujacy`, and `personal_day_datetime`),
- `enum` and validation in `app/models/numerology.rb`,
- a mode selector in `app/views/numerologies/_form.html.erb` (labelled "eksperymentalny", experimental, in the UI),
- new branches in `NumerologyService#incarnation_key` and `#incarnation_key_negative`.

To settle with the author before the mode can be considered done:

1. The incarnation key sums the **unreduced** values (`.first`). Example: 29.09 gives 20 + 20 = 40 instead of 2 + 2 = 4. If the intent was to sum the reduced values, use `.last`.
2. With a large key, `incarnation_cross` becomes negative. Example: born 29.09.2000 with personal day 29.09 gives −18.
3. The negative aspect of the key is calculated only from the personal day date, ignoring the formative cycle date. This needs confirming.
4. There are no RSpec tests for this mode.

## Running locally

Requirements: Ruby 3.2.2 (`.ruby-version`), PostgreSQL 14+ and Bundler.

```bash
bundle install
bin/rails db:prepare     # creates the database, migrates and loads db/seeds.rb
bin/dev                  # server on http://localhost:3000 + tailwindcss:watch (Procfile.dev)
```

In development, `db/seeds.rb` creates a sample account `demo@example.com` with the password `password123`. You can provide your own:

```bash
SEED_USER_EMAIL=me@example.com SEED_USER_PASSWORD='SecretPassword123!' bin/rails db:seed
```

You can also create an account in the console:

```ruby
# bin/rails console
User.create!(email: "me@example.com", password: "SecretPassword123!")
```

## Configuration

The repository contains no passwords, keys or server credentials. Configuration templates:

| File | Purpose | In the repository |
| --- | --- | --- |
| `.env.example` | list of environment variables with descriptions | yes (template) |
| `fly.toml.example` | Fly.io deployment configuration | yes (template); `fly.toml` is in `.gitignore` |
| `config/database.yml` | development / test / production databases | yes; the production password comes only from an env variable |
| `config/credentials.yml.enc` | encrypted `secret_key_base` | yes (encrypted) |
| `config/master.key` | key to decrypt the credentials | **no**; ask the author or generate new credentials |
| `db/seeds.local.rb` | real user accounts | **no**; private file, in `.gitignore` |

### Environment variables

| Variable | Where needed | Description |
| --- | --- | --- |
| `RAILS_MASTER_KEY` | production | key for `config/credentials.yml.enc` (instead of the `config/master.key` file) |
| `DATABASE_URL` | production | PostgreSQL URL; on Fly.io it is set by `fly postgres attach` |
| `NUMEROLOGIE_DATABASE_PASSWORD` | production (optional) | database password, if you don't use `DATABASE_URL` |
| `SENTRY_DSN` | production (optional) | error reporting; empty = Sentry disabled |
| `RAILS_MAX_THREADS` | optional | database connection pool size (default 5) |
| `SEED_USER_EMAIL`, `SEED_USER_PASSWORD` | development | sample account from `db/seeds.rb` |

Example `.env` (Rails does not load it by itself; use `export`, [direnv](https://direnv.net/) or a secrets manager):

```bash
export RAILS_MASTER_KEY=0123456789abcdef0123456789abcdef
export DATABASE_URL=postgres://numerologie:password@localhost:5432/numerologie_production
export SENTRY_DSN=https://key@o000000.ingest.sentry.io/0000000
```

### New credentials (if you don't have `master.key`)

```bash
rm config/credentials.yml.enc
EDITOR="code --wait" bin/rails credentials:edit   # creates a new master.key and credentials
```

Pass the new `master.key` to the server as `RAILS_MASTER_KEY`. Note: changing `secret_key_base` signs out all users.

### Real user accounts

Production accounts go in `db/seeds.local.rb`. `db/seeds.rb` loads it automatically if it exists. The file is in `.gitignore`.

```ruby
# db/seeds.local.rb (DO NOT commit)
User.find_or_create_by!(email: "person@example.com") do |user|
  user.password = "StrongPassword123!"
end
```

## Tests

```bash
bundle exec rspec
```

- `spec/services/numerology_service_spec.rb` checks concrete results for a sample date (14.04.1994, 18:50). It is the main safety net when changing formulas: every change to the service should come with a test.
- **The spec is partly out of date.** Since the formula change of 5 March 2024 (family cycles calculated from the negative aspect of the key, `:primal_matrix` layout), 2 expectations no longer match the code: `family_cycles` (spec: last cycle 292, code: 263) and `full_shaman_age` (spec: `[37, 547]`, code: `[8, 518]`). The spec values correspond to the old formula, which remains in the code as `:circle_mechanics`. The other 13 expectations match.
- The `test/` directory (Minitest) is outdated scaffold code (fixtures without a user, no sign-in). It does not pass and should be removed.
- If RSpec fails to start with `cannot load such file -- .../tailwindcss-rails...`, run `bundle pristine tailwindcss-rails` or `bundle install` again.

## Deployment

Production runs on [Fly.io](https://fly.io) in the `waw` region (Warsaw), from an image built by the `Dockerfile`.

```bash
cp fly.toml.example fly.toml          # and set your app name in the `app` field
fly launch --no-deploy               # only for the first deployment of a new app
fly postgres create                  # database, if you don't have one yet
fly postgres attach <database-name>  # sets DATABASE_URL
fly secrets set RAILS_MASTER_KEY=... SENTRY_DSN=...
fly deploy
```

- Every release automatically runs `bin/rails db:prepare` (`release_command` in `fly.toml`).
- Machines stop when idle (`min_machines_running = 0`), so the first request after a break is slower.
- User accounts in production: `fly ssh console -C "/rails/bin/rails console"`.

Access to the existing production environment (Fly.io, Sentry, database) has to come from the author. It is not in the repository.

## Security and private data

- Real user emails and passwords **never** go into the repository. Use `db/seeds.local.rb` for them.
- `config/master.key`, `.env*` and `fly.toml` are in `.gitignore`.
- The early migration `20230824071032_add_user_id_to_numerologies.rb` used to create a technical account `default@example.com` with a fixed password on an empty database. The password is now random. **On an existing production database this account may exist with the old password: check it and delete it or change its password.**
- Users who received their passwords in plain text (e.g. by email) should change them.

## To do and to improve

Based on a code review from December 2026, most important first.

### Bugs

- [ ] **Polish letters in the name crash the result page.** The letter maps in `NumerologyService` only cover a–z. Names like "Łukasz Żółć" or "Anna-Maria" raise `TypeError: nil can't be coerced into Integer` (`numerology_values`). Fix: transliterate (`I18n.transliterate`), skip characters not in the map, and add a test.
- [ ] **The `/numerologies` list is broken and loads every user's records.** `index` uses `Numerology.all`, and the `_numerology.html.erb` partial needs `svg` and `numerology_data` locals it doesn't get. Scope it to `current_user.numerologies` and give it its own list view.
- [ ] `set_numerology` looks up the record globally and only then checks ownership. Simpler and safer: `current_user.numerologies.find(params[:id])`.
- [ ] "Personal day" mode: finish it following the list in [Work in progress](#work-in-progress-personal-day-mode).
- [ ] The "Dzień osobisty" field toggle in the form relies on `DOMContentLoaded`, which doesn't fire on Turbo navigation. Replace it with a Stimulus controller.
- [ ] `_numerology.html.erb` has one extra `</div>` that closes the page container early.

### Security and maintenance

- [ ] Rails 7.0 and Ruby 3.2 no longer receive security fixes. Upgrade to Rails 7.2/8.0 and Ruby 3.3+ (and Puma 6+).
- [ ] Check the `default@example.com` account in production (see [Security](#security-and-private-data)).
- [ ] The privacy policy is only reachable after sign-in (global `authenticate_user!`). Add `skip_before_action :authenticate_user!` to `StaticPagesController`. Its text is a generic template that needs adapting.
- [ ] Sentry traces 100% of requests (`traces_sample_rate = 1.0`). Lower it if traffic grows.
- [ ] Add `null: false` to the `calculation_mode` column.

### Tests

- [ ] Update the `family_cycles` and `full_shaman_age` expectations in `numerology_service_spec.rb` to the current formula (once the author confirms `:primal_matrix` is correct) and add a separate test for `:circle_mechanics`.
- [ ] Remove the outdated `test/` directory (Minitest) or rewrite it in RSpec.
- [ ] Add tests for: "personal day" mode, Polish names, `SvgGeneratorService`, access limited to one's own records (request spec).
- [ ] Add CI (e.g. GitHub Actions with PostgreSQL) so `rspec` runs on every push.

### Cleanup

- [ ] Remove dead code: `<% if false %>` blocks in the layout and in `show.html.erb`, the unused `:circle_mechanics` layout (or expose it), and the unfinished notes at the end of `numerology_service.rb`.
- [ ] Translate the leftover scaffold strings ("Numerologies", "prohibited this numerology from being saved") and Devise messages (`config/locales`, `config.i18n.default_locale = :pl`).
- [ ] Set `config.time_zone = "Warsaw"` if times should be interpreted as Polish local time.
- [ ] Add the new fields (`calculation_mode`, `personal_day_datetime`) to the JSON response (`_numerology.json.jbuilder`).
- [ ] Document the numerology rules (sources, definitions of the indicators) in a separate document: today they exist only in the code and the spec.
