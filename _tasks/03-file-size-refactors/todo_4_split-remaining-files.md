✅

# 4. Split remaining oversized files

**Depends on:** 03-file-size-refactors/todo_1

## Summary

Other `lib/` files over 200 lines, plus five test files. The two pbxproj patchers are excluded because phase 07 replaces them.

## Files

- lib/src/config/yaml_config_parser.dart (250)
- lib/src/flavors/flavor_dart_generator.dart (208)
- test/integration/pipeline_test.dart (287)
- test/core/image_processor_test.dart (255)
- test/config/config_parser_test.dart (249)
- test/platforms/macos_icon_generator_test.dart (215)
- test/platforms/web_updater_test.dart (201)

## Steps

- [x] Decide whether the 200-line rule applies to tests; write the decision here and in `AGENTS.md` (`08-docs/todo_1`).
  - **Decision:** the 200-line limit applies to `lib/` and `bin/` only. Test files (201 to 287 lines, grouped by feature) are exempt, like fixtures. `08-docs/todo_1` must add this to `AGENTS.md`.
- [x] Extract per-section parsers from `yaml_config_parser.dart` into `yaml_icon_section_parser.dart` and `yaml_section_parsers.dart` (splash, platforms). Flavors were already in `flavor_parser.dart`.
- [x] Extract templates to `flavor_dart_templates.dart` and the main.dart rewrite to `flavor_main_dart_updater.dart`.
- [x] `macos_icon_generator.dart` (202 after formatting) also exceeded the limit; moved sizes, filename and Contents.json to `platforms/macos/macos_contents_json.dart`.
- [x] Rule does not apply to tests, so no test split.

## Acceptance

- `find lib -name '*.dart' | xargs wc -l | awk '$1>200 && $2!="total"'` lists only the two pbxproj patchers.
- `make verify` passes.
