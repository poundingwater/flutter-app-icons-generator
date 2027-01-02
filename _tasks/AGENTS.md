# 🤖 AGENTS.md — Task Planning (`_tasks/`)

> Rules for creating todo task files. Read together with the root `AGENTS.md`.
> Nested rules here take precedence on conflict.

## Layout

- **Location:** `_tasks/<feature-name>/` (kebab-case). Finished features move to `_tasks/_archive/`.
- **Files:** one file per task, named `todo_<N>_<kebab-name>.md`, with `N` starting at 1 in execution order.
- **Groups:** a large effort is a parent folder (for example `01-project-improvements-II/`) holding numbered subfolders `NN-<topic>/`. Folder numbers and task numbers together are the execution order, so never reorder without renumbering. A task names another task as `<NN-topic>/todo_<N>`, or `todo_<N>` inside its own folder.
- **Release plan:** a parent folder may hold one `release-plan.md` that maps subfolders to releases.
- **No `README.md`** in a feature folder. The numbers give the order, and each task states its own dependencies.
- Older folders may use a different layout. Leave them alone. These rules apply to new tasks.

## Task file template

```md
# <N>. <Title>

**Depends on:** <task numbers, or "None.">

## Summary

<1–3 sentences: what and why.>

## Files

- <paths touched, relative to repo root or service>

## Steps

- [ ] <concrete, verifiable step>

## Acceptance

- <observable outcomes>
```

## Content rules

- Each task is independently readable.
- Name real files, functions and services. Check that every referenced path exists before writing. Do not invent paths.
- Split a task that spans services. Order cross-service tasks by dependency.
- Record measurements and decisions in the task file that produced them.
- Steps must follow the service rules: the 200-line limit, UPPERCASE enum values, and so on.

## Definition of done for generator tasks
Applies to every task that writes or edits files in a user's project (native files, assets, `lib/flavors.dart`, `launch.json`) or changes existing generated output. Validation-only tasks are exempt.
- **Idempotency:** a test runs the generator twice and asserts the second run changes nothing. For cleanup, a test asserts that removing a config key removes the files it produced.
- **User edits:** when a native file differs from what the tool would generate, skip it and list it in a warning. Do not overwrite it. `lib/flavors.dart` handling is the pattern to follow.
- **Fresh-project check:** run the tool on a new `flutter create` project (current stable Flutter), with and without flavors where relevant, then build the affected platform. Record the Flutter version and the result in the task file.
- **Versioning:** adding an option is a minor release. A change to existing output needs a deprecation warning in a minor release first, and removal in the next major release. Every such change gets a CHANGELOG.md entry that names the semver impact.
- **Experimental label:** splash keeps the `experimental` label until Android and iOS are verified on a device or emulator. Remove the label per platform. While a feature is experimental, its output may change in a minor release without a deprecation period, if the CHANGELOG says so.
- **Write through the tool's rules:** generator code must stay visible to `--dry-run` (02-cli-foundation/todo_1) and report every warning through `Logger.warning` so `--strict` counts it. `test/repo_rules_test.dart` enforces the logger rule and the 200-line limit.
- **Own files first:** write tool-owned files with the prefix `faig_` (or `Faig` for Apple asset names) next to the user's files, and edit a user-owned file only for the smallest change that points to ours. Use `package:xml` or the structural pbxproj API for those edits. When a user-owned file does not match the known template, skip it and warn. If a flavor source set can override a main resource by name, prefer that over editing.
- **Platform folders:** new platform code goes in `lib/src/platforms/<platform>/<feature>/` (`icon`, `splash`, `flavor`, `resources`, `manifest`, `gradle`). One responsibility per file. Split before a file passes 150 lines.
- **CI fresh-project case:** the manual "build a fresh project" check is replaced by a case in the CI job from 01-foundation/todo_1. Record the Flutter version the case ran on.
- **Schema:** every task that adds a config key updates `lib/src/config/known_keys.dart` and the JSON schema in the same change (after 04-config-tooling/todo_2).
- **Unknown config keys:** warn in a minor release and fail in the next major release. `--strict` turns warnings into errors.
