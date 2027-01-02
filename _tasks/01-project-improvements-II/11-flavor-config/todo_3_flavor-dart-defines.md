# 3. Per-flavor dart_defines in launch.json
**Depends on:** 04-config-tooling/todo_2.
## Summary
Add optional `flavors.<name>.dart_defines` (string map) and write it into `.vscode/launch.json` as `--dart-define` args, using the existing `launch_json_generator.dart`. Scope decisions: `version_name_suffix` is dropped (Flutter takes versions from `pubspec.yaml` and `--build-name`, and a second source is confusing). `firebase` file paths are dropped (credentials and `flutterfire` are not an icon tool's job). `application_id_suffix` is dropped (`bundle_identifier` covers it).
## Files
- lib/src/flavors/flavor_model.dart
- lib/src/flavors/flavor_parser.dart
- lib/src/flavors/flavor_dart_generator.dart
- lib/src/flavors/flavor_dart_templates.dart
- lib/src/flavors/flavor_printer.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/shared/launch_json_generator.dart
- test/flavors/flavor_dart_generator_test.dart
- test/flavors/flavor_parser_test.dart
## Steps
- [x] Scope decision recorded in Summary: only `dart_defines` is built.
- [ ] Add `dartDefines` to `FlavorConfig` (`flavor_model.dart`) and parse it in `flavor_parser.dart`. Keys must match `[A-Z][A-Z0-9_]*`. Values are strings, and a non-string value is a `ConfigParseException` with the field path.
- [ ] Write the values as `--dart-define=KEY=VALUE` in the flavor's `.vscode/launch.json` entry. Merge without removing user-added args, and keep the write idempotent.
- [ ] Do not write secrets: document in the README that values end up in a committed file, and that secrets belong in `--dart-define-from-file` with a git-ignored file.
- [ ] Expose nothing in `lib/flavors.dart`. Users read values with `String.fromEnvironment`.
- [ ] Update `FlavorPrinter.printDefaultExample()`.
- [ ] Tests: parse and validation errors, launch.json merge, and a second run changing nothing.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- Only `dart_defines` is implemented.
- Generated `launch.json` contains the values and user-added args survive a re-run.
- `make verify` passes.
