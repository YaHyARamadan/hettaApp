import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';

abstract interface class HomeRepository {
  Future<Either<Failure, HomeContent>> getHome({required String languageCode});
}
