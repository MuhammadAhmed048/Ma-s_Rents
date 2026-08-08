import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const String landlordBox = 'landlords';
  static const String propertyBox = 'properties';
  static const String tenantBox = 'tenants';
  static const String rentInvoiceBox = 'rent_invoices';
  static const String electricityInvoiceBox = 'electricity_invoices';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(landlordBox);
    await Hive.openBox(propertyBox);
    await Hive.openBox(tenantBox);
    await Hive.openBox(rentInvoiceBox);
    await Hive.openBox(electricityInvoiceBox);
  }
}
