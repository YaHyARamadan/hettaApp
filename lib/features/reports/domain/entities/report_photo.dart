import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A screenshot the customer attaches to a report, ready to upload.
final class ReportPhoto extends Equatable {
  const ReportPhoto({required this.bytes, required this.extension});

  final Uint8List bytes;

  /// jpg, png or webp.
  final String extension;

  @override
  List<Object?> get props => [bytes, extension];
}
