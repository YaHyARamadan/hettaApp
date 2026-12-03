/// Reads where the device is. The only place that knows about the platform
/// location service.
abstract interface class DeviceLocationDataSource {
  /// Latitude and longitude, or throws a `LocationException` when location is
  /// off or not allowed.
  Future<({double latitude, double longitude})> currentPosition();
}
