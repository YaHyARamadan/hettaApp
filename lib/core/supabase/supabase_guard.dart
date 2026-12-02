import 'package:hetta/core/errors/exceptions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs a Supabase call and turns its errors into [AppException]s, so
/// repositories handle Supabase failures like any other backend's.
Future<T> supabaseGuard<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on AuthRetryableFetchException catch (error) {
    // Caught before AuthException, which it extends.
    throw NetworkException(error.message);
  } on AuthException catch (error) {
    final int? code = int.tryParse(error.statusCode ?? '');
    throw code == 400 || code == 401 || code == 403
        ? UnauthorizedException(error.message)
        : ServerException(error.message, code: code);
  } on PostgrestException catch (error) {
    throw ServerException(error.message, code: int.tryParse(error.code ?? ''));
  } on StorageException catch (error) {
    throw ServerException(error.message);
  }
}
