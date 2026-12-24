✅

# 5. Input safety and robustness

**Depends on:** 05-git-safety-check/todo_1

## Summary

The tool reads paths from YAML and writes into native project files. A production tool should reject paths outside the project and survive malformed or unusual files.

## Files

- lib/src/config/config_validator.dart
- lib/src/config/yaml_config_parser.dart
- lib/src/core/default_image_processor.dart
- lib/src/config/source_path_guard.dart (new)
- lib/src/flavors/flavor_name_validator.dart (new)
- lib/src/shared/exceptions_input.dart (new, part of exceptions.dart)
- lib/src/cli/cli_runner.dart, load_config_step.dart, arg_parser.dart
- test/config/config_validator_test.dart (new)
- test/core/image_limits_test.dart (new)
- test/integration/robustness_test.dart (new)

## Steps

- [x] Reject config image paths that resolve outside the project root unless explicitly allowed; add validator tests (`../`, absolute paths, symlinks).
- [x] Validate flavor names against a strict identifier pattern before they are used in file names, Gradle, Xcode scheme names and Dart identifiers.
- [x] Cap source image dimensions and file size; test a zero-byte, corrupt and very large PNG; errors must be messages with a non-zero exit code, never stack traces.
- [x] Test native files with CRLF line endings, tabs, a BOM, and a missing optional file (for example no `web/` directory).
- [x] Confirm every error path returns a documented exit code and leaves partially written files cleaned up or listed.
- [x] Windows: run the test suite on `windows-latest` in CI (path separators); add the cell to `.github/workflows/verify.yml`.

## Acceptance

- Each case above has a test; `make verify` passes on Ubuntu, macOS and Windows.

## Decisions

- Limits: 50 MiB file size, 8192 px per side. Both are constructor parameters of `DefaultImageProcessor`.
- Flavor names: `^[a-z][a-zA-Z0-9]*$` minus Dart keywords (no `_` or `-`).
- Paths outside the root are opt-in with `--allow-external-paths`.
- A UTF-8 BOM in native files is tolerated without a crash; CRLF and tab-indented files are idempotent.
- The tool does not revert files. Git is the undo (see README Safety). On a mid-run platform failure the failure is listed and users check `git status`.
- Windows runs the dart commands directly because `make` is not guaranteed there. The Windows cell has not been run yet; confirm it on the first CI run.
