import 'package:cloud_firestore/cloud_firestore.dart';

class ChurchModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  ChurchModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });


  /// Factory constructor to create a ChurchModel from a Firestore document
  factory ChurchModel.fromFirestore(DocumentSnapshot doc) {
    // Get the data from the document, which is a Map<String, dynamic>
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    // Extract the GeoPoint from the data
    GeoPoint location = data['location'] as GeoPoint;

    return ChurchModel(
      // The document's ID is not inside the data map, it's a property of the DocumentSnapshot
      id: doc.id, 
      name: data['name'] ?? '', // Use a default value in case the field is missing
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }
}
