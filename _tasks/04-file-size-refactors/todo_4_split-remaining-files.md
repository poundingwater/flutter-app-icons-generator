# 4. Split remaining oversized files

**Depends on:** 04-file-size-refactors/todo_1

## Summary

Other `lib/` files over 200 lines, plus five test files. The two pbxproj patchers are excluded because phase 06 replaces them.

## Files

- lib/src/config/yaml_config_parser.dart (250)
- lib/src/flavors/flavor_dart_generator.dart (208)
- test/integration/pipeline_test.dart (287)
- test/core/image_processor_test.dart (255)
- test/config/config_parser_test.dart (249)
- test/platforms/macos_icon_generator_test.dart (215)
- test/platforms/web_updater_test.dart (201)

## Steps

- [ ] Decide whether the 200-line rule applies to tests; write the decision here and in `AGENTS.md` (`07-docs/todo_1`).
- [ ] Extract per-section parsers (icon, splash, flavors) from `yaml_config_parser.dart`.
- [ ] Extract template strings from `flavor_dart_generator.dart`.
- [ ] If the rule applies to tests, split the five test files by feature.

## Acceptance

- `find lib -name '*.dart' | xargs wc -l | awk '$1>200 && $2!="total"'` lists only the two pbxproj patchers.
- `make verify` passes.
