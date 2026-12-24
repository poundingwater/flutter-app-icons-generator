# 04.02 Split `config/config_model.dart` (393 lines)

- [ ] Status: not started

## Steps
1. Move each class into its own file under `config/models/` (for example `icon_config.dart`, `splash_config.dart`, `flavor_config.dart` if it lives here, `background_config.dart`, `platform_override.dart`). Move `_mapHash` into a small shared helper.
2. Keep `config_model.dart` as a re-exporting file so existing imports keep working.
3. Run the `config_roundtrip_test` property test.

## Acceptance criteria
- Every new file under 200 lines. No import changes needed outside `config/`.
