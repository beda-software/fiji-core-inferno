MODE ?= default
ifeq ($(MODE), default)
compose = docker compose
else ifeq ($(MODE), aidbox)
compose = docker compose -f compose.yaml -f compose.aidbox.yaml
endif
inferno = run inferno
ber_generate = bundle exec rake "ig:generate[$(IG)]"
ber_ig_download = bundle exec rake "ig:download[$(IG)]"
# IG=<slug> lints just lib/<slug>_test_kit/; unset (the default) lints every generated kit.
lint_generated = if [ -n "$(IG)" ]; then rubocop -A "lib/$(IG)_test_kit/"; else for dir in lib/*_test_kit/; do [ -d "$$dir" ] && rubocop -A "$$dir"; done; fi

.PHONY: setup generate summary new_release tests run pull build up stop down rubocop migrate clean_generated ig_download uploadfig_generate_local

setup: pull build migrate

# IG=<slug> targets one configured IG (rake ig:generate[<slug>]); unset generates every IG
# under configs/*/.
generate:
	if [ "$(MODE)" = "local" ]; then \
		$(ber_generate); \
		sh -c '$(lint_generated)'; \
	else \
		$(compose) $(inferno) $(ber_generate); \
		$(compose) $(inferno) sh -c '$(lint_generated)'; \
	fi

# IG=<slug> targets one configured IG (rake ig:download[<slug>]); unset downloads every IG
# under configs/*/.
ig_download:
	if [ "$(MODE)" = "local" ]; then \
		$(ber_ig_download); \
	else \
		$(compose) $(inferno) $(ber_ig_download); \
	fi

tests:
	$(compose) run -e APP_ENV=test inferno bundle exec rspec

run: build up

pull:
	$(compose) pull

build:
	$(compose) build

up:
	$(compose) up

stop:
	$(compose) stop

down:
	$(compose) down

rubocop:
	$(compose) $(inferno) rubocop

rubocop-fix:
	$(compose) $(inferno) rubocop -A

migrate:
	$(compose) $(inferno) bundle exec rake db:migrate

# IG=<slug> wipes just lib/<slug>_test_kit/generated/; unset wipes every generated kit.
clean_generated:
	if [ -n "$(IG)" ]; then \
		sudo rm -rf "lib/$(IG)_test_kit/generated/"; \
		git checkout "lib/$(IG)_test_kit/generated/"; \
	else \
		for dir in lib/*_test_kit/generated/; do \
			[ -d "$$dir" ] || continue; \
			sudo rm -rf "$$dir"; \
			git checkout "$$dir"; \
		done; \
	fi

start_from_zero: stop down setup run

full_develop_restart: stop down generate setup run
