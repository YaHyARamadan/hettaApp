import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';

/// Reads the signed-in account's role and status again.
class RefreshAccountUseCase {
  const RefreshAccountUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.refreshAccount();
}
