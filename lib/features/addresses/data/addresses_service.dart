import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

class AddressesService {
  AddressesService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://nominatim.openstreetmap.org',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {'User-Agent': 'HettaApp/1.0 (com.hetta.app)'},
        ),
      );

  static const String _country = 'eg';
  final Dio _dio;

  Future<List<Address>> getAddresses({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('addresses')
            .select('id,type,label,street,city,is_default,lat,lng')
            .order('is_default', ascending: false)
            .order('created_at', ascending: true);
        return [
          for (final row in rows) Address.fromJson(row),
        ];
      });

  Future<Address> addAddress(NewAddress address) => supabaseGuard(() async {
    final row = await AppServices.supabase
        .from('addresses')
        .insert(address.toJson())
        .select('id,type,label,street,city,is_default,lat,lng')
        .single();
    return Address.fromJson(row);
  });

  Future<void> setDefaultAddress(String addressId) => supabaseGuard(
    () => AppServices.supabase.rpc(
      'set_default_address',
      params: {'address_id': addressId},
    ),
  );

  Future<void> deleteAddress(String addressId) => supabaseGuard(
    () => AppServices.supabase.from('addresses').delete().eq('id', addressId),
  );

  Future<GeoPoint> currentPoint() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'Location services are off.',
        LocationProblem.serviceDisabled,
      );
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    switch (permission) {
      case LocationPermission.denied:
        throw const LocationFailure(
          'Location permission was denied.',
          LocationProblem.denied,
        );
      case LocationPermission.deniedForever:
        throw const LocationFailure(
          'Location permission is blocked in settings.',
          LocationProblem.deniedForever,
        );
      case LocationPermission.whileInUse:
      case LocationPermission.always:
      case LocationPermission.unableToDetermine:
        break;
    }
    try {
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return GeoPoint(position.latitude, position.longitude);
    } on Exception catch (error) {
      throw LocationFailure(
        'Could not read the location: $error',
        LocationProblem.unavailable,
      );
    }
  }

  Future<Place> placeAt(GeoPoint point, {required String languageCode}) async {
    final Object? data = await _get('/reverse', {
      'format': 'jsonv2',
      'lat': point.latitude,
      'lon': point.longitude,
      'zoom': 18,
      'addressdetails': 1,
    }, languageCode);
    if (data is! Map || data['error'] != null) {
      throw const ServerFailure('No address found here.', code: 404);
    }
    return Place.fromNominatim(Map<String, dynamic>.from(data));
  }

  Future<List<Place>> searchPlaces(
    String query, {
    required String languageCode,
  }) async {
    final Object? data = await _get('/search', {
      'format': 'jsonv2',
      'q': query,
      'limit': 6,
      'addressdetails': 1,
      'countrycodes': _country,
    }, languageCode);
    if (data is! List) {
      throw const FormatException('Search response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map)
          Place.fromNominatim(Map<String, dynamic>.from(item)),
    ];
  }

  Future<Object?> _get(
    String path,
    Map<String, Object> query,
    String languageCode,
  ) async {
    try {
      final Response<Object?> response = await _dio.get<Object?>(
        path,
        queryParameters: query,
        options: Options(
          headers: {
            'Accept-Language': languageCode.startsWith('ar') ? 'ar' : 'en',
          },
        ),
      );
      return response.data;
    } on DioException catch (error) {
      throw switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError => NetworkFailure(
          error.message ?? error.type.name,
        ),
        _ => ServerFailure(
          error.message ?? error.type.name,
          code: error.response?.statusCode,
        ),
      };
    }
  }
}
