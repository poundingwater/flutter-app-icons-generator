✅

# 2. Flavor build configurations for app extension targets

**Depends on:** None.

## Summary

Found in `09-release-readiness/todo_4`. `IosPbxprojConfigCloner` clones `Debug/Profile/Release` into `<Base>-<flavor>` only for the project and the Runner target. An embedded app extension (tested with a Share extension, `com.apple.product-type.app-extension`) keeps only `Debug/Release/Profile`. `flutter build ios --flavor dev` then fails:

```
Error (Xcode): Couldn't load Info dictionary for <...>/Debug-dev-iphoneos/Runner.app/PlugIns/ShareExt.appex
```

Verified fix by hand: adding `Debug-dev` etc. to the extension (cloned from its own base configs) gets past that error. The next error is:

```
Error (Xcode): Embedded binary's bundle identifier is not prefixed with the parent app's bundle identifier.
```

because the dev app is `com.example.extapp.dev` and the extension stays `com.example.extapp.ShareExt`. Setting the extension's `-dev` configs to `com.example.extapp.dev.ShareExt` makes the build pass. The prod flavor fails the same way on the first error (its bundle ID already matches).

`RunnerTests` without flavor configs is fine: `xcodebuild build-for-testing -scheme dev -configuration Debug-dev` succeeds because Xcode falls back to the test target's default configuration.

## Files

- lib/src/platforms/ios/ios_pbxproj_config_cloner.dart
- lib/src/platforms/macos/macos_pbxproj_config_cloner.dart
- lib/src/shared/xcode/pbxproj_runner_reader.dart
- test/platforms/ios_pbxproj_patcher_test.dart
- test/platforms/macos_pbxproj_patcher_test.dart
- test/fixtures/variants/ (new pbxproj variant with an app extension target)
- CHANGELOG.md

## Steps

- [x] Decide scope: clone flavor configs for every native target embedded in Runner (app extensions, watch apps), or for all native targets. Record the decision here.
  - **Decision:** embedded targets only, selected by `productType` (`isEmbeddedProductType` for iOS: app-extension, extensionkit, watchapp, watchkit, app clip; `isMacosEmbeddedProductType` for macOS: app-extension, extensionkit, xpc-service). Test bundles (`RunnerTests`) are skipped because Xcode falls back to their default configuration. Targets that already have `Debug-<flavor>` are skipped, so reruns are idempotent and projects patched by an older version get the extension configs too.
  - The Runner base bundle ID comes from Runner's `Release` config; on macOS it falls back to `Runner/Configs/AppInfo.xcconfig`.
- [x] Clone each such target's `Debug/Profile/Release` into `<Base>-<flavor>` with the target's own settings. Do not point them at the Runner flavor xcconfig and do not change their `ASSETCATALOG_COMPILER_APPICON_NAME`.
- [x] Rewrite the extension's `PRODUCT_BUNDLE_IDENTIFIER` in flavor configs when it is prefixed by the base Runner ID: replace that prefix with the flavor's `bundle_identifier`.
- [x] Add a fixture with a Share extension (existing `with_extension.pbxproj` fixtures are reused); test configs, bundle IDs and idempotency on iOS and macOS.
- [ ] (Not run: needs a real Flutter/Xcode project; do manually) Re-run the extension project from `09-release-readiness/todo_4` and build both flavors.
- [x] CHANGELOG entry.

## Acceptance

- `flutter build ios --no-codesign --flavor <f>` passes for every flavor on a project with an embedded app extension.
- Second run produces no diff.
- `make verify` passes.
