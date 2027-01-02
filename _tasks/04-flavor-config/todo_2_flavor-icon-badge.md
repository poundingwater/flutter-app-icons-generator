# 2. Add flavor icon badge or banner
**Depends on:** None.

## Summary
Designers should not need one foreground per flavor. Add `flavors.<name>.icon.badge` (overlay image, position, scale) drawn over the generated icon. First version takes an overlay image only.

## Files
- lib/src/flavors/flavor_model.dart
- lib/src/flavors/flavor_parser.dart
- lib/src/config/models/icon_config.dart
- lib/src/core/default_image_processor.dart
- lib/src/core/image_processor.dart
- test/core/image_processor_test.dart
- test/flavors/flavor_parser_test.dart

## Steps
- [x] Decision: ship `badge.image` (overlay PNG) only. The `image` package's bitmap font looks poor and cannot be tested well, while an overlay is deterministic and designers control the result. Text badges (`badge.text`) are out of scope for this task.
- [ ] Add `badge.image` (overlay PNG), `badge.position` (`top_right`, `bottom_right`, `top_left`, `bottom_left`) and `badge.scale`. Apply after padding and before platform resizing.
- [ ] Tests on a fixture image with pixel assertions in the badge corner.
- [ ] Meets the "Definition of done for generator tasks" in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, fresh-project build check, semver and CHANGELOG note). Record the result of the fresh-project build check here.
- [ ] Sync docs: update README.md (section plus the `Configuration reference` tables), example/example.md, and add or update an example yml under example/. Confirm `test/integration/example_configs_test.dart` parses it. Add a CHANGELOG.md entry.
- [ ] Run `make verify`.

## Acceptance
- A flavor with a badge gets a badged icon on every platform.
- Flavors without it are unchanged.
- `make verify` passes.
