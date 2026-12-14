import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:material_ui/material_ui.dart';

/// The language the user picked, saved on the device. `null` follows the
/// phone (Arabic when the phone's language is not supported).
final class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._storage) : super(_read(_storage));

  final LocalStorage _storage;

  static const List<String> supported = ['ar', 'en'];

  static Locale? _read(LocalStorage storage) {
    final String? code = storage.getLocale();
    return supported.contains(code) ? Locale(code!) : null;
  }

  Future<void> choose(String languageCode) async {
    if (!supported.contains(languageCode)) return;
    if (state?.languageCode == languageCode) return;
    emit(Locale(languageCode));
    await _storage.setLocale(languageCode);
  }

  Future<void> followPhone() async {
    if (state == null) return;
    emit(null);
    await _storage.removeLocale();
  }
}
