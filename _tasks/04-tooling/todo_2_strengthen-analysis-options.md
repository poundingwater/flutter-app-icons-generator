# 2. Strengthen analysis_options.yaml

**Depends on:** 03-file-size-refactors/todo_4, 06-structured-file-hardening/todo_2

## Summary

`analysis_options.yaml` enables 4 lint rules and includes no base set, so `dart analyze` checks little. Add the recommended set and strict language modes after the file splits, so findings are fixed once in the final file layout.

## Files

- analysis_options.yaml
- pubspec.yaml
- lib/ (findings)

## Steps

- [ ] Add `lints` to dev_dependencies.
- [ ] Add `include: package:lints/recommended.yaml`.
- [ ] Enable `strict-casts`, `strict-inference`, `strict-raw-types` under `analyzer: language:`.
- [ ] Add rules: `avoid_dynamic_calls`, `always_declare_return_types`, `avoid_print`, `prefer_const_constructors`, `prefer_const_declarations`, `directives_ordering`, `public_member_api_docs` (needed for `09-release-readiness/todo_1`).
- [ ] Fix findings one rule family per commit. Route any `print` through `Logger`.
- [ ] Add no `// ignore:` without a one-line reason.

## Acceptance

- `make analyze` passes with the new config.
- `make verify` passes.
