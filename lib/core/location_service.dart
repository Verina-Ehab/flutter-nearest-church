import 'package:geolocator/geolocator.dart';

// class LocationService {
//   // We will implement the logic to get the user's location here.
//   // For example:
//   Future<Position> getCurrentLocation() async {
//     // Permission handling and location fetching logic will go here
//     // For now, we'll just throw an error as a placeholder.
//     throw UnimplementedError("Location logic not implemented yet.");
//   }
// }

class LocationService {
  /// Determines the current position of the device.
  ///
  /// When the location services are not enabled or permissions
  /// are denied the `Future` will return an error.
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // --- 1. Test if location services are enabled on the device ---
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled, don't continue.
      // We'll ask the user to enable them.
      return Future.error('Location services are disabled.');
    }

    // --- 2. Check current permission status ---
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Permissions are denied, so we ask the user for permission.
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied again after asking.
        return Future.error('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever. We can't ask again.
      // We should show a message to the user explaining how to enable it in settings.
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    // --- 3. When we reach here, permissions are granted ---
    // Now we can get the device's position.
    // We set a high accuracy for our map application.
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}





// Explanation of the Code
// Geolocator.isLocationServiceEnabled()
// This is the first and most important check. It checks if the user has GPS turned on in their phone's settings (the quick settings toggle).
// If it's off, we can't do anything. We return an error with a message that we can later show to the user (e.g., in a pop-up dialog).
// Geolocator.checkPermission()
// This checks what permission status our app currently has. There are several possibilities:
// denied: The user hasn't been asked yet, or they denied it once.
// deniedForever: The user checked "Don't ask again" when denying the permission.
// whileInUse / always: The user has granted permission.
// unableToDetermine: The device is in a state where it can't check (rare).
// Geolocator.requestPermission()
// If the permission is denied, this is the line that actually shows the permission pop-up to the user ("Allow App to access this device's location?").
// We then check the result of this request. If the user denies it again, we return another error.
// Handling deniedForever
// This is a critical case. If the user has permanently denied permissions, we cannot show the pop-up again. The only way for them to grant permission is to go into the phone's settings manually.
// Our error message reflects this, and in a full app, we would show a button that opens the app settings for the user.
// Geolocator.getCurrentPosition()
// This is the "success" case. Once we've passed all the checks, this function is called.
// It communicates with the device's GPS hardware to get the latitude and longitude.
// desiredAccuracy: LocationAccuracy.high tells the phone to use the GPS for the most precise reading possible, which is exactly what we need for a map.
// How this fits into our Architecture
// The MapCubit will be the one to call locationService.getCurrentLocation().
// The MapCubit will use a try-catch block to handle the potential errors that this service can return.
// If it's a success, the MapCubit will get the Position object and emit a MapState.success.
// If it's a failure (an error is thrown), the MapCubit will catch the error and emit a MapState.error with the corresponding message.