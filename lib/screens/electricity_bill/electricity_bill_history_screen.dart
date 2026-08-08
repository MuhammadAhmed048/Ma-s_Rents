import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/electricity_invoice_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/invoice_card.dart';
import '../../models/electricity_invoice.dart';
import '../../widgets/landlord_avatar.dart';
import 'electricity_bill_preview_screen.dart';
import 'paid_electricity_bill_screen.dart';
import '../landlord/edit_landlord_screen.dart';
import '../../widgets/delete_confirmation_dialog.dart';
import 'generate_electricity_invoice_screen.dart';

class ElectricityBillHistoryScreen extends StatefulWidget {
  const ElectricityBillHistoryScreen({super.key});

  @override
  State<ElectricityBillHistoryScreen> createState() =>
      _ElectricityBillHistoryScreenState();
}

class _ElectricityBillHistoryScreenState
    extends State<ElectricityBillHistoryScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ElectricityInvoiceProvider>().loadAll();
    });
  }

  Map<String, List<ElectricityInvoice>> _groupByMonth(
      List<ElectricityInvoice> invoices) {
    final Map<String, List<ElectricityInvoice>> grouped = {};
    for (final inv in invoices) {
      final key = DateFormat('MMMM yyyy').format(inv.issueDate).toUpperCase();
      grouped.putIfAbsent(key, () => []).add(inv);
    }
    return grouped;
  }

  String _formatAmount(double amount) {
    return 'Rs ${amount.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    final landlord = context.watch<LandlordProvider>().landlord;
    final provider = context.watch<ElectricityInvoiceProvider>();
    var invoices = provider.invoices;

    if (_searchQuery.isNotEmpty) {
      invoices = invoices
          .where((i) =>
              i.tenantName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              i.invoiceNumber
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()))
          .toList();
    }

    final grouped = _groupByMonth(invoices);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // AppBar
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.menu, color: Colors.grey.shade700, size: 28),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Electric Bill History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                  ),
                  const LandlordAvatar(radius: 20),
                ],
              ),
            ),

            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SearchBarWidget(
                hintText: 'Search electricity invoices...',
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            const SizedBox(height: 12),

            // List
            Expanded(
              child: invoices.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.electric_bolt,
                              size: 80, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'No electricity invoices yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: grouped.keys.length,
                      itemBuilder: (context, sectionIndex) {
                        final monthKey =
                            grouped.keys.elementAt(sectionIndex);
                        final monthInvoices = grouped[monthKey]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 16, bottom: 10),
                              child: Text(
                                monthKey,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade500,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            ...monthInvoices.map((inv) => InvoiceCard(
                                  invoiceType: InvoiceType.electricity,
                                  tenantName: inv.tenantName,
                                  propertyInfo:
                                      'Apt ${inv.roomNumber}',
                                  invoiceNumber: inv.invoiceNumber,
                                  date: DateFormat('dd MMM yyyy')
                                      .format(inv.issueDate),
                                  amount: _formatAmount(inv.totalAmount),
                                  units:
                                      'Units: ${inv.unitsConsumed.toStringAsFixed(2)}',
                                  isPaid: inv.isPaid,
                                  onTap: () {
                                    if (inv.isPaid) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              PaidElectricityBillScreen(
                                                  invoice: inv),
                                        ),
                                      );
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ElectricityBillPreviewScreen(
                                                  invoice: inv),
                                        ),
                                      );
                                    }
                                  },
                                  onEdit: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => GenerateElectricityInvoiceScreen(
                                          existingInvoice: inv,
                                        ),
                                      ),
                                    );
                                  },
                                  onDelete: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => const DeleteConfirmationDialog(
                                        title: 'Delete Invoice',
                                        subtitle: 'Are you sure you want to delete this invoice?',
                                      ),
                                    );
                                    if (confirm == true) {
                                      await provider.deleteInvoice(inv.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Invoice deleted successfully')),
                                        );
                                      }
                                    }
                                  },
                                  onMarkPaid: inv.isPaid
                                      ? null
                                      : () async {
                                          final updated = inv.copyWith(
                                            isPaid: true,
                                            paidDate: DateTime.now(),
                                          );
                                          await provider
                                              .updateInvoice(updated);
                                          if (context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PaidElectricityBillScreen(
                                                        invoice: updated),
                                              ),
                                            );
                                          }
                                        },
                                )),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
