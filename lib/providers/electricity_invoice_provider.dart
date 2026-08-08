import 'package:flutter/foundation.dart';
import '../models/electricity_invoice.dart';
import '../repositories/electricity_invoice_repository.dart';
import '../services/invoice_service.dart';

class ElectricityInvoiceProvider extends ChangeNotifier {
  final ElectricityInvoiceRepository _repository = ElectricityInvoiceRepository();
  final InvoiceService _invoiceService = InvoiceService();
  List<ElectricityInvoice> _invoices = [];
  List<ElectricityInvoice> _filteredInvoices = [];
  String _searchQuery = '';
  String _filterStatus = 'all'; // 'all', 'paid', 'unpaid'

  List<ElectricityInvoice> get invoices =>
      (_searchQuery.isEmpty && _filterStatus == 'all')
          ? _invoices
          : _filteredInvoices;
  List<ElectricityInvoice> get allInvoices => _invoices;
  List<ElectricityInvoice> get paidInvoices =>
      _invoices.where((i) => i.isPaid).toList();
  List<ElectricityInvoice> get unpaidInvoices =>
      _invoices.where((i) => !i.isPaid).toList();

  /// Loads all electricity invoices from database.
  void loadAll() {
    _invoices = _repository.getAll();
    _invoices.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    _applyFilters();
    notifyListeners();
  }

  /// Loads invoices for a specific tenant.
  List<ElectricityInvoice> getByTenantId(String tenantId) {
    return _repository.getByTenantId(tenantId);
  }

  /// Gets invoice by ID.
  ElectricityInvoice? getById(String id) {
    return _repository.getById(id);
  }

  /// Generates the next invoice number.
  String generateInvoiceNumber() {
    return _invoiceService.generateElectricityInvoiceNumber();
  }

  /// Gets the last electricity reading for auto-populating previous reading.
  double getLastReading(String tenantId) {
    return _invoiceService.getLastElectricityReading(tenantId);
  }

  /// Adds a new electricity invoice.
  Future<void> addInvoice(ElectricityInvoice invoice) async {
    await _repository.add(invoice);
    _invoices.insert(0, invoice);
    _applyFilters();
    notifyListeners();
  }

  /// Updates an existing invoice.
  Future<void> updateInvoice(ElectricityInvoice invoice) async {
    await _repository.update(invoice);
    final index = _invoices.indexWhere((i) => i.id == invoice.id);
    if (index != -1) {
      _invoices[index] = invoice;
    }
    _applyFilters();
    notifyListeners();
  }

  /// Marks an invoice as paid.
  Future<ElectricityInvoice?> markAsPaid(String id) async {
    final invoice = _repository.getById(id);
    if (invoice != null) {
      final updated = invoice.copyWith(isPaid: true, paidDate: DateTime.now());
      await _repository.update(updated);
      final index = _invoices.indexWhere((i) => i.id == id);
      if (index != -1) {
        _invoices[index] = updated;
      }
      _applyFilters();
      notifyListeners();
      return updated;
    }
    return null;
  }

  /// Deletes an invoice.
  Future<void> deleteInvoice(String id) async {
    await _repository.delete(id);
    _invoices.removeWhere((i) => i.id == id);
    _applyFilters();
    notifyListeners();
  }

  /// Searches invoices by tenant name or invoice number.
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Filters invoices by payment status.
  void filterByStatus(String status) {
    _filterStatus = status;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    List<ElectricityInvoice> result = List.from(_invoices);

    // Apply status filter
    if (_filterStatus == 'paid') {
      result = result.where((i) => i.isPaid).toList();
    } else if (_filterStatus == 'unpaid') {
      result = result.where((i) => !i.isPaid).toList();
    }

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((i) =>
              i.tenantName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              i.invoiceNumber
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              i.propertyName
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    _filteredInvoices = result;
  }

  /// Clears search and filters.
  void clearFilters() {
    _searchQuery = '';
    _filterStatus = 'all';
    _filteredInvoices = _invoices;
    notifyListeners();
  }
}
