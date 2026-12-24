# 02.01 Strengthen `analysis_options.yaml`

- [ ] Status: not started

## Goal
Make `dart analyze` meaningful. Today only 4 lint rules are enabled and no base rule set is included.

## Steps
1. Add `lints` to dev_dependencies.
2. In `analysis_options.yaml`: `include: package:lints/recommended.yaml`.
3. Under `analyzer: language:` enable `strict-casts`, `strict-inference`, `strict-raw-types`.
4. Add rules: `avoid_dynamic_calls`, `always_declare_return_types`, `avoid_print`, `prefer_const_constructors`, `prefer_const_declarations`, `directives_ordering`.
5. Fix all findings in small commits, one rule family at a time. `print` calls must go through `Logger`.
6. Keep `AGENTS.md` section 4.B in sync (done in phase 07).

## Acceptance criteria
- `dart analyze --fatal-infos --fatal-warnings` passes with the new config.
- No `// ignore:` added without a one-line reason.
