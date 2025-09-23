
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'church_model.dart';

class MapRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fetches the list of churches from the Firestore database.
  Future<List<ChurchModel>> getChurches() async {
    try {
      // 1. Get a reference to the 'churches' collection.
      final collectionRef = _firestore.collection('churches');

      // 2. Execute the query to get all documents in the collection.
      final querySnapshot = await collectionRef.get();

      // 3. Check if the snapshot has any documents.
      if (querySnapshot.docs.isEmpty) {
        // If there are no churches in the database, return an empty list.
        return [];
      }

      // 4. If there are documents, map them to our ChurchModel.
      //    For each 'doc' in the list of documents, we call our factory constructor.
      final churches = querySnapshot.docs
          .map((doc) => ChurchModel.fromFirestore(doc))
          .toList();

      return churches;
    } catch (e) {
      // If there's any error (e.g., network issue, permissions wrong),
      // we log it and re-throw it so the Cubit can handle it.
      log("Error fetching churches: $e");
      throw Exception('Failed to fetch churches from the database.');
    }
  }
}