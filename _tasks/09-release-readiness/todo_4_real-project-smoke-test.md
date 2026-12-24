# 4. Real Flutter project smoke test

**Depends on:** 07-pbxproj-structural-parsing/todo_3, 09-release-readiness/todo_3

## Summary

Unit and fixture tests do not prove the output builds. Run the tool on real Flutter projects and build every flavor on every platform that is available. Do this after the pbxproj migration.

## Files

- _tasks/09-release-readiness/todo_4_real-project-smoke-test.md (results recorded here)
- scripts/smoke_test.sh (new, optional)

## Steps

- [ ] Create two projects: a fresh `flutter create` project and an older real app with multiple targets (`RunnerTests`, an extension).
- [ ] For each project run the tool with and without flavors, then run it a second time (idempotency).
- [ ] Build: `flutter build apk --flavor <f>`, `flutter build ios --no-codesign --flavor <f>`, `flutter build macos --flavor <f>`, `flutter build web`, and Linux and Windows on their hosts.
- [ ] Open the iOS and macOS projects in Xcode; check the app icon renders and schemes list each flavor.
- [ ] Record Flutter version, project, command and result in a table at the bottom of this file.
- [ ] Each failure becomes a new task file in a `_tasks/<fix-name>/` folder or a regression test.

## Acceptance

- All builds succeed, or each failure is documented with a linked task.
