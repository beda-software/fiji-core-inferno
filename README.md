# Fiji Core Inferno Test Kit

An [Inferno](https://inferno-framework.github.io/) test kit for the
[Fiji Core FHIR Implementation Guide](https://core.fhir.health.gov.fj/index.html)
(`fj.gov.health.fhir.core`). The tests are generated from the IG package, and the
current suite targets IG version `0.9.1-ci-build`.

## Quick start

```sh
make setup   # pull images, build, run DB migrations
make run     # start the stack; the "Fiji Core" suite shows up in the Inferno UI
```

## Updating the IG and regenerating tests

1. Fetch the latest IG package with `make ig_download IG=fiji_core` (or
   `MODE=local make ig_download IG=fiji_core` without Docker). This uses the
   [fhir_packages_manager](https://rubygems.org/gems/fhir_packages_manager) gem to download the
   latest non-ignored version from `packages.fhir.org`/`packages.simplifier.net`, saves it to
   `lib/fiji_core_test_kit/igs/<version>.tgz` and updates `configs/fiji_core/config.json`.
   Package/version combinations to skip go in `fhir_packages_ignore.yml`.
2. Regenerate the tests with `make generate IG=fiji_core` (or `MODE=local make generate IG=fiji_core`).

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
`make ig_download` then `make generate` (set the `ig` input to `fiji_core`, or leave it blank for every configured IG), and opens a pull request with the result — only if something
actually changed. The PR body includes a before/after IG-version table per IG. It uses the
default `GITHUB_TOKEN` to push, so — per GitHub's own restriction on token-triggered pushes —
`ci.yml` won't automatically run on the branch it creates; re-run `ci.yml` manually on that
branch, or swap in a PAT secret via the workflow's `token:` input if you want it automatic.

## Configuration

The suite is configured in `configs/fiji_core/config.json`. Any other `config*.json` file next
to it (e.g. `config.200.json`) is applied as an override for one specific IG version, so several
IG versions can be generated into the same suite. `rake ig:generate[fiji_core]` (what
`make generate IG=fiji_core` runs) calls the generator once per override file, merging the base
config first each time.

Key sections:

- **`ig`**: IG package metadata and CapabilityStatement URLs (optionally `registries`, an array of
  package registry base URLs for `make ig_download` to check; defaults to `packages.fhir.org` and
  `packages.simplifier.net`)
- **`suite`**: display title, terminology server, outer groups, sidebar links
- **`constants`**: default values pre-filled in the Inferno UI
- **`configs.profiles`**: per-profile options (filters, search params, must-support exclusions)
- **`configs.resources`**: per-resource options (e.g. `"skip": true`)

## Project structure

```
.github/workflows/
  ci.yml               # rubocop + rspec on every push
  publish-gem.yml      # publish the gem on release
  update-ig-suites.yml # manual: download the latest IG, regenerate, open a PR
bin/
  hot-reload        # restarts inferno/worker when lib/**/*.rb changes
  ci/               # helper scripts update-ig-suites.yml uses to diff IG versions for its PR body
config/             # database, nginx and puma config
configs/fiji_core/
  config.json                # generator config for the Fiji Core suite
  capability-statement.json  # extra resource loaded via suite.extra_json_paths
env/                # app and Aidbox environment variables
lib/
  fiji_core_test_kit.rb      # entry point, requires the generated suite
  fiji_core_test_kit/
    version.rb      # gem version
    igs/            # IG .tgz packages
    generated/      # auto-generated tests (do not edit)
.env.example        # template for .env (copy it to .env, which is git-ignored)
fhir_packages_ignore.yml # package/version combos `make ig_download` should skip
fiji_core_test_kit.gemspec
search-params.json  # extra SearchParameter resources, referenced via suite.extra_json_paths
compose.yaml        # default Docker Compose stack
compose.aidbox.yaml # override for MODE=aidbox, layered on top of compose.yaml
Makefile, Rakefile, Procfile, Dockerfile, config.ru, worker.rb
```

## License

See [LICENSE](LICENSE).
