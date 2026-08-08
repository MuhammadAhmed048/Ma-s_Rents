import 'package:hive/hive.dart';
import '../models/landlord.dart';
import '../database/database_service.dart';

class LandlordRepository {
  Box get _box => Hive.box(DatabaseService.landlordBox);

  List<Landlord> getAll() {
    return _box.values
        .map((e) => Landlord.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Landlord? getById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return Landlord.fromMap(Map<String, dynamic>.from(data as Map));
  }

  /// Gets the first (and typically only) landlord.
  Landlord? getFirst() {
    if (_box.isEmpty) return null;
    return Landlord.fromMap(
        Map<String, dynamic>.from(_box.values.first as Map));
  }

  Future<void> add(Landlord item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> update(Landlord item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
