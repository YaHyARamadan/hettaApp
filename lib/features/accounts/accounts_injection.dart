import 'package:get_it/get_it.dart';
import 'package:hetta/features/accounts/data/datasources/accounts_remote_datasource.dart';
import 'package:hetta/features/accounts/data/repositories/accounts_repository_impl.dart';
import 'package:hetta/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:hetta/features/accounts/domain/usecases/accounts_usecases.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/cubit/admin_accounts_cubit.dart';
import 'package:hetta/features/accounts/presentation/credit/cubit/credit_cubit.dart';
import 'package:hetta/features/accounts/presentation/delete_account/delete_account_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerAccountsFeature(GetIt getIt, {required SupabaseClient supabase}) {
  AccountsRepository repo() => getIt<AccountsRepository>();
  getIt
    ..registerLazySingleton<AccountsRemoteDataSource>(
      () => AccountsSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<AccountsRepository>(
      () => AccountsRepositoryImpl(getIt<AccountsRemoteDataSource>()),
    )
    ..registerLazySingleton(() => SearchAccountsUseCase(repo()))
    ..registerLazySingleton(() => SetAccountStatusUseCase(repo()))
    ..registerLazySingleton(() => DeleteAccountUseCase(repo()))
    ..registerLazySingleton(() => GrantCreditUseCase(repo()))
    ..registerLazySingleton(() => GetMyCreditUseCase(repo()))
    ..registerLazySingleton(() => DeleteMyAccountUseCase(repo()))
    ..registerFactory(() => DeleteAccountCubit(getIt<DeleteMyAccountUseCase>()))
    ..registerFactory(
      () => AdminAccountsCubit(
        getIt<SearchAccountsUseCase>(),
        getIt<SetAccountStatusUseCase>(),
        getIt<DeleteAccountUseCase>(),
        getIt<GrantCreditUseCase>(),
      ),
    )
    ..registerFactory(() => CreditCubit(getIt<GetMyCreditUseCase>()));
}
