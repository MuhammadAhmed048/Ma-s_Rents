import 'package:flutter/foundation.dart';
import '../models/property.dart';
import '../models/tenant.dart';
import '../models/rent_invoice.dart';
import '../models/electricity_invoice.dart';

class DashboardProvider extends ChangeNotifier {
  // Property & Tenant Stats
  int _totalProperties = 0;
  int _totalTenants = 0;

  // Rent Stats
  double _monthlyExpectedRent = 0;
  double _collectedRent = 0;
  double _pendingRent = 0;

  // Electricity Stats
  double _totalElectricityCharges = 0;
  double _collectedElectricity = 0;
  double _pendingElectricity = 0;

  // Combined Stats
  double _combinedTotalIncome = 0;
  double _netProfit = 0;
  double _paymentPercentage = 0;

  // Recent Transactions
  List<Map<String, dynamic>> _recentTransactions = [];

  // Getters
  int get totalProperties => _totalProperties;
  int get totalTenants => _totalTenants;
  double get monthlyExpectedRent => _monthlyExpectedRent;
  double get collectedRent => _collectedRent;
  double get pendingRent => _pendingRent;
  double get totalElectricityCharges => _totalElectricityCharges;
  double get collectedElectricity => _collectedElectricity;
  double get pendingElectricity => _pendingElectricity;
  double get combinedTotalIncome => _combinedTotalIncome;
  double get netProfit => _netProfit;
  double get paymentPercentage => _paymentPercentage;
  List<Map<String, dynamic>> get recentTransactions => _recentTransactions;

  /// Updates all dashboard statistics from provider data.
  void updateStats({
    required List<Property> properties,
    required List<Tenant> tenants,
    required List<RentInvoice> rentInvoices,
    required List<ElectricityInvoice> electricityInvoices,
  }) {
    _totalProperties = properties.length;
    _totalTenants = tenants.length;

    // Rent stats
    _monthlyExpectedRent = tenants.fold(0.0, (sum, t) => sum + t.monthlyRent);
    final paidRent = rentInvoices.where((i) => i.isPaid);
    _collectedRent = paidRent.fold(0.0, (sum, i) => sum + i.monthlyRentAmount);
    final unpaidRent = rentInvoices.where((i) => !i.isPaid);
    _pendingRent = unpaidRent.fold(0.0, (sum, i) => sum + i.monthlyRentAmount);

    // Electricity stats
    _totalElectricityCharges =
        electricityInvoices.fold(0.0, (sum, i) => sum + i.totalAmount);
    final paidElec = electricityInvoices.where((i) => i.isPaid);
    _collectedElectricity = paidElec.fold(0.0, (sum, i) => sum + i.totalAmount);
    final unpaidElec = electricityInvoices.where((i) => !i.isPaid);
    _pendingElectricity = unpaidElec.fold(0.0, (sum, i) => sum + i.totalAmount);

    // Combined stats
    _combinedTotalIncome = _collectedRent + _collectedElectricity;
    _netProfit = _combinedTotalIncome;
    final totalExpected = (_collectedRent + _pendingRent) +
        (_collectedElectricity + _pendingElectricity);
    if (totalExpected > 0) {
      _paymentPercentage =
          ((_collectedRent + _collectedElectricity) / totalExpected) * 100;
    } else {
      _paymentPercentage = 0;
    }

    // Recent transactions
    _recentTransactions = [];
    for (final invoice in rentInvoices) {
      _recentTransactions.add({
        'type': 'rent',
        'invoiceNumber': invoice.invoiceNumber,
        'tenantName': invoice.tenantName,
        'propertyName': invoice.propertyName,
        'amount': invoice.monthlyRentAmount,
        'isPaid': invoice.isPaid,
        'date': invoice.createdDate,
      });
    }
    for (final invoice in electricityInvoices) {
      _recentTransactions.add({
        'type': 'electricity',
        'invoiceNumber': invoice.invoiceNumber,
        'tenantName': invoice.tenantName,
        'propertyName': invoice.propertyName,
        'amount': invoice.totalAmount,
        'isPaid': invoice.isPaid,
        'date': invoice.createdDate,
      });
    }
    _recentTransactions.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
    if (_recentTransactions.length > 20) {
      _recentTransactions = _recentTransactions.sublist(0, 20);
    }

    notifyListeners();
  }
}
