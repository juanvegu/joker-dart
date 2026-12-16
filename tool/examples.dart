// Analyzes and tests the example apps and runs the example scripts.
import 'dart:io';

Future<void> main() async {
  final failures = <String>[];

  Future<void> run(String command, String directory) async {
    stdout.writeln('\n\$ $command  ($directory)');
    final [executable, ...arguments] = command.split(' ');
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: directory,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );
    if (await process.exitCode != 0) failures.add('$command ($directory)');
  }

  for (final package in ['joker', 'joker_http', 'joker_dio']) {
    final directory = 'packages/$package';
    await run('dart run example/${package}_example.dart', directory);

    final examples = Directory('$directory/example').listSync();
    for (final app in examples.whereType<Directory>()) {
      if (!File('${app.path}/pubspec.yaml').existsSync()) continue;
      await run('flutter pub get', app.path);
      await run('flutter analyze --no-fatal-infos', app.path);
      await run(
        'flutter test --exclude-tags network -r failures-only',
        app.path,
      );
    }
  }

  if (failures.isNotEmpty) {
    stderr.writeln('\nFailed:\n${failures.join('\n')}');
    exitCode = 1;
  }
}
