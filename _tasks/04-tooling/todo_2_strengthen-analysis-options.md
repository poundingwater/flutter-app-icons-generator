✅

# 2. Strengthen analysis_options.yaml

**Depends on:** 03-file-size-refactors/todo_4, 06-structured-file-hardening/todo_2

## Summary

`analysis_options.yaml` enables 4 lint rules and includes no base set, so `dart analyze` checks little. Add the recommended set and strict language modes after the file splits, so findings are fixed once in the final file layout.

## Files

- analysis_options.yaml
- pubspec.yaml
- lib/ (findings)

## Steps

- [x] Add `lints` to dev_dependencies.
- [x] Add `include: package:lints/recommended.yaml`.
- [x] Enable `strict-casts`, `strict-inference`, `strict-raw-types` under `analyzer: language:`.
- [x] Add rules: `avoid_dynamic_calls`, `always_declare_return_types`, `avoid_print`, `prefer_const_constructors`, `prefer_const_declarations`, `directives_ordering`, `public_member_api_docs` (needed for `09-release-readiness/todo_1`).
- [x] Fix findings one rule family per commit. Route any `print` through `Logger`.
- [x] Add no `// ignore:` without a one-line reason.

## Acceptance

- `make analyze` passes with the new config.
- `make verify` passes.
