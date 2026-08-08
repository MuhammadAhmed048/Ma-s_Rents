import 'package:hive/hive.dart';
import '../models/rent_invoice.dart';
import '../database/database_service.dart';

class RentInvoiceRepository {
  Box get _box => Hive.box(DatabaseService.rentInvoiceBox);

  List<RentInvoice> getAll() {
    return _box.values
        .map((e) => RentInvoice.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  RentInvoice? getById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return RentInvoice.fromMap(Map<String, dynamic>.from(data as Map));
  }

  List<RentInvoice> getByTenantId(String tenantId) {
    return getAll()
        .where((invoice) => invoice.tenantId == tenantId)
        .toList();
  }

  List<RentInvoice> getUnpaid() {
    return getAll().where((invoice) => !invoice.isPaid).toList();
  }

  List<RentInvoice> getPaid() {
    return getAll().where((invoice) => invoice.isPaid).toList();
  }

  Future<void> add(RentInvoice item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> update(RentInvoice item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
