import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';

/// ViewModel for the riders' wallet rules the admin sets.
final class WalletSettingsCubit extends LoadCubit<WalletSettings> {
  WalletSettingsCubit(this._get, this._save);

  final GetWalletSettingsUseCase _get;
  final SaveWalletSettingsUseCase _save;

  @override
  Future<Either<Failure, WalletSettings>> request() => _get();

  /// Saves [settings], then reloads. Returns the failure, if any.
  Future<Failure?> save(WalletSettings settings) async {
    final result = await _save(settings);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}
