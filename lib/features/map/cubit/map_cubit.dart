import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/location_service.dart';
import '../data/church_model.dart';
import '../data/map_repo.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final LocationService _locationService;
  final MapRepo _mapRepo;
  final MapController mapController;

  MapCubit(this._locationService, this._mapRepo)
    : mapController = MapController(),
      super(const MapState.initial());

  Future<void> loadMapData() async {
    try {
      // 1. Start with a loading state to show the user we're working.
      emit(const MapState.loading());

      // 2. Fetch the user's current location and the list of churches concurrently.
      //    This is more efficient than doing them one after another.
      final results = await Future.wait([
        _locationService.getCurrentLocation(),
        _mapRepo.getChurches(),
      ]);

      // 3. Extract the results.
      //    Make sure to cast them to their correct types.
      final Position currentPosition = results[0] as Position;
      final churches = results[1] as List; // We'll cast the items later

      // 4. Convert the user's Position object to a LatLng object for the map.
      final userLatLng = LatLng(
        currentPosition.latitude,
        currentPosition.longitude,
      );

      // 5. If everything is successful, emit the success state with the real data.
      emit(
        MapState.success(
          currentUserLocation: userLatLng,
          churches: churches.cast(), // Ensure the list is of the correct type
          mapController: mapController,
        ),
      );

      // // 6. (Optional but good practice) After success, move the map camera to the user's location.
      // //    This is useful if the map was already built and we just got a location update.
      // mapController.move(userLatLng, 14.0);
    } catch (e) {
      // 7. If any part of the process fails (e.g., location permission denied),
      //    catch the error and emit an error state.
      emit(MapState.error(message: e.toString()));
    }
  }

  /// Sets the tapped church as the selected one in the state.
  void selectChurch(ChurchModel church) {
    // We only update the state if it's currently a success state.
    state.whenOrNull(
      success: (currentUserLocation, churches, mapController, _) {
        emit(
          MapState.success(
            currentUserLocation: currentUserLocation,
            churches: churches,
            mapController: mapController,
            selectedChurch: church,
          ),
        );
      },
    );
  }

  /// Clears the selected church from the state.
  void deselectChurch() {
    state.whenOrNull(
      success: (currentUserLocation, churches, mapController, _) {
        emit(
          MapState.success(
            currentUserLocation: currentUserLocation,
            churches: churches,
            mapController: mapController,
            selectedChurch: null,
          ),
        );
      },
    );
  }

  void moveCameraTo(LatLng location) {
    mapController.move(location, 14.0);
  }

  // It's good practice to dispose of the controller when the Cubit is closed.
  @override
  Future<void> close() {
    mapController.dispose();
    return super.close();
  }
}
