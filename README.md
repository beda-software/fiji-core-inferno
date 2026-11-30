# Fiji Core Inferno Test Kit

An [Inferno](https://inferno-framework.github.io/) test kit that checks a FHIR server against the
[Fiji Core FHIR Implementation Guide](https://core.fhir.health.gov.fj/index.html). The tests are
generated from the IG package; the current suite targets version `0.9.1-ci-build`.

## Run

Requires Docker.

```sh
make setup   # pull images, build, run DB migrations
make run     # start the stack
```

Open http://localhost and pick the "Fiji Core" suite. Stop with `make stop`.

## Regenerate the tests

```sh
make ig_download IG=fiji_core   # fetch the latest IG package and update configs/fiji_core/config.json
make generate IG=fiji_core      # regenerate lib/fiji_core_test_kit/generated/
```

The generator is configured in `configs/fiji_core/config.json`. Add `MODE=local` to run either
command without Docker.

## License

See [LICENSE](LICENSE).
