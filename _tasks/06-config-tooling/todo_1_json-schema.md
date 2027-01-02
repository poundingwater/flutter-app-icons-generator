# 1. Ship a JSON Schema for the YAML config
**Depends on:** 01-config-hardening/todo_3.

## Summary
Editors can autocomplete and validate the YAML when a schema is referenced. Publish one and reference it from the template and examples.

## Files
- lib/src/config/config_printer.dart (template header)
- example/*.yml
- schema/flutter_app_icons_generator.schema.json (new)
- test/config (schema test)
- pubspec.yaml (include in package)

## Steps
- [ ] Write the schema for `icon`, `splash`, `flavors`, `platforms`, including the padding range and hex pattern decided in 01-config-hardening tasks 1 and 2.
- [ ] Add a test that validates every example yml against the schema so the two do not drift.
- [ ] Add `# yaml-language-server: $schema=<url>` to the template and examples. Record where the schema is hosted.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- The template and examples validate against the schema.
- A new config key without a schema update fails the test.
- `make verify` passes.
