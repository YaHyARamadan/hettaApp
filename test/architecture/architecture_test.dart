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

  // The only cross-feature imports allowed. These are shared on purpose:
  // the cart and favorites are app-wide state provided above the router, the
  // catalog and offers models are the one product/category/offer shape every
  // data source maps to, and checkout reuses two small address and payment
  // widgets. Anything else must go through the domain layer or core.
  const List<String> sharedKernel = [
    'features/cart/presentation/',
    'features/favorites/presentation/',
    'features/catalog/data/models/',
    'features/catalog/data/datasources/mock_catalog.dart',
    'features/offers/data/models/',
    'features/addresses/presentation/addresses/widgets/address_type_icon.dart',
    'features/payment/presentation/payment/widgets/payment_method_list.dart',
  ];

  test('a feature imports another feature only through the shared kernel', () {
    final found = violations(files, (line, file) {
      final RegExpMatch? m = RegExp(r'features/([a-z_]+)/(data|presentation)/')
          .firstMatch(line);
      if (m == null) return false;
      if (norm(file.path).contains('features/${m.group(1)}/')) return false;
      return !sharedKernel.any(line.contains);
    });
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('every screen file stays short', () {
    final long = [
      for (final File f in files)
        if (f.path.endsWith('_screen.dart') && f.readAsLinesSync().length > 140)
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
}
