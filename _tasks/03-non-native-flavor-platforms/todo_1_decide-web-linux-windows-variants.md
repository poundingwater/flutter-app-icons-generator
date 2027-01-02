# 1. Decide how web, Linux and Windows could support variants
**Depends on:** 01-project-improvements-II (all folders shipped). Target: a later release.
## Summary
Flutter's `--flavor` maps to Android product flavors and Xcode schemes. Web, Linux and Windows have no native flavor, so the tool writes the top-level icon there and the README marks flavors as not supported. Users still ask for a dev icon on a web or desktop build. Decide whether a non-native variant is worth supporting.
## Files
- README.md
- lib/src/config/config_resolver.dart
- lib/src/platforms/web/icon/web_icon_generator.dart (created or moved by an earlier task)
- lib/src/platforms/linux/icon/linux_icon_generator.dart (created or moved by an earlier task)
- lib/src/platforms/windows/icon/windows_icon_generator.dart (created or moved by an earlier task)
## Steps
- [ ] Confirm on the current stable Flutter that `--flavor` has no effect on `flutter build web|linux|windows`, and record the version and output.
- [ ] Evaluate options: (a) a CLI flag such as `--variant dev` that selects which flavor's icon is written into the single native location before a build, (b) separate output folders per variant, (c) do nothing and document. Note that (a) makes the generated files depend on the last run, which conflicts with idempotency and git-clean checks.
- [ ] Record the decision. If (c), close this folder and keep the README note. Otherwise write implementation tasks here, each following the Definition of done in `_tasks/AGENTS.md`.
## Acceptance
- A recorded decision exists and the README matches it.
