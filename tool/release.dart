// Release helpers used by the GitHub workflows. Only needs the Dart SDK.
//
//   dart tool/release.dart check         Validates versions and changelogs
//   dart tool/release.dart plan          Lists the packages to be released
//   dart tool/release.dart notes <name>  Prints the changelog of a version
import 'dart:io';

/// In publishing order: the companions depend on joker.
const packages = ['joker', 'joker_http', 'joker_dio'];

void main(List<String> arguments) {
  switch (arguments) {
    case ['check']:
      check();
    case ['plan']:
      for (final name in packages) {
        final version = versionOf(name);
        stdout.writeln('$name $version ${tagOf(name, version)}');
      }
    case ['notes', final name] when packages.contains(name):
      stdout.writeln(notesOf(name, versionOf(name)));
    default:
      stderr.writeln('Usage: dart tool/release.dart check|plan|notes <name>');
      exitCode = 64;
  }
}

void check() {
  final errors = <String>[];

  final versions = {for (final name in packages) name: versionOf(name)};
  if (versions.values.toSet().length > 1) {
    errors.add('All packages must have the same version: $versions.');
  }

  for (final name in packages) {
    final version = versionOf(name);
    final tag = tagOf(name, version);

    if (tagExists(tag)) {
      if (changedSince(tag, name)) {
        errors.add('$name changed since $tag: increase its version.');
      } else {
        stdout.writeln('$name $version is already released.');
      }
      continue;
    }

    if (version.contains('+')) {
      errors.add('$name $version: build suffixes (+1) are not supported.');
    }
    if (notesOf(name, version).isEmpty) {
      errors.add('$name: CHANGELOG.md has no notes for "## $version".');
    }
    stdout.writeln('$name $version will be released as $tag.');
  }

  for (final error in errors) {
    // GitHub shows these lines as annotations.
    stdout.writeln('::error::$error');
  }
  if (errors.isNotEmpty) exitCode = 1;
}

String tagOf(String name, String version) => '$name-v$version';

String versionOf(String name) => RegExp(
  r'^version:\s*(\S+)',
  multiLine: true,
).firstMatch(File('packages/$name/pubspec.yaml').readAsStringSync())!.group(1)!;

/// The content of the `## version` section of the changelog
String notesOf(String name, String version) =>
    File('packages/$name/CHANGELOG.md')
        .readAsLinesSync()
        .skipWhile((line) => line.trim() != '## $version')
        .skip(1)
        .takeWhile((line) => !line.startsWith('## '))
        .join('\n')
        .trim();

bool tagExists(String tag) =>
    git(['rev-parse', '--verify', '--quiet', 'refs/tags/$tag']) == 0;

bool changedSince(String tag, String name) =>
    git([
      'diff',
      '--quiet',
      tag,
      '--',
      'packages/$name/lib',
      'packages/$name/pubspec.yaml',
    ]) !=
    0;

int git(List<String> arguments) => Process.runSync('git', arguments).exitCode;
