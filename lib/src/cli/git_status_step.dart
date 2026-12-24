import 'dart:io';

import 'package:flutter_app_icons_generator/src/cli/pipeline_step.dart';

/// Runs `git status --porcelain` for [paths] in [directory].
///
/// Returns the output, or null when the status cannot be determined
/// (git missing, not a repository, or a non-zero exit).
typedef GitStatusRunner =
    String? Function(String directory, List<String> paths);

/// Directories that hold native project files.
const List<String> nativeDirectories = [
  'android',
  'ios',
  'macos',
  'linux',
  'windows',
  'web',
];

/// Warns when native directories have uncommitted changes.
class GitStatusStep implements PipelineStep {
  /// Creates the step; [runner] overrides the git call (for tests).
  GitStatusStep({required this.skip, GitStatusRunner? runner})
    : _runner = runner ?? _runGit;

  /// When true, the check is not performed.
  final bool skip;
  final GitStatusRunner _runner;

  @override
  Future<void> run(PipelineContext context) async {
    if (skip) return;
    final existing = nativeDirectories
        .where((d) => Directory('${context.projectRoot}/$d').existsSync())
        .toList();
    if (existing.isEmpty) return;
    final status = _runner(context.projectRoot, existing);
    // A null result means "unknown", which is not worth a warning.
    if (status == null || status.trim().isEmpty) return;
    context.logger.info(
      '⚠  Uncommitted changes in native directories. '
      'Commit or stash them so changes can be reverted '
      '(use --skip-git-check to silence this warning):',
    );
    for (final line in status.trim().split('\n')) {
      context.logger.info('   $line');
    }
    context.logger.info('');
  }

  static String? _runGit(String directory, List<String> paths) {
    try {
      final result = Process.runSync('git', [
        'status',
        '--porcelain',
        '--',
        ...paths,
      ], workingDirectory: directory);
      return result.exitCode == 0 ? result.stdout as String : null;
    } on ProcessException {
      return null;
    }
  }
}
