# 2. Group platform files into feature subfolders
**Depends on:** 1.
## Summary
Each `platforms/<x>/` folder is flat (Android has 11 files, macOS 10) and the splash and flavor work adds about 30 more. Move files into feature subfolders now so new code has an obvious place and no file grows past the 200-line limit. Moves only, no behavior change. The CI baseline from task 1 proves it.
## Files
- lib/src/platforms/ (all platform folders)
- lib/flutter_app_icons_generator.dart (barrel, exports must stay valid)
- test/platforms/ (mirror the new structure per platform)
- AGENTS.md (section 3 structure tree and the platform rule)
## Steps
- [ ] Target layout (keep `<x>_updater.dart` at the platform root):
  - `android/icon/`: `android_icon_generator`, `android_adaptive_icon_writer`, `android_legacy_icon_writer`
  - `android/resources/`: `android_resource_writer`, `android_colors_xml_editor`
  - `android/gradle/`: `android_gradle_groovy_patcher`, `android_gradle_kts_patcher`, `android_gradle_utils`
  - `android/manifest/`: `android_manifest_updater`
  - `android/splash/`: `android_splash_generator`
  - `ios/icon/`: `ios_icon_generator`. `ios/splash/`: `ios_splash_generator`.
  - `ios/flavor/`: `ios_flavor_ids`, `ios_pbxproj_config_cloner`, `ios_pbxproj_patcher`, `ios_scheme_generator`, `ios_xcconfig_generator`, `ios_xcconfig_reference_updater`
  - `macos/icon/`: `macos_icon_generator`, `macos_asset_catalog_linker`, `macos_contents_json`, `macos_legacy_icon_cleaner`. `macos/splash/`: `macos_splash_generator`.
  - `macos/flavor/`: `macos_flavor_ids`, `macos_pbxproj_config_cloner`, `macos_pbxproj_patcher`, `macos_scheme_generator`, `macos_xcconfig_generator`
  - `web/`, `linux/`, `windows/`: `icon/` and `splash/` each. `web/manifest/` is created by 10-web-config/todo_3.
- [ ] Use the IDE or `dart` move refactor so imports update. Do not change class names or public signatures. If the barrel exports a moved path, update the export.
- [ ] Move tests into `test/platforms/<platform>/` (for example `test/platforms/android/android_updater_test.dart`). Keep test names.
- [ ] Update AGENTS.md section 3 and add the rule: new platform code goes in `platforms/<x>/<feature>/`, one responsibility per file.
- [ ] Run `make verify`, then the CI job from task 1.
## Acceptance
- No behavior change: same test results, and the CI fresh-project job is green.
- No platform folder has more than 5 files at its root besides subfolders.
- `make verify` passes.
