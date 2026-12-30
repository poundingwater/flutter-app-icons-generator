✅ # 2. Split config_model.dart

**Depends on:** 02-tests-and-fixtures/todo_3

## Summary

`config_model.dart` has 393 lines and 8 classes. Give each class its own file and keep `config_model.dart` as a re-export so imports do not change.

## Files

- lib/src/config/config_model.dart
- lib/src/config/models/ (new; one file per class)
- test/property/config_roundtrip_test.dart

## Steps

- [x] Move `AppIconsConfig`, `IconConfig`, `PlatformIconConfig`, `ResolvedIconConfig`, `BackgroundImage`/`BackgroundColor` (with their base `BackgroundConfig`), `SplashConfig` and `SourceImage` to `config/models/`.
- [x] Move `_mapHash` to a shared helper in the same folder.
- [x] Leave `config_model.dart` as `export` lines only.
- [x] Run `config_roundtrip_test.dart`.

## Acceptance

- Every new file is under 200 lines.
- No import changes outside `config/`.
