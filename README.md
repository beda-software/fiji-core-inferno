# WIP: Inferno Suite Template

A starter template for building [Inferno](https://inferno-framework.github.io/) test kits against one or more FHIR Implementation Guides. It ships with a configuration wizard that replaces all placeholders in one go, so you can go from clone to a working test kit in minutes — and a second wizard command to add each IG as its own suite, so one deployment can serve multiple IGs (or multiple versions of the same IG) side by side.

## Quick start

### Option 1 — Bootstrap script (recommended)

Download [create.sh](create.sh) once, then run it from any directory:

```sh
curl -fsSL https://raw.githubusercontent.com/beda-software/inferno-suite-template/main/create.sh -o create.sh
chmod +x create.sh
./create.sh my-test-kit          # clones template, strips history, runs wizard
./create.sh my-test-kit --no-wizard  # skip the wizard
```

The script clones the template, reinitialises git, and (optionally) launches the configuration wizard. It auto-detects Docker or a local Ruby installation for the wizard step.

### Option 2 — Manual clone + Docker wizard

```sh
git clone https://github.com/beda-software/inferno-suite-template my-test-kit
cd my-test-kit
./bin/setup.sh          # interactive wizard (requires Docker)
# ./bin/setup.sh --dry-run  # preview without writing files
```

### Option 3 — Manual clone + local Ruby wizard

```sh
git clone https://github.com/beda-software/inferno-suite-template my-test-kit
cd my-test-kit
gem install thor
ruby bin/wizard          # interactive wizard
# ruby bin/wizard --dry-run
```

The wizard has two commands, run in order. `configure` sets the kit-wide identity once:

| Section | What it configures |
|---|---|
| Kit identity | Gem name (snake_case) and Ruby module name (CamelCase) |
| Author & gem metadata | Author, email, summary, GitHub URL |

`add_ig` configures one Implementation Guide as its own suite — run it once per IG, including
the first one:

| Section | What it configures |
|---|---|
| Implementation Guide | Package ID, name, version, URLs, CapabilityStatement URL |
| Suite | Display title (this is what `configs/<slug>/` and `lib/<slug>_test_kit/` are named after), terminology server URL |
| Default constants | Pre-filled FHIR server URL, patient/encounter/practitioner IDs |

After `configure` finishes, add your first IG (repeat for each additional one):

```sh
ruby bin/wizard add_ig          # or: ./bin/setup.sh add_ig (Docker)
```

Then, per IG (substitute that IG's slug — the suite title, lowercased with underscores, e.g. "AU Core" → `au_core`):

1. Place its IG package at `lib/<slug>_test_kit/igs/<version>.tgz` — either manually, or by
   running `make ig_download IG=<slug>` (or `MODE=local make ig_download IG=<slug>`), which uses
   the [fhir_packages_manager](https://rubygems.org/gems/fhir_packages_manager) gem to fetch the
   latest non-ignored version of that IG from `packages.fhir.org`/`packages.simplifier.net`,
   save it into place, and update `configs/<slug>/config.json` accordingly. Omit `IG=` to
   download every configured IG at once. List package/version combinations to skip in
   `fhir_packages_ignore.yml` (shared across all IGs).
2. Run `make generate IG=<slug>` to generate tests from that IG (or `MODE=local make generate
   IG=<slug>` to run without Docker; omit `IG=` to generate every configured IG at once)
3. Run `make run` to start the stack — every generated suite shows up as its own entry in the Inferno UI

## Running the stack

```sh
make setup    # pull images, build, run DB migrations
make run      # build + start all services
make tests    # run the RSpec suite
make stop     # stop containers
make down     # stop and remove containers
```

`inferno` and `inferno-worker` auto-restart whenever a file under `lib/**/*.rb` changes — no
need to `make stop && make run` after `make generate` or a hand edit. This uses the custom
[`bin/hot-reload`](bin/hot-reload) watcher (`compose.yaml`'s `command:`), which hashes `lib/`
contents on an interval and restarts the process on any change. Content hashing is used instead
of `inotify`/`rerun`/`listen` because Docker bind mounts from a Windows (WSL2) or macOS host
don't reliably deliver native file-change events into the container. The same restart-on-change
behavior is wired into the `Procfile`, for `foreman`/`overmind`-based local runs outside Docker.

Tune it with env vars: `HOT_RELOAD_INTERVAL` (seconds between checks, default `2`),
`HOT_RELOAD_DIR` (watched tree, default `lib`), `HOT_RELOAD_PATTERN` (default `*.rb`).

Other useful targets:

```sh
make migrate             # run DB migrations only
make rubocop             # lint via RuboCop
make rubocop-fix         # lint and auto-fix
make clean_generated     # wipe generated tests (restores from git)
make start_from_zero     # stop + down + setup + run
make full_develop_restart  # stop + down + generate + setup + run
```

### Aidbox variant

Copy `.env.example` to `.env` (git-ignored) and set your Aidbox license:

```sh
cp .env.example .env
# then edit .env:
# AIDBOX_LICENSE=your-license-key
```

Then pass `MODE=aidbox` to any make target:

```sh
MODE=aidbox make run
```

`compose.aidbox.yaml` is a thin override layered on top of `compose.yaml` (the Makefile runs
`docker compose -f compose.yaml -f compose.aidbox.yaml` for you) — it only swaps the validator
service for an Aidbox-backed one; every other service is inherited from the base file.

## CI & automation

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`: `bundle exec
rubocop` and `bundle exec rspec` (`APP_ENV=test`, in-memory SQLite — no Postgres/Redis services
needed).
Both jobs use Ruby 3.3.6 via `ruby/setup-ruby` with `bundler-cache: true`.

`.github/workflows/update-ig-suites.yml` is manual only (`workflow_dispatch`). It runs
`make ig_download` then `make generate` for one IG (set the `ig` input to its slug) or every
configured IG (leave `ig` blank), and opens a pull request with the result — only if something
actually changed. The PR body includes a before/after IG-version table per IG. It uses the
default `GITHUB_TOKEN` to push, so — per GitHub's own restriction on token-triggered pushes —
`ci.yml` won't automatically run on the branch it creates; re-run `ci.yml` manually on that
branch, or swap in a PAT secret via the workflow's `token:` input if you want it automatic.

## Configuration

Every IG lives in its own `configs/<slug>/config.json`, written by `bin/wizard add_ig` — there's
no single shared config file. `<slug>` is the suite title lowercased with spaces turned into
underscores (this must match exactly, since the generator derives `lib/<slug>_test_kit/` from
the same title — the wizard computes it for you). `configs/_template.json` is the seed `add_ig`
copies from, not an active IG itself.

A `configs/<slug>/` directory can hold more than one file — `config.json` is always the base,
and any other `config*.json` file next to it (e.g. `config.200.json`) is applied as an override
for one specific IG *version*, letting you generate multiple versions of the same IG into the
same suite. `rake ig:generate[<slug>]` (what `make generate IG=<slug>` runs) calls the
generator once per override file found, base config merged first each time.

### Migrating an existing single-IG repo onto this layout

If your project predates this template's `configs/<slug>/` layout (its IG config still lives as
a root-level file, e.g. `config.json` or a `config.basic.json` + `config.200.json` pair), run
`bin/migrate_to_configs_dir.rb --slug <slug> --base <file> [--override <file> ...]` from that
repo's root. It asserts `--slug` matches the base config's own `suite.title` before touching
anything (a mismatch there would silently break generation later), `git mv`s the file(s) into
`configs/<slug>/`, and prints any remaining references to the old paths in `Rakefile`/`Makefile`/
`.github/workflows/*.yml` for you to update by hand — it deliberately doesn't try to rewrite
those itself. `lib/` is never touched.

Key sections inside one `configs/<slug>/config.json`:

- **`ig`** — IG package metadata and CapabilityStatement URLs (optionally `registries`, an array of
  package registry base URLs for `make ig_download` to check; defaults to `packages.fhir.org` and
  `packages.simplifier.net`)
- **`suite`** — display title, terminology server, outer groups, sidebar links
- **`constants`** — default values pre-filled in the Inferno UI
- **`configs.profiles`** — per-profile options (filters, search params, must-support exclusions)
- **`configs.resources`** — per-resource options (e.g. `"skip": true`)

See [TEMPLATE_PLACEHOLDERS.txt](TEMPLATE_PLACEHOLDERS.txt) for a full list of every placeholder and which files it appears in.

## Project structure

```
.github/
  workflows/
    ci.yml               # rubocop + rspec on every push
    update-ig-suites.yml # manual: download latest IG(s), regenerate, open a PR
bin/
  wizard            # configuration wizard (Ruby / Thor) — configure + add_ig
  setup.sh          # runs the wizard inside a Docker container
  migrate_to_configs_dir.rb # one-off script for backporting a pre-multi-IG repo onto this layout
  ci/               # helper scripts update-ig-suites.yml uses to diff IG versions for its PR body
config/
  database.yml      # DB connection config
  nginx.conf        # nginx reverse-proxy config
  puma.rb           # Puma web server config
configs/
  _template.json    # seed config `bin/wizard add_ig` copies from — not an active IG itself
  <slug>/
    config.json     # base config for this IG (ig, suite, constants, configs.profiles/resources)
    config.*.json   # optional per-version overrides, applied after config.json
env/
  app               # app environment variables
  aidbox            # Aidbox-specific environment variables
lib/
  my_test_kit.rb    # main kit entry point (kit identity only — no IG-specific code)
  my_test_kit/
    version.rb      # gem version
  <slug>_test_kit.rb # one per configured IG — accumulates require_relative lines per version
  <slug>_test_kit/
    igs/            # that IG's .tgz packages
    generated/      # that IG's auto-generated tests (do not edit)
spec/               # RSpec test suite
.env.example        # template for .env — copy to .env (git-ignored) and fill in secrets
.gitignore
.rubocop.yml        # excludes lib/*_test_kit/generated/** — generated code isn't hand-style-checked
fhir_packages_ignore.yml # package/version combos `make ig_download` should skip, across every IG
Makefile            # common dev tasks (most accept IG=<slug> to target one IG)
Procfile            # process definitions for foreman/overmind
Rakefile            # Rake task definitions (ig:generate[slug], ig:download[slug])
compose.yaml        # default Docker Compose stack
compose.aidbox.yaml # override for MODE=aidbox — layered on top of compose.yaml, not standalone
config.ru           # Rack entry point — boots Inferno::Application, mounts Inferno::Web.app
Dockerfile
my_test_kit.gemspec # gem metadata (kit identity — see TEMPLATE_PLACEHOLDERS.txt)
search-params.json  # extra SearchParameter resources, referenced via suite.extra_json_paths
worker.rb           # background worker entry point
```

## License

See [LICENSE](LICENSE).
