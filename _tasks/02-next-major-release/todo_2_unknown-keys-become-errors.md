# 2. Unknown config keys become errors
**Depends on:** 01-project-improvements-II/03-config-hardening/todo_4 (warning shipped in a minor release).
## Summary
Unknown keys under `icon`, `splash`, `flavors` and `platforms` warn today. In the next major release they fail validation.
## Files
- lib/src/config/known_keys.dart (created or moved by an earlier task)
- lib/src/config/validation/splash_validator.dart (created or moved by an earlier task)
- lib/src/config/validation/icon_validator.dart (created or moved by an earlier task)
- lib/src/config/validation/flavor_validator.dart (created or moved by an earlier task)
## Steps
- [ ] Turn the warning into a validation error with the same message.
- [ ] Update tests, README and CHANGELOG.md (breaking).
- [ ] Run `make verify`.
## Acceptance
- A config with an unknown key fails before any file is written.
- `make verify` passes.
