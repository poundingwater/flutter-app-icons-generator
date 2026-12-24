# 6. Release 1.0.0

**Depends on:** 08-docs/todo_1, 09-release-readiness/todo_1, 09-release-readiness/todo_2, 09-release-readiness/todo_3, 09-release-readiness/todo_4, 09-release-readiness/todo_5

## Summary

Cut the first stable release. Publishing to pub.dev is permanent (versions can be retracted but not deleted), so every gate must be green first. The publish itself is a user decision and is not done by an agent.

## Files

- pubspec.yaml
- CHANGELOG.md
- .github/workflows/publish.yml (new)

## Steps

- [ ] Gate check: `make verify`, `make publish-dry-run`, pana score, smoke test results all green. Paste the evidence here.
- [ ] Set `version: 1.0.0` and move the changelog entries under `## [1.0.0] - <date>`.
- [ ] Add `.github/workflows/publish.yml` using pub.dev automated publishing (GitHub OIDC, triggered by a `v*` tag); enable it in the pub.dev package admin page. See https://dart.dev/tools/pub/automated-publishing.
- [ ] Tag `v1.0.0`; the user pushes the tag.
- [ ] After publishing: install from pub.dev on a clean machine and run the README quick start.
- [ ] Open a tracking issue for post-1.0 work (pbxproj parser follow-ups, new platforms).

## Acceptance

- The package page shows 1.0.0 with a full pana score.
- The README quick start works against the published package.
