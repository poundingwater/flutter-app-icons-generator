✅

# 3. Linux icon insertion when `gtk_window_set_default_size` is missing

**Depends on:** None.

## Summary

Found in `09-release-readiness/todo_4` on the astrocot app. `LinuxUpdater._ensureIconReference` inserts `gtk_window_set_icon_from_file` only after `gtk_window_set_default_size(...)`. The astrocot `linux/runner/my_application.cc` has no such call, so the tool prints `[Linux] Verification skipped: could not locate icon insertion point` and the window gets no icon. The run still reports `✓ Completed linux`.

## Files

- lib/src/platforms/linux/linux_updater.dart
- test/platforms/linux_updater_test.dart
- CHANGELOG.md

## Steps

- [x] Add a fallback anchor: insert before the first `gtk_widget_show(GTK_WIDGET(window));`, and if that is missing, after the `GtkWindow* window = ...;` declaration.
- [x] Keep the existing idempotency check (`content.contains('app_icon.png')`).
- [x] Tests for each anchor and for a second run producing no change.
- [x] CHANGELOG entry.

## Acceptance

- The astrocot-style runner gets the icon call; templates with `gtk_window_set_default_size` behave as before.
- `make verify` passes.
