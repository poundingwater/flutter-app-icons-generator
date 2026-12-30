# AGENTS.md — Flutter App Icons Generator

> **Note for AI Agents:** You must strictly follow the architectural conventions, coding style, and operational directives defined in this document. Always read this file before making modifications or adding new features.

---

## 1. Project Overview & Tech Stack

A Dart CLI tool that generates platform-specific app icons and native splash screens for Flutter projects with full app flavor support.

- **Language:** Dart (SDK ^3.11.0)
- **Type:** CLI executable (pub package)
- **Dependencies:** `args`, `image`, `xml`, `yaml`
- **Dev Dependencies:** `test`, `glados` (property-based testing), `lints` (base lint set)
- **Supported Platforms:** Android, iOS, macOS, Linux, Windows, Web

---

## 2. Core AI Operating Directives

- Proactively audit for architectural flaws. Prefer scalable, future-proof solutions over quick patches.
- Restrict external explanations to 2–3 concise bullet points max for routine edits; prefer inline code comments. The limit does not apply to audits or reviews.
- This is a pure Dart package — no Flutter SDK dependency. Use `dart` commands, not `flutter`.

---

## 3. Directory & Architectural Structure

This project follows a **layered module architecture** with platform-specific generators isolated from core logic.

```text
├── bin/
│   └── flutter_app_icons_generator.dart   <-- CLI entry point
├── lib/
│   ├── flutter_app_icons_generator.dart   <-- Public barrel export
│   └── src/
│       ├── cli/                           <-- CLI layer (arg parsing, runner, logging, pipeline steps)
│       │   ├── arg_parser.dart            <-- Command-line argument definitions
│       │   ├── asset_detector.dart        <-- Detects asset files in project
│       │   ├── cli_runner.dart            <-- Top-level CLI orchestration
│       │   ├── console_logger.dart        <-- Console output implementation
│       │   ├── default_factories.dart     <-- DI factory defaults
│       │   ├── logger.dart                <-- Logger interface
│       │   ├── pipeline_runner.dart       <-- Pipeline execution logic
│       │   ├── pipeline_step.dart         <-- Step interface
│       │   ├── *_step.dart                <-- Steps: confirm_overwrite, flavor_files, generate_assets,
│       │   │                                  git_status, load_config, splash_notice
│       │   ├── flavor_platform_configurator.dart
│       │   └── platform_processor.dart
│       ├── config/                        <-- Configuration parsing & validation
│       │   ├── config_model.dart          <-- Config data model (exports models/)
│       │   ├── config_parser.dart         <-- Parser interface
│       │   ├── config_printer.dart        <-- Config summary output
│       │   ├── config_resolver.dart       <-- Resolves merged config values
│       │   ├── config_validator.dart      <-- Validates config integrity
│       │   ├── yaml_config_parser.dart    <-- YAML-specific parser implementation
│       │   ├── yaml_icon_section_parser.dart / yaml_section_parsers.dart
│       │   └── models/                    <-- Config model classes (app_icons, icon, splash, background, ...)
│       ├── core/                          <-- Core generation engine (platform-agnostic)
│       │   ├── asset_cleaner.dart         <-- Cleans stale generated assets
│       │   ├── icon_generator.dart        <-- Icon generation orchestrator
│       │   ├── image_optimizer.dart       <-- Image optimizer interface
│       │   ├── default_image_optimizer.dart
│       │   ├── image_processor.dart       <-- Image processor interface
│       │   ├── default_image_processor.dart
│       │   ├── platform_updater.dart      <-- Platform manifest updater interface
│       │   └── splash_generator.dart      <-- Splash screen generation
│       ├── flavors/                       <-- App flavor support
│       │   ├── flavor_model.dart          <-- Flavor data model
│       │   ├── flavor_parser.dart         <-- Parses flavor configurations
│       │   ├── flavor_printer.dart        <-- Flavor summary output
│       │   ├── flavor_dart_generator.dart <-- Generates Dart flavor constants
│       │   ├── flavor_dart_templates.dart
│       │   └── flavor_main_dart_updater.dart
│       ├── platforms/                     <-- Platform-specific generators (<x>_icon_generator, <x>_splash_generator, <x>_updater)
│       │   ├── android/                   <-- Also: adaptive/legacy icon + resource writers, manifest, colors.xml, gradle (groovy/kts) patchers
│       │   ├── ios/                       <-- Also: pbxproj patcher/cloner, schemes, xcconfig generators
│       │   ├── macos/                     <-- Also: pbxproj patcher/cloner, asset catalog linker, legacy icon cleaner
│       │   ├── linux/
│       │   ├── windows/
│       │   └── web/
│       └── shared/                        <-- Cross-cutting shared utilities
│           ├── constants.dart             <-- Shared constants (icon size tables)
│           ├── exceptions.dart            <-- Custom exception types
│           ├── launch_json_generator.dart <-- VS Code launch config generation
│           ├── podfile/                   <-- CocoaPods helpers (podfile_flavor_patcher.dart)
│           └── xcode/                     <-- pbxproj structural parser: tokenizer, section parser,
│                                              document/file/object, build settings, field/object mutators,
│                                              serializer, saver, atomic writer, id generator,
│                                              runner reader, swift_version_resolver
├── test/
│   ├── cli/                               <-- CLI layer tests
│   ├── config/                            <-- Config layer tests
│   ├── core/                              <-- Core engine tests
│   ├── flavors/                           <-- Flavor tests
│   ├── fixtures/                          <-- Native project fixtures (base/, variants/)
│   ├── helpers/                           <-- Shared test helpers (fixture_loader, pipeline_fakes, pbxproj_inspector)
│   ├── integration/                       <-- Integration tests
│   ├── platforms/                         <-- Platform generator tests
│   ├── property/                          <-- Property-based tests (glados)
│   └── shared/                            <-- Shared utility tests (incl. shared/xcode/)
├── example/                               <-- Example config files and assets
├── scripts/                               <-- Makefile modules (build.mk, deps.mk, quality.mk, test.mk)
├── .github/workflows/verify.yml           <-- CI
├── CHANGELOG.md                           <-- Release notes
├── CONTRIBUTING.md                        <-- Contributor guide
└── _tasks/                                <-- Task/issue tracking documents
```

