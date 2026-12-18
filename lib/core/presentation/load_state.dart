import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';

/// The state of a screen that loads one piece of data: loading, loaded or
/// failed. Screens with more behaviour define their own states.
sealed class LoadState<T> extends Equatable {
  const LoadState();

  @override
  List<Object?> get props => [];
}

final class Loading<T> extends LoadState<T> {
  const Loading();
}

final class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// A ViewModel that loads [T] through [_request] and exposes it as a
/// [LoadState]. Screens that only display data extend it with their request.
abstract class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit() : super(Loading<T>());

  /// Loads the data. With [silent] set, the current data stays on screen
  /// while it reloads, for pull to refresh.
  Future<void> load({bool silent = false}) async {
    if (!silent || state is! Loaded<T>) emit(Loading<T>());
    try {
      final T data = await request();
      if (!isClosed) emit(Loaded<T>(data));
    } catch (error) {
      if (!isClosed) emit(LoadFailed<T>(toFailure(error)));
    }
  }

  Future<T> request();
}
