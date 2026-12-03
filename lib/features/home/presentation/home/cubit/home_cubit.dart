import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';

final class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getHomeUseCase) : super(const HomeInitial());

  final GetHomeUseCase _getHomeUseCase;

  Future<void> loadHome(String languageCode) async {
    if (state is HomeLoading) return;
    emit(const HomeLoading());
    final result = await _getHomeUseCase(languageCode: languageCode);
    // The screen may have been left while the request ran.
    if (isClosed) return;
    result.fold(
      (failure) => emit(HomeError(failure)),
      (content) => emit(HomeLoaded(content)),
    );
  }

  Future<void> refresh(String languageCode) async {
    if (state is HomeLoading) return;
    final HomeContent? previous = switch (state) {
      HomeLoaded(:final content) => content,
      _ => null,
    };

    if (previous == null) {
      await loadHome(languageCode);
      return;
    }

    final result = await _getHomeUseCase(languageCode: languageCode);
    // The screen may have been left while the request ran.
    if (isClosed) return;
    result.fold(
      (failure) => emit(HomeLoaded(previous, refreshFailure: failure)),
      (content) => emit(HomeLoaded(content)),
    );
  }
}
