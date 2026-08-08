import 'package:flutter/foundation.dart';
import '../models/property.dart';
import '../repositories/property_repository.dart';

class PropertyProvider extends ChangeNotifier {
  final PropertyRepository _repository = PropertyRepository();
  List<Property> _properties = [];
  List<Property> _filteredProperties = [];
  String _searchQuery = '';

  List<Property> get properties =>
      _searchQuery.isEmpty ? _properties : _filteredProperties;
  int get totalProperties => _properties.length;

  /// Loads all properties from database.
  void loadAll() {
    _properties = _repository.getAll();
    _applySearch();
    notifyListeners();
  }

  /// Loads properties for a specific landlord.
  void loadByLandlordId(String landlordId) {
    _properties = _repository.getByLandlordId(landlordId);
    _applySearch();
    notifyListeners();
  }

  /// Gets a property by ID.
  Property? getById(String id) {
    return _repository.getById(id);
  }

  /// Adds a new property.
  Future<void> addProperty(Property property) async {
    await _repository.add(property);
    _properties.add(property);
    _applySearch();
    notifyListeners();
  }

  /// Updates an existing property.
  Future<void> updateProperty(Property property) async {
    await _repository.update(property);
    final index = _properties.indexWhere((p) => p.id == property.id);
    if (index != -1) {
      _properties[index] = property;
    }
    _applySearch();
    notifyListeners();
  }

  /// Deletes a property.
  Future<void> deleteProperty(String id) async {
    await _repository.delete(id);
    _properties.removeWhere((p) => p.id == id);
    _applySearch();
    notifyListeners();
  }

  /// Searches properties by name.
  void search(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredProperties = _properties;
    } else {
      _filteredProperties = _properties
          .where((p) =>
              p.propertyName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              p.fullAddress
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }
  }

  /// Clears the search query.
  void clearSearch() {
    _searchQuery = '';
    _filteredProperties = _properties;
    notifyListeners();
  }
}
