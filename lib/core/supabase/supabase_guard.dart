import 'package:hetta/core/errors/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs a Supabase call and turns its errors into [Failure]s.
Future<T> supabaseGuard<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on AuthRetryableFetchException catch (error) {
    throw NetworkFailure(error.message);
  } on AuthException catch (error) {
    final int? code = int.tryParse(error.statusCode ?? '');
    throw code == 400 || code == 401 || code == 403
        ? UnauthorizedFailure(error.message)
        : ServerFailure(error.message, code: code);
  } on PostgrestException catch (error) {
    throw ServerFailure(error.message, code: int.tryParse(error.code ?? ''));
  } on StorageException catch (error) {
    throw ServerFailure(error.message);
  }
}
