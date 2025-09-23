import 'package:flutter_map/flutter_map.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:latlong2/latlong.dart';

import '../data/church_model.dart';

part 'map_state.freezed.dart';

@freezed
class MapState with _$MapState {
  const factory MapState.initial() = _Initial;
  const factory MapState.loading() = _Loading;
  const factory MapState.success({
    required LatLng currentUserLocation,
    required List<ChurchModel> churches,
    required MapController mapController,
    ChurchModel? selectedChurch, // Can be null if no church is selected
  }) = _Success;
  const factory MapState.error({required String message}) = _Error;
}