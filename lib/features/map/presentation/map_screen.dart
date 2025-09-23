import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../cubit/map_cubit.dart';
import '../cubit/map_state.dart';
import '../data/church_model.dart';
import 'package:url_launcher/url_launcher.dart';

// class MapScreen extends StatelessWidget {
//   const MapScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Nearest Churches')),
//       // highlight-start
//       body: BlocBuilder<MapCubit, MapState>(
//         builder: (context, state) {
//           return state.when(
//             initial: () => const Center(child: Text('Initializing...')),
//             loading: () => const Center(child: CircularProgressIndicator()),
//             error: (message) => Center(child: Text('Error: $message')),
//             success: (currentUserLocation, churches, mapController, selectedChurch) {
//               return FlutterMap(
//                 mapController: mapController,
//                 // options: MapOptions(
//                 //   initialCenter:
//                 //       currentUserLocation, // Use the location from the state
//                 //   initialZoom: 14.0,
//                 // ),
//                 options: MapOptions(
//                   initialCenter: currentUserLocation,
//                   initialZoom: 14.0,
//                   // ADD THIS onMapReady CALLBACK
//                   onMapReady: () {
//                     // This code runs AFTER the map is built.
//                     context.read<MapCubit>().moveCameraTo(currentUserLocation);
//                   },
//                 ),
//                 children: [
//                   // --- 1. The Map Layer ---
//                   TileLayer(
//                     urlTemplate:
//                         'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                     userAgentPackageName:
//                         'com.example.nearest_church_app', // Replace with your app's package name
//                   ),
//                   // --- 2. The Church Markers Layer ---
//                   // highlight-start
//                   MarkerLayer(markers: _buildChurchMarkers(churches, context)),
//                   // highlight-end

//                   // --- 3. The User's Location Marker Layer ---
//                   // We can also add a marker for the user's own location for clarity
//                   MarkerLayer(
//                     markers: [
//                       Marker(
//                         point: currentUserLocation,
//                         width: 80,
//                         height: 80,
//                         child: const Icon(
//                           Icons.person_pin_circle,
//                           color: Colors.blue,
//                           size: 40,
//                         ),
//                       ),
//                       // Marker(
//                       //   point: currentUserLocation,
//                       //   width: 40, // Adjust size
//                       //   height: 40, // Adjust size
//                       //   child: Image.asset(
//                       //     'assets/images/user_marker.png',
//                       //   ),
//                       // ),
//                     ],
//                   ),
//                 ],
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   /// Helper method to build the list of markers from the church data
//   List<Marker> _buildChurchMarkers(
//     List<ChurchModel> churches,
//     BuildContext context,
//   ) {
//     return churches.map((church) {
//       return Marker(
//         // The geographical point where the marker should be
//         point: LatLng(church.latitude, church.longitude),
//         // Adjust width and height to match your icon's aspect ratio
//         width: 40,
//         height: 40,
//         // The builder is a more flexible way to create a marker widget
//         child: GestureDetector(
//           onTap: () {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(church.name),
//                 duration: const Duration(seconds: 2),
//               ),
//             );
//           },
//           // Replace the Icon with an Image.asset widget
//           child: Image.asset(
//             'assets/images/church_marker.png',
//             // Optional: add a color to the marker if it's a single-color icon
//             // color: Colors.brown,
//           ),
//         ),
//         // width: 80,
//         // height: 80,
//         // // The widget that will be displayed as the marker
//         // child: GestureDetector(
//         //   onTap: () {
//         //     // This is where we will show more details in the future
//         //     ScaffoldMessenger.of(context).showSnackBar(
//         //       SnackBar(
//         //         content: Text(church.name),
//         //         duration: const Duration(seconds: 2),
//         //       ),
//         //     );
//         //   },
//         //   child: const Icon(
//         //     Icons.location_on,
//         //     color: Colors.red,
//         //     size: 40,
//         //   ),
//         // ),
//       );
//     }).toList(); // Convert the iterable to a list
//   }
// }

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearest Churches')),
      body: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: Text('Initializing...')),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Error: $message', textAlign: TextAlign.center),
              ),
            ),
            success:
                (currentUserLocation, churches, mapController, selectedChurch) {
                  // Wrap the map and the detail panel in a Stack
                  return Stack(
                    children: [
                      FlutterMap(
                        mapController: mapController,
                        options: MapOptions(
                          initialCenter: currentUserLocation,
                          initialZoom: 14.0,
                          onMapReady: () {
                            context.read<MapCubit>().moveCameraTo(
                              currentUserLocation,
                            );
                          },
                          // When the user taps on the map, deselect any church
                          onTap: (_, __) =>
                              context.read<MapCubit>().deselectChurch(),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName:
                                'com.example.nearest_church_app',
                          ),
                          MarkerLayer(
                            markers: _buildChurchMarkers(
                              churches,
                              context,
                              selectedChurch,
                            ),
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: currentUserLocation,
                                width: 40,
                                height: 40,
                                child: Image.asset(
                                  'assets/images/user_marker.png',
                                ), // Assuming you have this
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Show the detail panel only if a church is selected
                      if (selectedChurch != null)
                        _buildChurchDetailPanel(context, selectedChurch),
                    ],
                  );
                },
          );
        },
      ),
    );
  }

  List<Marker> _buildChurchMarkers(
    List<ChurchModel> churches,
    BuildContext context,
    ChurchModel? selectedChurch,
  ) {
    return churches.map((church) {
      final isSelected = selectedChurch?.id == church.id;
      return Marker(
        point: LatLng(church.latitude, church.longitude),
        width: 50,
        height: 50,
        child: GestureDetector(
          onTap: () {
            // Call the cubit method to select this church
            context.read<MapCubit>().selectChurch(church);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Image.asset(
              'assets/images/church_marker.png',
              // Make the selected marker larger and more prominent
              color: isSelected ? Colors.blue.shade700 : null,
              width: isSelected ? 50 : 40,
              height: isSelected ? 50 : 40,
            ),
          ),
        ),
      );
    }).toList();
  }

  // This is the new widget for the detail panel
  Widget _buildChurchDetailPanel(BuildContext context, ChurchModel church) {
    return DraggableScrollableSheet(
      initialChildSize: 0.25, // Start at 25% of the screen height
      minChildSize: 0.1, // Can't be dragged lower than 10%
      maxChildSize: 0.5, // Can be dragged up to 50%
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            children: [
              // The small grey drag handle
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  church.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              // --- ADD THE NAVIGATION BUTTON HERE ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.navigation),
                  label: const Text('Navigate'),
                  onPressed: () {
                    _launchMaps(church.latitude, church.longitude, church.name);
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Helper method to launch the maps application with directions.
  Future<void> _launchMaps(double lat, double lon, String name) async {
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lon',
    );

    final Uri appleMapsUrl = Uri.parse(
      'https://maps.apple.com/?q=$name&ll=$lat,$lon',
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      // Prefer Google Maps if available (works on both platforms)
      await launchUrl(googleMapsUrl);
    } else if (await canLaunchUrl(appleMapsUrl)) {
      // Fallback to Apple Maps on iOS
      await launchUrl(appleMapsUrl);
    } else {
      throw 'Could not launch maps';
    }
  }
}
