import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/home/data/home_service.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_state.dart';

final class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeInitial());

  final HomeService _service = HomeService();

  Future<void> loadHome(String languageCode) async {
    if (state is HomeLoading) return;
    emit(const HomeLoading());
    try {
      final HomeContent content = await _service.getHome(
        languageCode: languageCode,
      );
      if (isClosed) return;
      emit(HomeLoaded(content));
    } catch (error) {
      if (isClosed) return;
      emit(HomeError(toFailure(error)));
    }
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

    try {
      final HomeContent content = await _service.getHome(
        languageCode: languageCode,
      );
      if (isClosed) return;
      emit(HomeLoaded(content));
    } catch (error) {
      if (isClosed) return;
      emit(HomeLoaded(previous, refreshFailure: toFailure(error)));
    }
  }
}
