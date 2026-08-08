import 'package:hive/hive.dart';
import '../models/property.dart';
import '../database/database_service.dart';

class PropertyRepository {
  Box get _box => Hive.box(DatabaseService.propertyBox);

  List<Property> getAll() {
    return _box.values
        .map((e) => Property.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Property? getById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return Property.fromMap(Map<String, dynamic>.from(data as Map));
  }

  List<Property> getByLandlordId(String landlordId) {
    return getAll()
        .where((property) => property.landlordId == landlordId)
        .toList();
  }

  Future<void> add(Property item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> update(Property item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
