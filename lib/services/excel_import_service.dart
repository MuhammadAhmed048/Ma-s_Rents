import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/landlord.dart';
import '../models/property.dart';
import '../models/tenant.dart';
import '../models/rent_invoice.dart';
import '../models/electricity_invoice.dart';
import '../database/database_service.dart';

class ImportResult {
  int landlords;
  int properties;
  int tenants;
  int rentInvoices;
  int electricityInvoices;

  ImportResult({
    this.landlords = 0,
    this.properties = 0,
    this.tenants = 0,
    this.rentInvoices = 0,
    this.electricityInvoices = 0,
  });
}

class ExcelImportService {
  Future<String?> pickExcelFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (result != null) {
      return result.files.single.path;
    }
    return null;
  }

  dynamic _getCellValue(CellValue? cell) {
    if (cell == null) return null;
    if (cell is TextCellValue) return cell.value.text;
    if (cell is IntCellValue) return cell.value;
    if (cell is DoubleCellValue) return cell.value;
    if (cell is BoolCellValue) return cell.value;
    return null;
  }

  Future<ImportResult> importFromExcel(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final result = ImportResult();

    for (var table in excel.tables.keys) {
      if (table == 'Paid Rent Invoices' || table == 'Paid Electricity Invoices') {
        continue;
      }

      final sheet = excel.tables[table];
      if (sheet == null || sheet.maxRows == 0) continue;

      final headerRow = sheet.row(0);
      List<String> headers = [];
      for (var cell in headerRow) {
        headers.add(_getCellValue(cell?.value)?.toString() ?? '');
      }

      Box box;
      String idField = 'id';
      
      switch (table) {
        case 'Landlords':
          box = Hive.box(DatabaseService.landlordBox);
          break;
        case 'Properties':
          box = Hive.box(DatabaseService.propertyBox);
          break;
        case 'Tenants':
          box = Hive.box(DatabaseService.tenantBox);
          break;
        case 'Rent Invoices':
          box = Hive.box(DatabaseService.rentInvoiceBox);
          break;
        case 'Electricity Invoices':
          box = Hive.box(DatabaseService.electricityInvoiceBox);
          break;
        default:
          continue; // unknown sheet
      }

      int importedCount = 0;
      for (int i = 1; i < sheet.maxRows; i++) {
        final row = sheet.row(i);
        if (row.isEmpty || row.first == null) continue;

        Map<String, dynamic> rowData = {};
        for (int j = 0; j < headers.length; j++) {
          if (j < row.length) {
            rowData[headers[j]] = _getCellValue(row[j]?.value);
          }
        }

        if (rowData.containsKey(idField) && rowData[idField] != null) {
          final id = rowData[idField].toString();
          
          dynamic modelMap;
          try {
            switch (table) {
              case 'Landlords':
                final m = Landlord.fromMap(rowData);
                modelMap = m.toMap();
                break;
              case 'Properties':
                final m = Property.fromMap(rowData);
                modelMap = m.toMap();
                break;
              case 'Tenants':
                final m = Tenant.fromMap(rowData);
                modelMap = m.toMap();
                break;
              case 'Rent Invoices':
                final m = RentInvoice.fromMap(rowData);
                modelMap = m.toMap();
                break;
              case 'Electricity Invoices':
                final m = ElectricityInvoice.fromMap(rowData);
                modelMap = m.toMap();
                break;
            }
            if (modelMap != null) {
              await box.put(id, modelMap);
              importedCount++;
            }
          } catch (e) {
            // Skip invalid row
            debugPrint('Error parsing row in $table: $e');
          }
        }
      }

      switch (table) {
        case 'Landlords':
          result.landlords = importedCount;
          break;
        case 'Properties':
          result.properties = importedCount;
          break;
        case 'Tenants':
          result.tenants = importedCount;
          break;
        case 'Rent Invoices':
          result.rentInvoices = importedCount;
          break;
        case 'Electricity Invoices':
          result.electricityInvoices = importedCount;
          break;
      }
    }

    return result;
  }
}
