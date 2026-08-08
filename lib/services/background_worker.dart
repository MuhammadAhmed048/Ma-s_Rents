import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'notification_service.dart';
import '../database/database_service.dart';
import '../models/tenant.dart';
import '../models/rent_invoice.dart';
import '../models/electricity_invoice.dart';

@pragma('vm:entry-point')
void checkAndSendReminders() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final now = DateTime.now();
  
  // Requirement: "Starting Date: Every month on the 1st day. Reminder Frequency: Every 3 hours."
  // And "Stop reminders until next month." 
  // If the user hasn't generated them by day 2 or day 3, they should still get reminders.
  // The alarms are scheduled strictly at 08:00, 11:00, 14:00, 17:00, 20:00, 23:00.

  // Initialize Hive for background execution
  final appDir = await getApplicationDocumentsDirectory();
  Hive.init(appDir.path);
  
  // Open boxes
  final tenantBox = await Hive.openBox(DatabaseService.tenantBox);
  final rentBox = await Hive.openBox(DatabaseService.rentInvoiceBox);
  final electricityBox = await Hive.openBox(DatabaseService.electricityInvoiceBox);
  
  // Get all active tenants
  final allTenantsData = tenantBox.values;
  final activeTenants = allTenantsData
      .map((e) => Tenant.fromMap(Map<String, dynamic>.from(e as Map)))
      .toList();

  if (activeTenants.isEmpty) return; // Nobody to remind

  // Get current billing month string e.g. "June 2026"
  final currentBillingMonth = DateFormat('MMMM yyyy').format(now);

  // Get all rent invoices for current month
  final rentData = rentBox.values;
  final rentInvoices = rentData
      .map((e) => RentInvoice.fromMap(Map<String, dynamic>.from(e as Map)))
      .where((inv) => inv.billingMonth == currentBillingMonth)
      .toList();

  // Get all electricity invoices for current month
  final elecData = electricityBox.values;
  final electricityInvoices = elecData
      .map((e) => ElectricityInvoice.fromMap(Map<String, dynamic>.from(e as Map)))
      .where((inv) => inv.billingMonth == currentBillingMonth)
      .toList();

  final notifService = NotificationService();
  await notifService.init();

  int notificationIdCounter = 1000;

  for (final tenant in activeTenants) {
    // Check if rent invoice exists for this tenant
    final hasRent = rentInvoices.any((inv) => inv.tenantId == tenant.id);
    if (!hasRent) {
      await notifService.showNotification(
        id: notificationIdCounter++,
        title: 'Rent Invoice Reminder',
        body: 'You have not generated ${tenant.tenantName}\'s Rent Invoice for $currentBillingMonth. Please generate it.',
        payload: 'rent_${tenant.id}',
        groupKey: 'rent_reminders',
      );
    }

    // Check if electricity invoice exists for this tenant
    final hasElec = electricityInvoices.any((inv) => inv.tenantId == tenant.id);
    if (!hasElec) {
      await notifService.showNotification(
        id: notificationIdCounter++,
        title: 'Electricity Invoice Reminder',
        body: 'You have not generated ${tenant.tenantName}\'s Electricity Invoice for $currentBillingMonth. Please generate it.',
        payload: 'electricity_${tenant.id}',
        groupKey: 'electricity_reminders',
      );
    }
  }
}
