# Contributing

![Shipwrights build a wooden hull as a finished ship leaves the harbour.](docs/images/shipyard.jpg)

Start with the [local setup](docs/README.md#run-the-game). Follow the
[Code of Conduct](CODE_OF_CONDUCT.md) in issues and reviews.

## Choose a check

Run the smallest check that covers your change from the repository root.
Use `make help` to see more commands. `make bootstrap` installs the locked
dependencies and the matching Serverpod CLI.

| Change | Command |
| --- | --- |
| Rust rules and contracts | `make engine-check` |
| Engine, Dart binding and portable performance | `make engine-quality-check` |
| Flutter screens and input | `make flutter-client-check` |
| Map files and starting units | `make start-assets-test` and `make test-start` |
| Godot client or workbench | `make godot-check` |
| Serverpod | `make server-test` |
| PostgreSQL transactions | `make server-integration-test` |
| Browser client | `make test-web` |
| Dependencies and module boundaries | `make architecture-check` |

Run `make ci` before opening a pull request. It needs Docker Compose and
the SDKs for [local development](docs/README.md). Godot, browser
gameplay, PostgreSQL integration and [device tests](docs/critical-e2e.md)
run separately. See [release verification](docs/build-and-deploy.md#release-verification)
for release requirements.

## Generated files

Edit the sources, regenerate the affected output and review the diff.

| Source | Run from the repository root |
| --- | --- |
| [Flutter translations](clients/aonw_flutter/lib/l10n/) | `(cd clients/aonw_flutter && flutter gen-l10n)` |
| Serverpod endpoints or models | `(cd server && dart pub global run serverpod_cli:serverpod_cli generate)` |
| Database schema, after generation | `(cd server && dart pub global run serverpod_cli:serverpod_cli create-migration)` |

Run `make generated-code-check`. Commit source and generated files together.
For schema changes include the SQL and [migration registry](server/migrations/migration_registry.txt).

## Pull request checklist

- Explain the behavior change and list the checks you ran.
- Add a test that would catch the regression. Keep expected results independent
  of the implementation under test.
- Keep gameplay rules in [Rust](docs/engine-quality.md). Update affected
  clients, server contracts and documentation together.
- If a change replaces an accepted [architecture decision](docs/adr/README.md),
  add a superseding decision and update the corresponding checks.
- Keep credentials, signing keys, build output and unrelated changes out of the diff.
