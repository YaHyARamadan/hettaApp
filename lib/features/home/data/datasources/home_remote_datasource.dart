import 'package:hetta/features/home/data/models/home_content_model.dart';

/// API contract: GET /home with the `Accept-Language: ar|en` header.
/// Response: {deliveryCity, hasUnreadNotifications, categories, offers,
/// popularProducts}. The server localizes all returned text fields.
abstract interface class HomeRemoteDataSource {
  Future<HomeContentModel> getHome({required String languageCode});
}
