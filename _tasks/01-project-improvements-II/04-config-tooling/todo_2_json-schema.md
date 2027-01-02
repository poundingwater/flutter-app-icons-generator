# 2. Ship a JSON Schema for the YAML config
**Depends on:** 1, 03-config-hardening/todo_4.
## Summary
Editors can autocomplete and validate the YAML when a schema is referenced. Publish one, reference it from the template and examples, and add a test that keeps it in step with the code. Tasks after this one add their new keys to the schema as part of their own "sync" step.
## Files
- schema/flutter_app_icons_generator.schema.json (new)
- lib/src/config/known_keys.dart (from 03-config-hardening/todo_4)
- lib/src/config/config_printer.dart (template header)
- example/*.yml
- pubspec.yaml (dev dependency `json_schema`, and `schema/` included in the package)
- test/config/schema_test.dart (new)
## Steps
- [ ] Decision on hosting, recorded here: reference the schema by raw GitHub URL pinned to a release tag, `https://raw.githubusercontent.com/poundingwater/flutter-app-icons-generator/v<version>/schema/flutter_app_icons_generator.schema.json`. The repo (`https://github.com/poundingwater/flutter-app-icons-generator`) is already the package `homepage` and `repository`. A tag never moves, so old configs keep validating. Not chosen: the release page (HTML, not a file) and `https://poundingwater.com/open-source/` (a page, not a file host). The URL returns 404 until the tag is pushed, so add the schema URL update to the release checklist in `CONTRIBUTING.md`.
- [ ] Write the schema for `icon`, `splash`, `flavors` and `platforms`, including the padding range and hex pattern from 03-config-hardening tasks 2 and 3. Set `additionalProperties: false` only where `known_keys.dart` lists every key.
- [ ] Tests: every `example/*.yml` and the `--init` template (including its flavor example) validate against the schema. Every key in `known_keys.dart` exists in the schema and the reverse. A new config key without a schema update fails.
- [ ] A test asserts that the version in the template's `# yaml-language-server: $schema=` URL matches `pubspec.yaml` `version`.
- [ ] Add the `# yaml-language-server` line to the template and all examples.
- [ ] Sync docs: README.md (editor setup), example/example.md, CONTRIBUTING.md (release checklist), CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- The template and examples validate against the schema.
- A new config key without a schema update fails the test.
- `make verify` passes.
