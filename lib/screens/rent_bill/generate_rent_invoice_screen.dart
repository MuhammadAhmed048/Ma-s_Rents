import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/tenant.dart';
import '../../models/rent_invoice.dart';
import '../../providers/rent_invoice_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/blue_button.dart';
import '../../services/ledger_service.dart';
import 'rent_bill_preview_screen.dart';


class GenerateRentInvoiceScreen extends StatefulWidget {
  final Tenant? tenant;
  final RentInvoice? existingInvoice;

  const GenerateRentInvoiceScreen({
    super.key,
    this.tenant,
    this.existingInvoice,
  }) : assert(tenant != null || existingInvoice != null);

  @override
  State<GenerateRentInvoiceScreen> createState() =>
      _GenerateRentInvoiceScreenState();
}

class _GenerateRentInvoiceScreenState extends State<GenerateRentInvoiceScreen> {
  late final TextEditingController _amountPaidController;
  bool _isLoading = false;
  AccountSummary? _summary;

  @override
  void initState() {
    super.initState();
    final initialPaid = widget.existingInvoice?.amountPaid ?? widget.tenant?.monthlyRent ?? 0;
    _amountPaidController = TextEditingController(
      text: initialPaid.toStringAsFixed(2),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_summary == null) {
      final tenantId = widget.existingInvoice?.tenantId ?? widget.tenant?.id;
      final currentMonthRent = widget.existingInvoice?.monthlyRentAmount ?? widget.tenant?.monthlyRent ?? 0.0;
      final allInvoices = context.read<RentInvoiceProvider>().invoices;
      
      final tenantInvoices = allInvoices.where((i) {
        if (i.tenantId != tenantId) return false;
        if (widget.existingInvoice != null && i.id == widget.existingInvoice!.id) return false;
        return true;
      }).toList();

      _summary = LedgerService().computeAccountSummary(
        invoices: tenantInvoices,
        currentMonthRent: currentMonthRent,
      );
    }
  }

  @override
  void dispose() {
    _amountPaidController.dispose();
    super.dispose();
  }

  Future<void> _generateInvoice() async {
    final amountPaid = double.tryParse(_amountPaidController.text.trim()) ?? 0;
    if (amountPaid < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final landlord = context.read<LandlordProvider>().landlord;
    final now = DateTime.now();
    final invoiceNumber = widget.existingInvoice?.invoiceNumber ?? context.read<RentInvoiceProvider>().generateInvoiceNumber();

    final monthlyRent = widget.existingInvoice?.monthlyRentAmount ?? widget.tenant!.monthlyRent;
    final previousBalance = _summary!.netBalance;
    final remainingBalance = previousBalance + monthlyRent - amountPaid;

    final invoice = RentInvoice(
      id: widget.existingInvoice?.id ?? const Uuid().v4(),
      tenantId: widget.existingInvoice?.tenantId ?? widget.tenant!.id,
      invoiceNumber: invoiceNumber,
      tenantName: widget.existingInvoice?.tenantName ?? widget.tenant!.tenantName,
      propertyName: widget.existingInvoice?.propertyName ?? widget.tenant!.propertyName,
      roomNumber: widget.existingInvoice?.roomNumber ?? widget.tenant!.roomNumber,
      landlordName: landlord?.fullName ?? 'Landlord',
      monthlyRentAmount: monthlyRent,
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
      await context.read<RentInvoiceProvider>().updateInvoice(invoice);
    } else {
      await context.read<RentInvoiceProvider>().addInvoice(invoice);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RentBillPreviewScreen(invoice: invoice),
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
          widget.existingInvoice != null ? 'Edit Rent Invoice' : 'Generate Rent Invoice',
          style: const TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
          widget.existingInvoice != null ? 'Edit Invoice' : 'New Rent Cycle',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.existingInvoice != null 
                  ? 'Update the rent amount for this invoice.' 
                  : 'Enter the billing periods and amount to issue a new ledger item.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // Gradient accent line
            Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2962FF), Color(0xFF7B1FA2)],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Account Summary Card
            if (_summary != null)
              Container(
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
                    const Text(
                      'Account Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_summary!.previousOutstandingBalance > 0)
                      _buildSummaryRow('Previous Outstanding', _summary!.previousOutstandingBalance, Colors.red),
                    if (_summary!.previousAdvanceBalance > 0)
                      _buildSummaryRow('Previous Advance', _summary!.previousAdvanceBalance, Colors.green),
                    _buildSummaryRow('Current Month Rent', _summary!.currentMonthRent, Colors.black87),
                    const Divider(height: 24),
                    _buildSummaryRow('Total Payable', _summary!.totalPayable, const Color(0xFF1A237E), isBold: true),
                    const SizedBox(height: 8),
                    _buildSummaryRow('Net Balance', _summary!.netBalance, _summary!.netBalance > 0 ? Colors.red : Colors.green),
                    if (_summary!.recentPayments.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Recent Payments',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._summary!.recentPayments.map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(p.month, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                            Text('Rs ${p.amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      )),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // White card
            Container(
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
                  CustomTextField(
                    label: 'Standard Monthly Rent',
                    hintText: '',
                    prefixIcon: Icons.home_work,
                    controller: TextEditingController(text: _summary?.currentMonthRent.toStringAsFixed(2) ?? '0.00'),
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: 'Amount Being Paid',
                    hintText: 'e.g. 45000',
                    prefixIcon: Icons.attach_money,
                    controller: _amountPaidController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Amount is required'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            BlueButton(
              text: widget.existingInvoice != null ? 'Update Invoice' : 'Generate Invoice',
              onPressed: _generateInvoice,
              isLoading: _isLoading,
              icon: widget.existingInvoice != null ? Icons.save : Icons.receipt_long,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, Color color, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
          Text(
            'Rs ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
