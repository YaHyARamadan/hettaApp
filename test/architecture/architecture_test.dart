import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Clean Architecture rules so they cannot drift back.
void main() {
  final List<File> files = Directory('lib/features')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  String norm(String path) => path.replaceAll(r'\', '/');

  Iterable<File> inLayer(String layer) =>
      files.where((f) => norm(f.path).contains('/$layer/'));

  List<String> importsOf(File file) =>
      file.readAsLinesSync().where((l) => l.startsWith('import ')).toList();

  List<String> violations(
    Iterable<File> source,
    bool Function(String importLine, File file) isForbidden,
  ) => [
    for (final File f in source)
      for (final String line in importsOf(f))
        if (isForbidden(line, f)) '${norm(f.path)}: $line',
  ];

  test('domain depends on nothing but domain, core errors and packages', () {
    final found = violations(
      inLayer('domain'),
      (line, _) =>
          line.contains('/data/') ||
          line.contains('/presentation/') ||
          line.contains('package:flutter/') ||
          line.contains('material_ui') ||
          line.contains('package:dio/') ||
          line.contains('supabase_flutter'),
    );
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('data never imports presentation', () {
    final found = violations(
      inLayer('data'),
      (line, _) => line.contains('/presentation/'),
    );
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('presentation reaches data only through domain', () {
    final found = violations(
      inLayer('presentation'),
      (line, _) => line.contains('/data/'),
    );
    expect(found, isEmpty, reason: found.join('\n'));
  });

  // A feature may use another's domain contract (entities, repositories, use
  // cases) or its public barrel file (`features/cart/cart.dart`); everything
  // two features both need lives in `lib/shared`. Reaching into another
  // feature's data or presentation folders is a violation.
  test('features reach each other only through domain, barrels or shared', () {
    final found = violations(files, (line, file) {
      final RegExpMatch? m = RegExp(r"features/([a-z_]+)/([^']+)")
          .firstMatch(line);
      if (m == null) return false;
      final String feature = m.group(1)!;
      if (norm(file.path).contains('features/$feature/')) return false;
      final String target = m.group(2)!;
      return !(target == '$feature.dart' || target.startsWith('domain/'));
    });
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('shared code never depends on a feature', () {
    final found = violations(
      Directory('lib/shared')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart')),
      (line, _) => line.contains('/features/'),
    );
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('every screen file stays short', () {
    final long = [
      for (final File f in files)
        if (f.path.endsWith('_screen.dart') && f.readAsLinesSync().length > 80)
          '${norm(f.path)}: ${f.readAsLinesSync().length} lines',
    ];
    expect(long, isEmpty, reason: long.join('\n'));
  });

  test('widgets live in their own files, none are private classes', () {
    final privateWidgets = [
      for (final File f in [
        ...files,
        ...Directory('lib/core/widgets').listSync().whereType<File>(),
      ])
        if (RegExp(
          r'^class _\w+ extends (StatelessWidget|StatefulWidget)\b',
          multiLine: true,
        ).hasMatch(f.readAsStringSync()))
          norm(f.path),
    ];
    expect(privateWidgets, isEmpty, reason: privateWidgets.join('\n'));
  });

  test('one widget per file', () {
    final crowded = [
      for (final File f in [
        ...files,
        ...Directory('lib/core/widgets').listSync().whereType<File>(),
      ])
        if (RegExp(
              r'^class \w+ extends (StatelessWidget|StatefulWidget)',
              multiLine: true,
            ).allMatches(f.readAsStringSync()).length >
            1)
          norm(f.path),
    ];
    expect(crowded, isEmpty, reason: crowded.join('\n'));
  });

  test('no mock or fake data ships in lib', () {
    final List<File> dart = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    final found = [
      for (final File f in dart)
        for (final String line in f.readAsLinesSync())
          if (RegExp(r'class \w*(Mock|Fake)\w*').hasMatch(line) ||
              (line.contains('Future<void>.delayed') &&
                  !f.path.endsWith('splash_screen.dart')))
            '${norm(f.path)}: ${line.trim()}',
    ];
    expect(found, isEmpty, reason: found.join('\n'));
  });
}
