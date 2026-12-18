import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_finance_service.dart';
import 'package:hetta/features/admin/domain/entities/wallet_settings.dart';

final class WalletSettingsCubit extends LoadCubit<WalletSettings> {
  WalletSettingsCubit();

  final AdminFinanceService _service = AdminFinanceService();

  @override
  Future<WalletSettings> request() => _service.getWalletSettings();

  Future<Failure?> save(WalletSettings settings) async {
    try {
      await _service.saveWalletSettings(settings);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}
