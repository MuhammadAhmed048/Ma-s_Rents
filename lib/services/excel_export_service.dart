import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:hive/hive.dart';
import '../models/landlord.dart';
import '../models/property.dart';
import '../models/tenant.dart';
import '../models/rent_invoice.dart';
import '../models/electricity_invoice.dart';
import '../database/database_service.dart';

class ExcelExportService {
  Future<String> exportToExcel() async {
    final excel = Excel.createExcel();
    
    // Create sheets
    final landlordSheet = excel['Landlords'];
    final propertySheet = excel['Properties'];
    final tenantSheet = excel['Tenants'];
    final rentInvoiceSheet = excel['Rent Invoices'];
    final electricityInvoiceSheet = excel['Electricity Invoices'];
    final paidRentInvoiceSheet = excel['Paid Rent Invoices'];
    final paidElectricityInvoiceSheet = excel['Paid Electricity Invoices'];

    // Landlords
    final landlordBox = Hive.box(DatabaseService.landlordBox);
    landlordSheet.appendRow([
      TextCellValue('id'),
      TextCellValue('fullName'),
      TextCellValue('phoneNumber'),
      TextCellValue('address'),
      TextCellValue('profilePhotoPath'),
      TextCellValue('createdDate'),
    ]);
    for (var landlordMap in landlordBox.values) {
      final landlord = Landlord.fromMap(Map<String, dynamic>.from(landlordMap as Map));
      landlordSheet.appendRow([
        TextCellValue(landlord.id),
        TextCellValue(landlord.fullName),
        TextCellValue(landlord.phoneNumber),
        TextCellValue(landlord.address),
        TextCellValue(landlord.profilePhotoPath ?? ''),
        TextCellValue(landlord.createdDate.toIso8601String()),
      ]);
    }

    // Properties
    final propertyBox = Hive.box(DatabaseService.propertyBox);
    propertySheet.appendRow([
      TextCellValue('id'),
      TextCellValue('landlordId'),
      TextCellValue('propertyName'),
      TextCellValue('propertyType'),
      TextCellValue('monthlyRent'),
      TextCellValue('advanceDeposit'),
      TextCellValue('fullAddress'),
      TextCellValue('totalRooms'),
      TextCellValue('notes'),
      TextCellValue('createdDate'),
    ]);
    for (var propertyMap in propertyBox.values) {
      final property = Property.fromMap(Map<String, dynamic>.from(propertyMap as Map));
      propertySheet.appendRow([
        TextCellValue(property.id),
        TextCellValue(property.landlordId),
        TextCellValue(property.propertyName),
        TextCellValue(property.propertyType),
        DoubleCellValue(property.monthlyRent),
        DoubleCellValue(property.advanceDeposit),
        TextCellValue(property.fullAddress),
        IntCellValue(property.totalRooms),
        TextCellValue(property.notes ?? ''),
        TextCellValue(property.createdDate.toIso8601String()),
      ]);
    }

    // Tenants
    final tenantBox = Hive.box(DatabaseService.tenantBox);
    tenantSheet.appendRow([
      TextCellValue('id'),
      TextCellValue('propertyId'),
      TextCellValue('tenantName'),
      TextCellValue('phoneNumber'),
      TextCellValue('propertyAddress'),
      TextCellValue('propertyName'),
      TextCellValue('roomNumber'),
      TextCellValue('monthlyRent'),
      TextCellValue('securityDeposit'),
      TextCellValue('joiningDate'),
      TextCellValue('notes'),
      TextCellValue('createdDate'),
    ]);
    for (var tenantMap in tenantBox.values) {
      final tenant = Tenant.fromMap(Map<String, dynamic>.from(tenantMap as Map));
      tenantSheet.appendRow([
        TextCellValue(tenant.id),
        TextCellValue(tenant.propertyId),
        TextCellValue(tenant.tenantName),
        TextCellValue(tenant.phoneNumber),
        TextCellValue(tenant.propertyAddress),
        TextCellValue(tenant.propertyName),
        TextCellValue(tenant.roomNumber),
        DoubleCellValue(tenant.monthlyRent),
        DoubleCellValue(tenant.securityDeposit),
        TextCellValue(tenant.joiningDate.toIso8601String()),
        TextCellValue(tenant.notes ?? ''),
        TextCellValue(tenant.createdDate.toIso8601String()),
      ]);
    }

    // Rent Invoices
    final rentInvoiceBox = Hive.box(DatabaseService.rentInvoiceBox);
    rentInvoiceSheet.appendRow([
      TextCellValue('id'),
      TextCellValue('invoiceNumber'),
      TextCellValue('tenantId'),
      TextCellValue('tenantName'),
      TextCellValue('propertyName'),
      TextCellValue('roomNumber'),
      TextCellValue('landlordName'),
      TextCellValue('monthlyRentAmount'),
      TextCellValue('billingMonth'),
      TextCellValue('issueDate'),
      TextCellValue('dueDate'),
      TextCellValue('isPaid'),
      TextCellValue('paidDate'),
      TextCellValue('createdDate'),
      TextCellValue('previousBalance'),
      TextCellValue('amountPaid'),
      TextCellValue('remainingBalance'),
    ]);
    paidRentInvoiceSheet.appendRow([
      TextCellValue('id'),
      TextCellValue('invoiceNumber'),
      TextCellValue('tenantId'),
      TextCellValue('tenantName'),
      TextCellValue('propertyName'),
      TextCellValue('roomNumber'),
      TextCellValue('landlordName'),
      TextCellValue('monthlyRentAmount'),
      TextCellValue('billingMonth'),
      TextCellValue('issueDate'),
      TextCellValue('dueDate'),
      TextCellValue('isPaid'),
      TextCellValue('paidDate'),
      TextCellValue('createdDate'),
      TextCellValue('previousBalance'),
      TextCellValue('amountPaid'),
      TextCellValue('remainingBalance'),
    ]);
    for (var rentInvoiceMap in rentInvoiceBox.values) {
      final invoice = RentInvoice.fromMap(Map<String, dynamic>.from(rentInvoiceMap as Map));
      final row = [
        TextCellValue(invoice.id),
        TextCellValue(invoice.invoiceNumber),
        TextCellValue(invoice.tenantId),
        TextCellValue(invoice.tenantName),
        TextCellValue(invoice.propertyName),
        TextCellValue(invoice.roomNumber),
        TextCellValue(invoice.landlordName),
        DoubleCellValue(invoice.monthlyRentAmount),
        TextCellValue(invoice.billingMonth),
        TextCellValue(invoice.issueDate.toIso8601String()),
        TextCellValue(invoice.dueDate.toIso8601String()),
        BoolCellValue(invoice.isPaid),
        TextCellValue(invoice.paidDate?.toIso8601String() ?? ''),
        TextCellValue(invoice.createdDate.toIso8601String()),
        DoubleCellValue(invoice.previousBalance),
        DoubleCellValue(invoice.amountPaid),
        DoubleCellValue(invoice.remainingBalance),
      ];
      rentInvoiceSheet.appendRow(row);
      if (invoice.isPaid) {
        paidRentInvoiceSheet.appendRow(row);
      }
    }

    // Electricity Invoices
    final electricityInvoiceBox = Hive.box(DatabaseService.electricityInvoiceBox);
    electricityInvoiceSheet.appendRow([
      TextCellValue('id'),
      TextCellValue('invoiceNumber'),
      TextCellValue('tenantId'),
      TextCellValue('tenantName'),
      TextCellValue('propertyName'),
      TextCellValue('roomNumber'),
      TextCellValue('landlordName'),
      TextCellValue('previousReading'),
      TextCellValue('currentReading'),
      TextCellValue('unitsConsumed'),
      TextCellValue('ratePerUnit'),
      TextCellValue('totalAmount'),
      TextCellValue('billingMonth'),
      TextCellValue('issueDate'),
      TextCellValue('dueDate'),
      TextCellValue('isPaid'),
      TextCellValue('paidDate'),
      TextCellValue('createdDate'),
      TextCellValue('previousBalance'),
      TextCellValue('amountPaid'),
      TextCellValue('remainingBalance'),
    ]);
    paidElectricityInvoiceSheet.appendRow([
      TextCellValue('id'),
      TextCellValue('invoiceNumber'),
      TextCellValue('tenantId'),
      TextCellValue('tenantName'),
      TextCellValue('propertyName'),
      TextCellValue('roomNumber'),
      TextCellValue('landlordName'),
      TextCellValue('previousReading'),
      TextCellValue('currentReading'),
      TextCellValue('unitsConsumed'),
      TextCellValue('ratePerUnit'),
      TextCellValue('totalAmount'),
      TextCellValue('billingMonth'),
      TextCellValue('issueDate'),
      TextCellValue('dueDate'),
      TextCellValue('isPaid'),
      TextCellValue('paidDate'),
      TextCellValue('createdDate'),
      TextCellValue('previousBalance'),
      TextCellValue('amountPaid'),
      TextCellValue('remainingBalance'),
    ]);
    for (var electricityInvoiceMap in electricityInvoiceBox.values) {
      final invoice = ElectricityInvoice.fromMap(Map<String, dynamic>.from(electricityInvoiceMap as Map));
      final row = [
        TextCellValue(invoice.id),
        TextCellValue(invoice.invoiceNumber),
        TextCellValue(invoice.tenantId),
        TextCellValue(invoice.tenantName),
        TextCellValue(invoice.propertyName),
        TextCellValue(invoice.roomNumber),
        TextCellValue(invoice.landlordName),
        DoubleCellValue(invoice.previousReading),
        DoubleCellValue(invoice.currentReading),
        DoubleCellValue(invoice.unitsConsumed),
        DoubleCellValue(invoice.ratePerUnit),
        DoubleCellValue(invoice.totalAmount),
        TextCellValue(invoice.billingMonth),
        TextCellValue(invoice.issueDate.toIso8601String()),
        TextCellValue(invoice.dueDate.toIso8601String()),
        BoolCellValue(invoice.isPaid),
        TextCellValue(invoice.paidDate?.toIso8601String() ?? ''),
        TextCellValue(invoice.createdDate.toIso8601String()),
        DoubleCellValue(invoice.previousBalance),
        DoubleCellValue(invoice.amountPaid),
        DoubleCellValue(invoice.remainingBalance),
      ];
      electricityInvoiceSheet.appendRow(row);
      if (invoice.isPaid) {
        paidElectricityInvoiceSheet.appendRow(row);
      }
    }

    // Remove default sheet
    if (excel.getDefaultSheet() != null && excel.getDefaultSheet() != 'Landlords') {
      excel.delete('Sheet1');
    }

    final bytes = excel.encode();
    final dir = await getApplicationDocumentsDirectory();
    final dateStr = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
    final filePath = '${dir.path}/ma_rents_backup_$dateStr.xlsx';
    
    final file = File(filePath);
    await file.writeAsBytes(bytes!);

    return filePath;
  }

  Future<void> shareExcel(String filePath) async {
    await Share.shareXFiles([XFile(filePath)], text: 'Ma Rents Backup');
  }
}
