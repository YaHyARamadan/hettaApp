import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/merchant/data/merchant_service.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';

final class MyStoresCubit extends LoadCubit<List<MyStore>> {
  MyStoresCubit();

  final MerchantService _service = MerchantService();

  @override
  Future<List<MyStore>> request() => _service.myStores();
}
