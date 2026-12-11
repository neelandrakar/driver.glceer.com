import 'package:geolocator/geolocator.dart';

/// Result of asking for the driver's position: either a [position] or a
/// driver-facing [error] explaining what to fix.
class LocationResult {
  const LocationResult.ok(Position this.position) : error = null;
  const LocationResult.failed(String this.error) : position = null;

  final Position? position;
  final String? error;

  bool get ok => position != null;
}

/// Gets the phone's GPS position while the app is open (no background
/// tracking). Used when going online, every few minutes while online, and
/// when an order is delivered or returned.
class LocationService {
  /// Checks GPS is on and permission is granted (asking if needed), then
  /// returns the current position.
  Future<LocationResult> currentPosition({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(
          'Turn on location (GPS) to go online. Glceer needs it to show you orders in your area.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult.failed(
          'Allow location access to go online. Glceer needs it to show you orders in your area.',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult.failed(
          'Location is blocked for Glceer. Allow it in phone Settings > Apps > GLCEER Delivery > Permissions.',
        );
      }

      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: timeout,
          ),
        );
        return LocationResult.ok(position);
      } catch (_) {
        // No fresh fix in time (indoors, weak GPS): use the last known one.
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) return LocationResult.ok(last);
        return const LocationResult.failed(
          'Could not get your location. Move to an open area and try again.',
        );
      }
    } catch (e) {
      return LocationResult.failed('Location unavailable: $e');
    }
  }

  /// Position without asking for permission (for background refreshes and
  /// deliver/return): null if permission isn't already granted or GPS is off.
  Future<Position?> quietPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {
        return await Geolocator.getLastKnownPosition();
      }
    } catch (_) {
      return null;
    }
  }
}
