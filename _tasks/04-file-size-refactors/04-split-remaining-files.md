# 04.04 Split remaining oversized files

- [ ] Status: not started

## Files
- `config/yaml_config_parser.dart` (250): extract per-section parsers (icon, splash, flavors).
- `flavors/flavor_dart_generator.dart` (208): extract template strings.
- Test files over 200 lines (`pipeline_test.dart` 287, `image_processor_test.dart` 255, `config_parser_test.dart` 249, `macos_icon_generator_test.dart` 215, `web_updater_test.dart` 201): split by feature. Decide first whether the 200-line rule applies to tests; record the decision in `AGENTS.md` (phase 07).
- Files at 199 lines (`macos_icon_generator.dart`): leave unless touched.

## Acceptance criteria
- `find lib -name '*.dart' | xargs wc -l | awk '$1>200 && $2!="total"'` lists only `ios_pbxproj_patcher.dart` and `macos_pbxproj_patcher.dart` (handled in phase 06).
