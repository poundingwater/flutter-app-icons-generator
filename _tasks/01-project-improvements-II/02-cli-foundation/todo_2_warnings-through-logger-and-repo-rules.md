# 2. Route all output through Logger and enforce repo rules in tests
**Depends on:** None.
## Summary
`--strict` can only count warnings that go through `Logger`. Today `linux_updater.dart` (3 places) and `cli_runner.dart` write to `stderr` or `stdout` directly. Fix those, and add a test so new code cannot bypass the logger or break the 200-line limit.
## Files
- lib/src/cli/logger.dart
- lib/src/cli/console_logger.dart
- lib/src/cli/cli_runner.dart
- lib/src/platforms/linux/linux_updater.dart
- lib/src/cli/counting_logger.dart (new)
- lib/src/cli/default_factories.dart
- test/repo_rules_test.dart (new)
## Steps
- [ ] Replace the direct `stderr.writeln` calls in `linux_updater.dart` with `Logger.warning`. Keep the fatal-error handling in `cli_runner.dart` but route it through `Logger.fatalError`, except where the logger does not exist yet.
- [ ] Add `CountingLogger` (decorator) that counts `warning` and `platformError` calls. `--strict` (task 3) reads the counts.
- [ ] `test/repo_rules_test.dart`: fail when any file in `lib/` or `bin/` is over 200 lines, and when `stdout`, `stderr` or `print(` appears outside `console_logger.dart`, `arg_parser.dart` (usage text) and `bin/`. List allowed exceptions in the test with a reason each.
- [ ] Run `make verify`.
## Acceptance
- No warning reaches the terminal except through `Logger`.
- The repo-rules test fails when a new direct `stdout` call or a 201-line file is added.
- `make verify` passes.
