# 07.01 Update `AGENTS.md`

- [ ] Status: not started

## Steps
1. Reorder sections so D (Testing) precedes E (Native File Modification Policy), or rename letters.
2. Update the path reference to `_tasks/06-pbxproj-structural-parsing/02-migrate-pbxproj-to-structural-parsing.md` (already changed when this task set was created; verify).
3. Directory tree: add `lib/src/shared/xcode/` and `podfile/` contents, the `*_updater.dart` files, `test/fixtures/`, `test/helpers/`, `CHANGELOG.md`, `CONTRIBUTING.md`, `.github/`.
4. Pbxproj policy: add the interim rule. Bug fixes in existing regex patchers are allowed; new regex operations are not.
5. Native files policy: extend to `AndroidManifest.xml` (use `package:xml`); note Gradle, `.rc` and `.cc` files are text-based and must be covered by idempotency tests.
6. Config-driven principle: add that platform path constants live in `platforms/<x>/`.
7. Add rules: idempotency requirement, `--dry-run` support for new writers, fixture-based tests for native files, changelog entry per user-visible change, how to run one test (`dart test path -n "name"`).
8. Clarify the explanation limit ("2 to 3 bullets") applies to routine edits, not audits or reviews.
9. Sync lint list with 02.01, dependency list with 02.02, test-file line-limit decision with 04.04.

## Acceptance criteria
- Every path and command in `AGENTS.md` exists or runs.
