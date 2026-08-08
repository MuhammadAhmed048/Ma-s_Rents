import 'package:hive/hive.dart';
import '../models/tenant.dart';
import '../database/database_service.dart';

class TenantRepository {
  Box get _box => Hive.box(DatabaseService.tenantBox);

  List<Tenant> getAll() {
    return _box.values
        .map((e) => Tenant.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Tenant? getById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return Tenant.fromMap(Map<String, dynamic>.from(data as Map));
  }

  List<Tenant> getByPropertyId(String propertyId) {
    return getAll()
        .where((tenant) => tenant.propertyId == propertyId)
        .toList();
  }

  Future<void> add(Tenant item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> update(Tenant item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
