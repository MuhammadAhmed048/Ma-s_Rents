import 'package:hive/hive.dart';
import '../database/database_service.dart';
import '../models/electricity_invoice.dart';

class InvoiceService {
  /// Generates the next rent invoice number in format #RNT-00001.
  String generateRentInvoiceNumber() {
    final box = Hive.box(DatabaseService.rentInvoiceBox);
    final count = box.length + 1;
    return '#RNT-${count.toString().padLeft(5, '0')}';
  }

  /// Generates the next electricity invoice number in format #ELE-00001.
  String generateElectricityInvoiceNumber() {
    final box = Hive.box(DatabaseService.electricityInvoiceBox);
    final count = box.length + 1;
    return '#ELE-${count.toString().padLeft(5, '0')}';
  }

  /// Gets the last electricity currentReading for a tenant to auto-populate previous reading.
  double getLastElectricityReading(String tenantId) {
    final box = Hive.box(DatabaseService.electricityInvoiceBox);
    final invoices = box.values
        .map((e) =>
            ElectricityInvoice.fromMap(Map<String, dynamic>.from(e as Map)))
        .where((invoice) => invoice.tenantId == tenantId)
        .toList();

    if (invoices.isEmpty) return 0.0;

    invoices.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    return invoices.first.currentReading;
  }
}
