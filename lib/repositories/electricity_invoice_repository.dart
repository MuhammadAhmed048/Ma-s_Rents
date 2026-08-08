import 'package:hive/hive.dart';
import '../models/electricity_invoice.dart';
import '../database/database_service.dart';

class ElectricityInvoiceRepository {
  Box get _box => Hive.box(DatabaseService.electricityInvoiceBox);

  List<ElectricityInvoice> getAll() {
    return _box.values
        .map((e) =>
            ElectricityInvoice.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  ElectricityInvoice? getById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return ElectricityInvoice.fromMap(Map<String, dynamic>.from(data as Map));
  }

  List<ElectricityInvoice> getByTenantId(String tenantId) {
    return getAll()
        .where((invoice) => invoice.tenantId == tenantId)
        .toList();
  }

  /// Gets the last electricity invoice for a tenant (for auto previous reading).
  ElectricityInvoice? getLastByTenantId(String tenantId) {
    final invoices = getByTenantId(tenantId);
    if (invoices.isEmpty) return null;
    invoices.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    return invoices.first;
  }

  List<ElectricityInvoice> getUnpaid() {
    return getAll().where((invoice) => !invoice.isPaid).toList();
  }

  List<ElectricityInvoice> getPaid() {
    return getAll().where((invoice) => invoice.isPaid).toList();
  }

  Future<void> add(ElectricityInvoice item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> update(ElectricityInvoice item) async {
    await _box.put(item.id, item.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
