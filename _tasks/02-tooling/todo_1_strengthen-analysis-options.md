# 1. Strengthen analysis_options.yaml

**Depends on:** 01-stabilize/todo_1

## Summary

`analysis_options.yaml` enables 4 lint rules and includes no base set, so `dart analyze` checks little. Add the recommended set and strict language modes.

## Files

- analysis_options.yaml
- pubspec.yaml
- lib/ (findings)

## Steps

- [ ] Add `lints` to dev_dependencies.
- [ ] Add `include: package:lints/recommended.yaml`.
- [ ] Enable `strict-casts`, `strict-inference`, `strict-raw-types` under `analyzer: language:`.
- [ ] Add rules: `avoid_dynamic_calls`, `always_declare_return_types`, `avoid_print`, `prefer_const_constructors`, `prefer_const_declarations`, `directives_ordering`.
- [ ] Fix findings one rule family per commit. Route any `print` through `Logger`.
- [ ] Add no `// ignore:` without a one-line reason.

## Acceptance

- `make analyze` passes with the new config.
- `make verify` passes.
