import 'package:flutter/foundation.dart';
import '../models/tenant.dart';
import '../repositories/tenant_repository.dart';

class TenantProvider extends ChangeNotifier {
  final TenantRepository _repository = TenantRepository();
  List<Tenant> _tenants = [];
  List<Tenant> _filteredTenants = [];
  String _searchQuery = '';

  List<Tenant> get tenants =>
      _searchQuery.isEmpty ? _tenants : _filteredTenants;
  int get totalTenants => _tenants.length;

  /// Loads all tenants from database.
  void loadAll() {
    _tenants = _repository.getAll();
    _applySearch();
    notifyListeners();
  }

  /// Loads tenants for a specific property.
  void loadByPropertyId(String propertyId) {
    _tenants = _repository.getByPropertyId(propertyId);
    _applySearch();
    notifyListeners();
  }

  /// Gets a tenant by ID.
  Tenant? getById(String id) {
    return _repository.getById(id);
  }

  /// Adds a new tenant.
  Future<void> addTenant(Tenant tenant) async {
    await _repository.add(tenant);
    _tenants.add(tenant);
    _applySearch();
    notifyListeners();
  }

  /// Updates an existing tenant.
  Future<void> updateTenant(Tenant tenant) async {
    await _repository.update(tenant);
    final index = _tenants.indexWhere((t) => t.id == tenant.id);
    if (index != -1) {
      _tenants[index] = tenant;
    }
    _applySearch();
    notifyListeners();
  }

  /// Deletes a tenant.
  Future<void> deleteTenant(String id) async {
    await _repository.delete(id);
    _tenants.removeWhere((t) => t.id == id);
    _applySearch();
    notifyListeners();
  }

  /// Searches tenants by name or phone number.
  void search(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredTenants = _tenants;
    } else {
      _filteredTenants = _tenants
          .where((t) =>
              t.tenantName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              t.phoneNumber.contains(_searchQuery) ||
              t.roomNumber
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }
  }

  /// Clears the search query.
  void clearSearch() {
    _searchQuery = '';
    _filteredTenants = _tenants;
    notifyListeners();
  }
}
