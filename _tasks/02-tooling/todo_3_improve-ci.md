# 3. Improve CI

**Depends on:** 01-stabilize/todo_1

## Summary

CI runs only on Ubuntu with the stable SDK and bypasses `make verify`. Add macOS, the minimum SDK, a publish dry run and coverage.

## Files

- .github/workflows/verify.yml
- pubspec.yaml
- scripts/test.mk

## Steps

- [ ] Add matrix `os: [ubuntu-latest, macos-latest]`.
- [ ] Add matrix `sdk: ['3.0.0', stable]`. If 3.0.0 fails, raise the `pubspec.yaml` SDK constraint to the real minimum.
- [ ] Replace the three separate steps with `make verify`.
- [ ] Add a `make publish-dry-run` step.
- [ ] Add a `make test-coverage` step and upload the report (no threshold).

## Acceptance

- Workflow passes on a PR for every matrix cell.
