# 2. Flavor icon badge
**Depends on:** 03-config-hardening/todo_3, 04-config-tooling/todo_2.
## Summary
Designers should not need one foreground per flavor. Add `flavors.<name>.icon.badge` (overlay image, position, scale) drawn over the generated icon. The badge must survive launcher masks on Android, so it is placed differently on adaptive and single-layer icons.
## Files
- lib/src/flavors/flavor_model.dart
- lib/src/flavors/flavor_parser.dart
- lib/src/config/models/icon_config.dart
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/core/default_image_processor.dart
- lib/src/core/image_processor.dart
- lib/src/core/icon_badger.dart (new)
- lib/src/platforms/android/icon/android_adaptive_icon_writer.dart (moved)
- lib/src/platforms/android/icon/android_legacy_icon_writer.dart (moved)
- test/core/image_processor_test.dart
- test/core/icon_badger_test.dart (new)
- test/flavors/flavor_parser_test.dart
## Steps
- [x] Decision: `badge.image` (overlay PNG) only. The `image` package's bitmap font looks poor and cannot be tested well, while an overlay is deterministic. Text badges are out of scope.
- [x] Decision: flavors are native only on Android, iOS and macOS, so the badge applies only there. Web, Linux and Windows use the top-level icon.
- [ ] Android adaptive icon: apply the badge to the foreground layer inside the 66dp safe zone (of 108dp), so a circle, squircle or teardrop mask cannot crop it. Scale and position are relative to that zone.
- [ ] Android legacy icon (`mipmap-*/ic_launcher.png`, used below API 26) and round icon: apply the badge to the finished single-layer icon, at the corner.
- [ ] iOS and macOS: apply the badge to the finished icon before resizing. Keep the corner inside the iOS rounded-rect mask.
- [ ] Add `badge.image`, `badge.position` (`top_right`, `bottom_right`, `top_left`, `bottom_left`) and `badge.scale`. Validate values and the image path.
- [ ] Tests on a fixture image with pixel assertions in the badge corner for each of the three placements.
- [ ] Meets the Definition of done for generator tasks in `_tasks/AGENTS.md` (idempotency test, user-edited files skipped with a warning, writes visible to `--dry-run`, warnings through `Logger.warning`, a case in the CI fresh-project job, CHANGELOG semver note).
- [ ] Sync docs and schema: README.md (section and `Configuration reference` tables), example/example.md, an example yml under example/ (confirm `test/integration/example_configs_test.dart` parses it), the `--init` template, `lib/src/config/known_keys.dart`, the JSON schema, and a CHANGELOG.md entry.
- [ ] Run `make verify`.
## Acceptance
- A flavor with a badge gets a badge on Android (adaptive and legacy), iOS and macOS, and the adaptive badge is fully inside the safe zone.
- Flavors without it are unchanged.
- `make verify` passes.
