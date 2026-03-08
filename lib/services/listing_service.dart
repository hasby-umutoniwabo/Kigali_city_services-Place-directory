import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listing_model.dart';

class ListingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'listings';

  Stream<List<ListingModel>> getAllListings() {
    return _db
        .collection(_collection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ListingModel.fromDoc).toList());
  }

  Stream<List<ListingModel>> getUserListings(String uid) {
    return _db
        .collection(_collection)
        .where('createdBy', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ListingModel.fromDoc).toList());
  }

  Future<void> createListing(ListingModel listing) async {
    await _db.collection(_collection).add(listing.toMap());
  }

  Future<void> updateListing(ListingModel listing) async {
    await _db
        .collection(_collection)
        .doc(listing.id)
        .update(listing.toMap());
  }

  Future<void> deleteListing(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}