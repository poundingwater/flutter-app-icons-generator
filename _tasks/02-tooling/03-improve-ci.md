# 02.03 Improve CI

- [ ] Status: not started

## Goal
CI catches platform-specific and SDK-specific breakage.

## Steps
1. Matrix `os: [ubuntu-latest, macos-latest]` for the test job (iOS/macOS code paths).
2. Matrix `sdk: ['3.0.0', stable]`. If 3.0.0 fails, raise the `pubspec.yaml` SDK constraint to the real minimum.
3. Replace `dart test` with `make verify` so CI and local use one definition.
4. Add a `dart pub publish --dry-run` step.
5. Add coverage (`make test-coverage`) and upload the report; no threshold yet.

## Acceptance criteria
- Workflow passes on a PR for all matrix cells.
