# 2. Fix foreground_padding range mismatch between docs and validator
**Depends on:** 1.
## Summary
README.md and the generated config template say `foreground_padding` accepts 0.0–0.5. `ConfigValidator` rejects `>= 0.5`. Pick one rule and make code, messages, docs and tests agree.
## Files
- lib/src/config/validation/icon_validator.dart (from task 1)
- lib/src/config/validation/flavor_validator.dart (from task 1)
- lib/src/config/config_printer.dart (template comment)
- test/config/config_validator_test.dart
- README.md
- example/example.md
## Steps
- [x] Decision: exclusive upper bound. 0.5 leaves a zero-size foreground, so it is never valid. The validator stays as is, and docs change to `0.0 to <0.5`.
- [ ] Update the error messages in the padding check, the platform override check and the flavor check so all three use one shared constant or helper.
- [ ] Add boundary tests for 0.0, 0.4999, 0.5 and a negative value at top level, platform override, flavor and flavor platform override.
- [ ] Fix the wording in README.md, the comment in `config_printer.dart` and the active `flutter_app_icons_generator.yml` template.
- [ ] Add a CHANGELOG.md entry (fix, patch impact).
- [ ] Run `make verify`.
## Acceptance
- Docs, validator messages and tests state the same range.
- Boundary tests pass for all four scopes.
- `make verify` passes.
