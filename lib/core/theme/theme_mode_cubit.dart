import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:material_ui/material_ui.dart';

/// The look the user chose: follow the phone, always light or always dark.
/// Saved on the device, so the app opens in it next time.
final class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit(this._storage)
    : super(
        ThemeMode.values.asNameMap()[_storage.getThemeMode()] ??
            ThemeMode.system,
      );

  final LocalStorage _storage;

  Future<void> choose(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await _storage.setThemeMode(mode.name);
  }
}
