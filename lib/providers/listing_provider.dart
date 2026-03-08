import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/listing_model.dart';
import '../services/listing_service.dart';

class ListingProvider with ChangeNotifier {
  final ListingService _service = ListingService();

  List<ListingModel> _allListings = [];
  List<ListingModel> _userListings = [];
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _loading = false;
  String? _error;

  StreamSubscription? _allSub;
  StreamSubscription? _userSub;

  List<ListingModel> get allListings => _allListings;
  List<ListingModel> get userListings => _userListings;
  bool get loading => _loading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  List<ListingModel> get filteredListings {
    return _allListings.where((l) {
      final matchesSearch = _searchQuery.isEmpty ||
          l.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          l.address.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory.isEmpty || l.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void subscribeToAllListings() {
    _allSub?.cancel();
    _allSub = _service.getAllListings().listen(
      (listings) {
        _allListings = listings;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  void subscribeToUserListings(String uid) {
    _userSub?.cancel();
    _userSub = _service.getUserListings(uid).listen(
      (listings) {
        _userListings = listings;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  void cancelSubscriptions() {
    _allSub?.cancel();
    _userSub?.cancel();
  }

  Future<bool> createListing(ListingModel listing) async {
    _setLoading(true);
    try {
      await _service.createListing(listing);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateListing(ListingModel listing) async {
    _setLoading(true);
    try {
      await _service.updateListing(listing);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteListing(String id) async {
    try {
      await _service.deleteListing(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category == _selectedCategory ? '' : category;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}