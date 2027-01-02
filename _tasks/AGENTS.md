# 🤖 AGENTS.md — Task Planning (`_tasks/`)

> Rules for creating todo task files. Read together with the root `AGENTS.md`.
> Nested rules here take precedence on conflict.

## Layout

- **Location:** `_tasks/<feature-name>/` (kebab-case). Finished features move to `_tasks/_archive/`.
- **Files:** one file per task, named `todo_<N>_<kebab-name>.md`, with `N` starting at 1 in execution order.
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
- **Experimental label:** splash keeps the `experimental` label until Android and iOS are verified on a device or emulator. Remove the label per platform.
- **Unknown config keys:** warn in a minor release and fail in the next major release. `--strict` turns warnings into errors.
