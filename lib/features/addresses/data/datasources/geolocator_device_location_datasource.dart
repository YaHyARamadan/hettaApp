import 'package:geolocator/geolocator.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/addresses/data/datasources/device_location_datasource.dart';

/// The real device location, through the geolocator plugin. Asks for the
/// permission the first time.
final class GeolocatorDeviceLocationDataSource
    implements DeviceLocationDataSource {
  const GeolocatorDeviceLocationDataSource();

  @override
  Future<({double latitude, double longitude})> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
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
        throw const LocationException(
          'Location permission was denied.',
          LocationProblem.denied,
        );
      case LocationPermission.deniedForever:
        throw const LocationException(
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
      return (latitude: position.latitude, longitude: position.longitude);
    } on Exception catch (error) {
      throw LocationException(
        'Could not read the location: $error',
        LocationProblem.unavailable,
      );
    }
  }
}