---

## 4. Core Coding Rules & Guardrails

### A. File Size & Component Splitting

- **Strict Maximum Length:** Keep all files in `lib/` and `bin/` under **200 lines**. Test files are exempt (grouped by feature), as are fixtures.
- **Platform Generators:** Each platform lives in its own sub-directory under `platforms/`. Platform-specific logic must never leak into `core/` or `config/`.
- **Interface Segregation:** Core abstractions (`image_processor.dart`, `image_optimizer.dart`, `platform_updater.dart`) define contracts. Default implementations live in separate files (`default_image_processor.dart`, etc.).

### B. Code Style & Typing

- **Idiomatic Dart:** Write clean, performance-optimized, idiomatic Dart code.
- **Strict Typing:** Avoid `dynamic` unless interacting with JSON/YAML deserialization boundaries.
- **Linter Rules:** Enforced via `analysis_options.yaml`:
  - `prefer_final_locals`
  - `prefer_single_quotes`
  - `sort_constructors_first`
  - `unawaited_futures`
  - Also enabled: `package:lints/recommended.yaml`, `strict-casts`, `strict-inference`, `strict-raw-types`, `always_declare_return_types`, `avoid_dynamic_calls`, `avoid_print` (use `Logger`), `directives_ordering`, `prefer_const_constructors`, `prefer_const_declarations`, `public_member_api_docs`
  - No `// ignore:` without a one-line reason.
- **File Naming:** Use snake_case. Meaningful suffixes where applicable: `_model.dart`, `_parser.dart`, `_generator.dart`, `_validator.dart`.
- **Prefer `final`** for all local variables and parameters that are not reassigned.
- **Use single quotes** for strings unless the string contains a single quote.

### C. Architecture Principles

- **Dependency Inversion:** Core logic depends on interfaces (e.g., `ImageProcessor`, `ImageOptimizer`, `PlatformUpdater`). Implementations are injected via factory constructors.
- **Pipeline Pattern:** The CLI uses a pipeline architecture (`pipeline_runner.dart`) — each step is a discrete unit.
- **Platform Constants:** Platform path constants live in `platforms/<x>/`, not in `core/`, `config/` or `shared/`.
- **Platform Isolation:** Each platform generator is self-contained. Adding a new platform means adding a new directory under `platforms/` without modifying existing platform code.
- **Config-Driven:** All behavior is driven by the parsed YAML config model. No hardcoded paths or platform assumptions in core logic.

### D. Testing Conventions

