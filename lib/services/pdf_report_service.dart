import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/rent_invoice.dart';
import '../models/electricity_invoice.dart';
import '../utils/formatters.dart';

class PdfReportService {
  static Future<File> generateTransactionsReport({
    required DateTime startDate,
    required DateTime endDate,
    required List<RentInvoice> rentInvoices,
    required List<ElectricityInvoice> electricityInvoices,
  }) async {
    // 1. Filter data based on date range (inclusive)
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    final filteredRent = rentInvoices.where((inv) {
      return inv.issueDate.isAfter(start.subtract(const Duration(seconds: 1))) &&
          inv.issueDate.isBefore(end.add(const Duration(seconds: 1)));
    }).toList();

    final filteredElectric = electricityInvoices.where((inv) {
      return inv.issueDate.isAfter(start.subtract(const Duration(seconds: 1))) &&
          inv.issueDate.isBefore(end.add(const Duration(seconds: 1)));
    }).toList();

    if (filteredRent.isEmpty && filteredElectric.isEmpty) {
      throw Exception('No transactions found for the selected period.');
    }

    // Combine and sort by date descending
    final List<Map<String, dynamic>> allTransactions = [];

    double totalRentAmount = 0;
    double totalElectricAmount = 0;

    for (var r in filteredRent) {
      totalRentAmount += r.monthlyRentAmount;
      allTransactions.add({
        'id': r.invoiceNumber,
        'tenantName': r.tenantName,
        'property': '${r.propertyName} - ${r.roomNumber}',
        'type': 'Rent',
        'amount': r.monthlyRentAmount,
        'isPaid': r.isPaid,
        'date': r.issueDate,
      });
    }

    for (var e in filteredElectric) {
      totalElectricAmount += e.totalAmount;
      allTransactions.add({
        'id': e.invoiceNumber,
        'tenantName': e.tenantName,
        'property': '${e.propertyName} - ${e.roomNumber}',
        'type': 'Electricity',
        'amount': e.totalAmount,
        'isPaid': e.isPaid,
        'date': e.issueDate,
      });
    }

    // Sort descending by date
    allTransactions.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

    // 2. Generate PDF
    final pdf = pw.Document();

    pw.ImageProvider? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/images/logo.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (e) {
      // Ignore if logo fails to load
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(logoImage, startDate, endDate),
            pw.SizedBox(height: 20),
            _buildSummary(
              filteredRent.length,
              filteredElectric.length,
              totalRentAmount,
              totalElectricAmount,
            ),
            pw.SizedBox(height: 20),
            _buildTable(allTransactions),
          ];
        },
      ),
    );

    // 3. Save PDF
    final outputDir = await getApplicationDocumentsDirectory();
    final fileName = 'Transactions_Report_${const Uuid().v4().substring(0, 8)}.pdf';
    final file = File('${outputDir.path}/$fileName');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  static pw.Widget _buildHeader(
      pw.ImageProvider? logoImage, DateTime startDate, DateTime endDate) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Ma Rents",
              style: pw.TextStyle(
                fontSize: 28,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor.fromInt(0xFF00C853),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              'Transactions Report',
              style: pw.TextStyle(
                fontSize: 18,
                color: const PdfColor.fromInt(0xFF1A237E),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              'Generated: ${DateFormat('MMM dd, yyyy - hh:mm a').format(DateTime.now())}',
              style: const pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey700,
              ),
            ),
            pw.Text(
              'Period: ${DateFormat('MMM dd, yyyy').format(startDate)} to ${DateFormat('MMM dd, yyyy').format(endDate)}',
              style: const pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
        if (logoImage != null)
          pw.Container(
            height: 80,
            width: 80,
            child: pw.Image(logoImage),
          ),
      ],
    );
  }

  static pw.Widget _buildSummary(
    int rentCount,
    int electricCount,
    double rentAmount,
    double electricAmount,
  ) {
    final totalCount = rentCount + electricCount;
    final totalAmount = rentAmount + electricAmount;

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFF5F7FA),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFE0E0E0)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Total Transactions', '$totalCount'),
          _buildSummaryItem('Rent Transactions', '$rentCount'),
          _buildSummaryItem('Electric Transactions', '$electricCount'),
          _buildSummaryItem('Total Amount', Formatters.formatCurrency(totalAmount)),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor.fromInt(0xFF1A237E),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTable(List<Map<String, dynamic>> transactions) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColor.fromInt(0xFF1A237E),
      ),
      cellStyle: const pw.TextStyle(
        fontSize: 9,
      ),
      cellAlignment: pw.Alignment.centerLeft,
      columnWidths: {
        0: const pw.FlexColumnWidth(1.5), 
        1: const pw.FlexColumnWidth(2), 
        2: const pw.FlexColumnWidth(2), 
        3: const pw.FlexColumnWidth(1.2), 
        4: const pw.FlexColumnWidth(1.5), 
        5: const pw.FlexColumnWidth(1.2), 
        6: const pw.FlexColumnWidth(1.5), 
      },
      headers: [
        'Invoice No',
        'Tenant',
        'Property',
        'Type',
        'Amount',
        'Status',
        'Date'
      ],
      data: transactions.map((t) {
        return [
          t['id'],
          t['tenantName'],
          t['property'],
          t['type'],
          Formatters.formatCurrency(t['amount']),
          t['isPaid'] ? 'Paid' : 'Pending',
          DateFormat('MMM dd, yyyy').format(t['date'] as DateTime),
        ];
      }).toList(),
    );
  }
}
