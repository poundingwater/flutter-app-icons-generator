# 3. Lock in icon image quality with golden tests
**Depends on:** None.
## Summary
Tests check sizes, alpha and file limits, not how good the pixels are. Add tests that fail when resampling, alpha handling or PNG encoding degrades quality, so "high quality icons" is a tested claim.
## Files
- lib/src/core/default_image_processor.dart
- lib/src/core/default_image_optimizer.dart
- test/core/image_processor_test.dart
- test/property/resize_test.dart
- test/core/image_quality_test.dart (new)
- test/fixtures/images/ (new: small synthetic sources)
## Steps
- [ ] Read which interpolation `DefaultImageProcessor` uses for downscaling and upscaling, and record it here.
- [ ] Create synthetic fixtures: a gradient (banding), a sharp checker (ringing), and a transparent-edge shape (dark halo).
- [ ] Tests: downscaling a transparent-edge shape leaves no dark fringe (compare edge pixel colors against the shape color), a gradient keeps monotonic values, and PNG optimization decodes to identical pixels (lossless).
- [ ] Golden files: store expected pixel hashes per output size for one fixture. Update them with `UPDATE_GOLDENS=1 dart test`, and document that in CONTRIBUTING.md.
- [ ] Record whether ICC profiles and metadata survive, and decide whether stripping them is right.
- [ ] If a test exposes a real quality problem, fix it in `default_image_processor.dart` or file a follow-up task here.
- [ ] Run `make verify`.
## Acceptance
- A change to the resampling filter or alpha handling fails a test.
- Goldens update with one documented command.
- `make verify` passes.
