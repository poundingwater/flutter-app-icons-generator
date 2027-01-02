# 1. iOS alpha removal option and App Store check
**Depends on:** 03-config-hardening/todo_3, 04-config-tooling/todo_2.
## Summary
The App Store rejects icons with an alpha channel. The property test `alpha_removal_test.dart` suggests removal exists. Check whether it is automatic, and expose `icon.ios.remove_alpha` (default true) with a flattening color. Done early because a rejected upload is the most costly failure in the list.
## Files
- lib/src/platforms/ios/icon/ios_icon_generator.dart (moved by 01-foundation/todo_2)
- lib/src/core/default_image_processor.dart
- lib/src/config/models/platform_icon_config.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- schema/flutter_app_icons_generator.schema.json (created or moved by an earlier task)
- test/property/alpha_removal_test.dart
## Steps
- [ ] Read the current alpha handling and record it here. If it is already always on, this task only adds the option and the flatten color.
- [ ] Add `remove_alpha` and `alpha_background` (hex, default white). Validate with `ColorParser`.
- [ ] Extend `alpha_removal_test.dart`, and add a test that reads the written 1024 px PNG and asserts it has no alpha channel by default.
- [ ] Apply the same rule to the macOS icon set only if macOS needs it. Record the answer.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, CI fresh-project case, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- iOS icons have no alpha by default.
- The flatten color is configurable.
- `make verify` passes.
