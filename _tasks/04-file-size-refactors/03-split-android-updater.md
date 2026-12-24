# 04.03 Split `platforms/android/android_updater.dart` (315 lines) and `android_icon_generator.dart` (319 lines)

- [ ] Status: not started

## Steps
1. `android_updater.dart`: separate Gradle Groovy handling, Gradle Kotlin handling, and manifest handling into `android_gradle_groovy_patcher.dart`, `android_gradle_kts_patcher.dart`, `android_manifest_updater.dart`. The manifest file is rewritten in phase 05, so extract it unchanged now.
2. `android_icon_generator.dart`: separate legacy mipmap generation, adaptive icon generation, and monochrome/XML resource writing.
3. Keep `AndroidUpdater` and `AndroidIconGenerator` as thin coordinators with the same constructors.

## Acceptance criteria
- All resulting files under 200 lines; Android tests and idempotency test green.