- **Unit tests** mirror the `lib/src/` structure under `test/`.
- **Property-based tests** use the `glados` package for fuzz/generative testing.
- **Integration tests** live in `test/integration/` and test full pipeline runs.
- **Test doubles:** Use hand-written fakes for interface-based test doubles.
- **Idempotency:** Running the tool twice must produce identical files.
- **Fixtures:** Native-file tests use fixtures from `test/fixtures/`. Fixture files are exempt from the 200-line limit.
- **Test file length:** the 200-line limit does not apply to test files.
- **Changelog:** Add a `CHANGELOG.md` entry for every user-visible change.
- **Docs and examples stay in sync:** Any change to config fields, CLI flags, platform behavior, generated or modified files, defaults, or error messages must update, in the same change:
  - `README.md` (relevant sections, config reference, platform tables, troubleshooting).
  - `example/*.yml`, `example/example.md`, `example/example.dart` (add or adjust a config that shows the feature; keep the install version current).
  - The `--init` template and CLI help text, if the config or flags changed.
  - `test/integration/example_configs_test.dart` runs every `example/*.yml` through the tool, so a new example file is covered automatically.

### E. Native File Modification Policy

- **No regex on structured formats.** Do not use regex-based string manipulation to modify `project.pbxproj`, `Info.plist`, or any XML/plist/AST-structured file.
- **Android manifests:** Use `package:xml` for all `AndroidManifest.xml` reads and writes.
- **Plist files:** Use `package:xml` DOM parsing for all plist reads and writes.
- **pbxproj files:** Use the structural parser in `lib/src/shared/xcode/` for all reads and writes. Do not add regex-based pbxproj modifications.
- **Migration:** The pbxproj migration is complete (see `_tasks/07-pbxproj-structural-parsing/migrate-pbxproj-to-structural-parsing.md`). Manual Xcode build checks are tracked in `_tasks/07a-pbxproj-migration-execution/todo_9_validation-and-close-out.md`.
- **Accepted regex exceptions (text patches, idempotency-tested):** HTML (`web/index.html`), Ruby (`Podfile`), C++ (`my_application.cc`), `.rc` (`Runner.rc`), Gradle, Dart. See `_tasks/06-structured-file-hardening/todo_2_audit-remaining-regex-use.md`.
- **Read-only exception:** `lib/src/shared/xcode/swift_version_resolver.dart` keeps regex to read `SWIFT_VERSION` (no writes). Decision recorded in `_tasks/07a-pbxproj-migration-execution/todo_9_validation-and-close-out.md`.
- **Rationale:** pbxproj is a NeXTSTEP ASCII plist with nested blocks and multiple targets. Regex cannot reliably scope to the correct target/section and has caused wrong-target insertion bugs.

---

## 5. How to Apply Code Changes (Edit Strategy)

1. **Targeted Edits:** Make surgical modifications. Retain existing comments, structural layouts, and untouched helper methods.
2. **Preserve Invariants:** Do not alter existing public API signatures without explicit instruction.
3. **Platform Isolation:** Do not leak platform-specific logic into `core/`, `config/`, or `shared/`. Keep platform code in `platforms/<platform>/`.
4. **Interface-First:** When adding new capabilities, define the interface in `core/` first, then implement.
5. **Config Awareness:** New features that require user configuration must update `config_model.dart`, `config_parser.dart`, and `config_validator.dart`.

---

## 6. Verification Commands

Run these exact terminal commands to verify your changes before finalizing a task:

```bash
# Full verification (mirrors CI) — format check + analyze + test
make verify

# Individual steps:
make format-check    # Check formatting without modifying files
make analyze         # Static analysis (fatal on infos and warnings)
make test            # Run all tests

# Run a single test:
dart test <path> -n "<name>"

# Other useful commands:
make get             # Install dependencies
make format          # Auto-format code
make build           # Compile executable
make publish-dry-run # Validate package for pub.dev
```

**CI Pipeline** (`.github/workflows/verify.yml`) runs on all PRs and pushes to `main`:

1. `dart pub get`
2. `dart format --output=none --set-exit-if-changed .`
3. `dart analyze --fatal-infos --fatal-warnings`
4. `dart test`

---

## 7. Task Workflow

- Task/issue documents live in `_tasks/`. `_tasks/AGENTS.md` governs task files. Reference these when working on specific issues.
- Always run `make verify` before considering a task complete.
- Commit messages should be concise and descriptive (imperative mood).
