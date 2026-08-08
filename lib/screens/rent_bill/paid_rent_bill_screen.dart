import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:provider/provider.dart';
import '../../models/rent_invoice.dart';
import '../../invoice/paid_rent_invoice_widget.dart';
import '../../invoice/invoice_generator.dart';
import '../../providers/landlord_provider.dart';
import '../../widgets/landlord_avatar.dart';

class PaidRentBillScreen extends StatefulWidget {
  final RentInvoice invoice;

  const PaidRentBillScreen({super.key, required this.invoice});

  @override
  State<PaidRentBillScreen> createState() => _PaidRentBillScreenState();
}

class _PaidRentBillScreenState extends State<PaidRentBillScreen> {
  final _screenshotController = ScreenshotController();
  bool _isDownloading = false;
  bool _isSharing = false;

  Future<void> _download() async {
    setState(() => _isDownloading = true);
    try {
      final bytes =
          await InvoiceGenerator.captureWidget(_screenshotController);
      if (bytes != null) {
        await InvoiceGenerator.saveToGallery(
          bytes,
          'paid_rent_${widget.invoice.invoiceNumber}',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Paid invoice saved to gallery!'),
              backgroundColor: Color(0xFF00C853),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
    setState(() => _isDownloading = false);
  }

  Future<void> _share() async {
    setState(() => _isSharing = true);
    try {
      final bytes =
          await InvoiceGenerator.captureWidget(_screenshotController);
      if (bytes != null) {
        await InvoiceGenerator.shareInvoice(
          bytes,
          widget.invoice.invoiceNumber,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
    setState(() => _isSharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final landlord = context.watch<LandlordProvider>().landlord;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A237E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Paid Rent Bill Generator',
          style: TextStyle(
            color: Color(0xFF2962FF),
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: const LandlordAvatar(radius: 18),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Screenshot(
                  controller: _screenshotController,
                  child: PaidRentInvoiceWidget(
                    invoiceNumber: widget.invoice.invoiceNumber,
                    landlordName: widget.invoice.landlordName,
                    tenantName: widget.invoice.tenantName,
                    issueDate: DateFormat('dd MMM yyyy')
                        .format(widget.invoice.issueDate),
                    dueDate: DateFormat('dd MMM yyyy')
                        .format(widget.invoice.dueDate),
                    monthlyRent: widget.invoice.monthlyRentAmount,
                    billingMonth: widget.invoice.billingMonth,
                    paidDate: widget.invoice.paidDate != null
                        ? DateFormat('dd MMM yyyy')
                            .format(widget.invoice.paidDate!)
                        : DateFormat('dd MMM yyyy').format(DateTime.now()),
                  ),
                ),
              ),
            ),
          ),

          // Bottom bar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isDownloading ? null : _download,
                    icon: _isDownloading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download),
                    label: const Text('Download'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2962FF),
                      side: const BorderSide(color: Color(0xFF2962FF)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSharing ? null : _share,
                    icon: _isSharing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.share),
                    label: const Text('Share'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00BFA5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
