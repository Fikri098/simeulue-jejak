import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  const LocationService();

  Future<Position?> currentPosition() async {
    final permission = await Permission.locationWhenInUse.status;
    if (!permission.isGranted) {
      final requested = await Permission.locationWhenInUse.request();
      if (!requested.isGranted) return null;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: 10,
      ),
    );
  }
}
