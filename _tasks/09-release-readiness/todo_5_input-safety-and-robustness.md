# 5. Input safety and robustness

**Depends on:** 05-git-safety-check/todo_1

## Summary

The tool reads paths from YAML and writes into native project files. A production tool should reject paths outside the project and survive malformed or unusual files.

## Files

- lib/src/config/config_validator.dart
- lib/src/config/yaml_config_parser.dart
- lib/src/core/default_image_processor.dart
- test/config/config_validator_test.dart (new)
- test/integration/robustness_test.dart (new)

## Steps

- [ ] Reject config image paths that resolve outside the project root unless explicitly allowed; add validator tests (`../`, absolute paths, symlinks).
- [ ] Validate flavor names against a strict identifier pattern before they are used in file names, Gradle, Xcode scheme names and Dart identifiers.
- [ ] Cap source image dimensions and file size; test a zero-byte, corrupt and very large PNG; errors must be messages with a non-zero exit code, never stack traces.
- [ ] Test native files with CRLF line endings, tabs, a BOM, and a missing optional file (for example no `web/` directory).
- [ ] Confirm every error path returns a documented exit code and leaves partially written files cleaned up or listed.
- [ ] Windows: run the test suite on `windows-latest` in CI (path separators); add the cell to `.github/workflows/verify.yml`.

## Acceptance

- Each case above has a test; `make verify` passes on Ubuntu, macOS and Windows.
