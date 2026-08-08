import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/tenant.dart';
import '../../models/electricity_invoice.dart';
import '../../providers/electricity_invoice_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/blue_button.dart';
import '../../widgets/landlord_avatar.dart';
import 'electricity_bill_preview_screen.dart';
import '../../services/electricity_ledger_service.dart';

class GenerateElectricityInvoiceScreen extends StatefulWidget {
  final Tenant? tenant;
  final ElectricityInvoice? existingInvoice;

  const GenerateElectricityInvoiceScreen({
    super.key,
    this.tenant,
    this.existingInvoice,
  }) : assert(tenant != null || existingInvoice != null);

  @override
  State<GenerateElectricityInvoiceScreen> createState() =>
      _GenerateElectricityInvoiceScreenState();
}

class _GenerateElectricityInvoiceScreenState
    extends State<GenerateElectricityInvoiceScreen> {
  final _previousController = TextEditingController(text: '0.00');
  final _currentController = TextEditingController(text: '0.00');
  final _rateController = TextEditingController(text: '0.00');
  final _amountPaidController = TextEditingController(text: '0.00');
  bool _isLoading = false;
  bool _isPreviousReadOnly = false;
  double _estimatedAmount = 0.0;
  ElectricityAccountSummary? _accountSummary;

  void _calculateEstimate() {
    final prev = double.tryParse(_previousController.text.trim()) ?? 0;
    final curr = double.tryParse(_currentController.text.trim()) ?? 0;
    final rate = double.tryParse(_rateController.text.trim()) ?? 0;
    setState(() {
      if (curr >= prev && rate > 0) {
        _estimatedAmount = (curr - prev) * rate;
      } else {
        _estimatedAmount = 0.0;
      }
      _updateLedgerSummary();
    });
  }

  void _updateLedgerSummary() {
    final tenantId = widget.tenant?.id ?? widget.existingInvoice?.tenantId;
    if (tenantId == null) return;

    final provider = context.read<ElectricityInvoiceProvider>();
    List<ElectricityInvoice> tenantInvoices = provider.getByTenantId(tenantId);

    // If editing existing invoice, exclude it from ledger computation
    if (widget.existingInvoice != null) {
      tenantInvoices = tenantInvoices.where((i) => i.id != widget.existingInvoice!.id).toList();
    }

    final ledgerService = ElectricityLedgerService();
    final summary = ledgerService.computeAccountSummary(
      invoices: tenantInvoices,
      currentBillAmount: _estimatedAmount,
    );

    _accountSummary = summary;

    // Auto-update amount paid field if user hasn't typed a custom amount
    if (widget.existingInvoice != null) {
      _amountPaidController.text = widget.existingInvoice!.amountPaid.toStringAsFixed(2);
    } else if (_amountPaidController.text == '0.00' || _amountPaidController.text.isEmpty) {
      _amountPaidController.text = summary.totalPayable.toStringAsFixed(2);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingInvoice != null) {
      _previousController.text = widget.existingInvoice!.previousReading.toStringAsFixed(2);
      _currentController.text = widget.existingInvoice!.currentReading.toStringAsFixed(2);
      _rateController.text = widget.existingInvoice!.ratePerUnit.toStringAsFixed(2);
      _amountPaidController.text = widget.existingInvoice!.amountPaid.toStringAsFixed(2);
      _isPreviousReadOnly = false;
    } else {
      _loadPreviousReading();
    }
    _previousController.addListener(_calculateEstimate);
    _currentController.addListener(_calculateEstimate);
    _rateController.addListener(_calculateEstimate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateLedgerSummary();
  }

  Future<void> _loadPreviousReading() async {
    if (widget.tenant == null) return;
    final provider = context.read<ElectricityInvoiceProvider>();
    provider.loadAll();
    final lastReading = provider.getLastReading(widget.tenant!.id);

    if (lastReading > 0 && mounted) {
      setState(() {
        _previousController.text = lastReading.toStringAsFixed(2);
        _isPreviousReadOnly = true;
      });
    }
  }

  @override
  void dispose() {
    _previousController.dispose();
    _currentController.dispose();
    _rateController.dispose();
    _amountPaidController.dispose();
    super.dispose();
  }

  Future<void> _generateInvoice() async {
    final previousReading =
        double.tryParse(_previousController.text.trim()) ?? 0;
    final currentReading =
        double.tryParse(_currentController.text.trim()) ?? 0;
    final ratePerUnit = double.tryParse(_rateController.text.trim()) ?? 0;

    if (currentReading < previousReading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Current reading must be greater than previous reading'),
        ),
      );
      return;
    }

    if (ratePerUnit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid rate per unit')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final unitsConsumed = currentReading - previousReading;
    final totalAmount = _estimatedAmount;

    final amountPaid = double.tryParse(_amountPaidController.text.trim()) ?? totalAmount;
    final previousBalance = _accountSummary?.netBalance ?? 0.0;
    final remainingBalance = previousBalance + totalAmount - amountPaid;

    final landlord = context.read<LandlordProvider>().landlord;
    final now = DateTime.now();
    final invoiceNumber = widget.existingInvoice?.invoiceNumber ?? context.read<ElectricityInvoiceProvider>().generateInvoiceNumber();

    final invoice = ElectricityInvoice(
      id: widget.existingInvoice?.id ?? const Uuid().v4(),
      tenantId: widget.existingInvoice?.tenantId ?? widget.tenant!.id,
      invoiceNumber: invoiceNumber,
      tenantName: widget.existingInvoice?.tenantName ?? widget.tenant!.tenantName,
      propertyName: widget.existingInvoice?.propertyName ?? widget.tenant!.propertyName,
      roomNumber: widget.existingInvoice?.roomNumber ?? widget.tenant!.roomNumber,
      landlordName: landlord?.fullName ?? 'Landlord',
      previousReading: previousReading,
      currentReading: currentReading,
      unitsConsumed: unitsConsumed,
      ratePerUnit: ratePerUnit,
      totalAmount: totalAmount,
      billingMonth: widget.existingInvoice?.billingMonth ?? DateFormat('MMMM yyyy').format(now),
      issueDate: widget.existingInvoice?.issueDate ?? now,
      dueDate: widget.existingInvoice?.dueDate ?? DateTime(now.year, now.month + 1, 0),
      isPaid: widget.existingInvoice?.isPaid ?? false,
      paidDate: widget.existingInvoice?.paidDate,
      createdDate: widget.existingInvoice?.createdDate ?? now,
      previousBalance: previousBalance,
      amountPaid: amountPaid,
      remainingBalance: remainingBalance,
    );

    if (widget.existingInvoice != null) {
      await context.read<ElectricityInvoiceProvider>().updateInvoice(invoice);
    } else {
      await context.read<ElectricityInvoiceProvider>().addInvoice(invoice);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ElectricityBillPreviewScreen(invoice: invoice),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A237E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existingInvoice != null ? 'Edit Electricity Bill' : 'Generate Electricity In...',
          style: const TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: LandlordAvatar(radius: 18),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lightning icon
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7B1FA2).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.electric_bolt,
                    color: Color(0xFF7B1FA2),
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Center(
                child: Text(
                  widget.existingInvoice != null ? 'Edit Bill' : 'New Electricity Bill',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  widget.existingInvoice != null 
                      ? 'Update the meter readings for this invoice.' 
                      : "Enter the meter readings to calculate the tenant's current utility usage.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Account Summary Card
              if (_accountSummary != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ACCOUNT SUMMARY',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_accountSummary!.previousOutstandingBalance > 0)
                        _buildSummaryRow(
                          'Previous Outstanding',
                          'Rs ${_accountSummary!.previousOutstandingBalance.toStringAsFixed(2)}',
                          color: Colors.red.shade700,
                        ),
                      if (_accountSummary!.previousAdvanceBalance > 0)
                        _buildSummaryRow(
                          'Previous Advance',
                          'Rs ${_accountSummary!.previousAdvanceBalance.toStringAsFixed(2)}',
                          color: Colors.green.shade700,
                        ),
                      _buildSummaryRow(
                        'Current Bill Amount',
                        'Rs ${_accountSummary!.currentBillAmount.toStringAsFixed(2)}',
                      ),
                      Divider(color: Colors.grey.shade300, height: 16),
                      _buildSummaryRow(
                        'Total Payable',
                        'Rs ${_accountSummary!.totalPayable.toStringAsFixed(2)}',
                        isBold: true,
                        color: const Color(0xFF1A237E),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              CustomTextField(
                label: 'Previous Reading',
                hintText: '0.00',
                prefixIcon: Icons.edit,
                controller: _previousController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                readOnly: _isPreviousReadOnly,
              ),
              if (_isPreviousReadOnly)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Auto-populated from last invoice',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Current Reading',
                hintText: '0.00',
                prefixIcon: Icons.edit,
                controller: _currentController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Rate Per Unit (Rs)',
                hintText: '0.00',
                prefixIcon: Icons.attach_money,
                controller: _rateController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              if (_estimatedAmount > 0) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C853).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF00C853).withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Estimated Electricity Amount',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rs ${_estimatedAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00C853),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              CustomTextField(
                label: 'Amount Paid by Tenant (Rs)',
                hintText: '0.00',
                prefixIcon: Icons.payments_outlined,
                controller: _amountPaidController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 30),

              BlueButton(
                text: widget.existingInvoice != null ? 'Update Invoice →' : 'Generate Invoice →',
                onPressed: _generateInvoice,
                isLoading: _isLoading,
                icon: widget.existingInvoice != null ? Icons.save : Icons.electric_bolt,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color ?? Colors.grey.shade900,
            ),
          ),
        ],
      ),
    );
  }
}
