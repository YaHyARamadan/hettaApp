import 'package:get_it/get_it.dart';
import 'package:hetta/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:hetta/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:hetta/features/chat/domain/repositories/chat_repository.dart';
import 'package:hetta/features/chat/domain/usecases/chat_usecases.dart';
import 'package:hetta/features/chat/presentation/chat/cubit/chat_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerChatFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<ChatRemoteDataSource>(
      () => ChatSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositoryImpl(getIt<ChatRemoteDataSource>()),
    )
    ..registerLazySingleton(() => WatchChatUseCase(getIt<ChatRepository>()))
    ..registerLazySingleton(
      () => SendChatMessageUseCase(getIt<ChatRepository>()),
    )
    ..registerLazySingleton(
      () => AnswerChatCardUseCase(getIt<ChatRepository>()),
    )
    ..registerFactory(
      () => ChatCubit(
        getIt<WatchChatUseCase>(),
        getIt<SendChatMessageUseCase>(),
        getIt<AnswerChatCardUseCase>(),
      ),
    );
}
