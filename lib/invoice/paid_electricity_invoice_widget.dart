import 'dart:math' as math;
import 'package:flutter/material.dart';

class PaidElectricityInvoiceWidget extends StatelessWidget {
  final String invoiceNumber;
  final String landlordName;
  final String tenantName;
  final String issueDate;
  final String dueDate;
  final double previousReading;
  final double currentReading;
  final double unitsConsumed;
  final double ratePerUnit;
  final double totalAmount;
  final String billingMonth;
  final String paidDate;

  const PaidElectricityInvoiceWidget({
    super.key,
    required this.invoiceNumber,
    required this.landlordName,
    required this.tenantName,
    required this.issueDate,
    required this.dueDate,
    required this.previousReading,
    required this.currentReading,
    required this.unitsConsumed,
    required this.ratePerUnit,
    required this.totalAmount,
    required this.billingMonth,
    required this.paidDate,
  });

  String _formatAmount(double amount) {
    if (amount == amount.toInt().toDouble()) {
      return 'Rs ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
    }
    final parts = amount.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Rs $intPart.${parts[1]}';
  }

  String _formatReading(double reading) {
    if (reading == reading.toInt().toDouble()) {
      return reading.toInt().toString();
    }
    return reading.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Invoice content
        Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),

              // Electricity Bill Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'ELECTRICITY BILL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00C853),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Divider(color: Colors.grey.shade300, height: 1),
              const SizedBox(height: 16),

              _buildFromToSection(),
              const SizedBox(height: 16),

              _buildDatesRow(),
              const SizedBox(height: 16),

              Divider(color: Colors.grey.shade300, height: 1),
              const SizedBox(height: 16),

              _buildReadingDetails(),
              const SizedBox(height: 20),

              _buildTotalCard(),
            ],
          ),
        ),

        // "MA'S RENTS" watermark text (lower opacity)
        Positioned.fill(
          child: Center(
            child: Transform.rotate(
              angle: -35 * math.pi / 180,
              child: Text(
                "MA'S RENTS",
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.withOpacity(0.07),
                  letterSpacing: 12,
                ),
              ),
            ),
          ),
        ),

        // PAID stamp overlay
        Positioned.fill(
          child: Center(
            child: Transform.rotate(
              angle: -30 * math.pi / 180,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFE53935).withOpacity(0.3),
                    width: 4,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PAID',
                  style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE53935).withOpacity(0.18),
                    letterSpacing: 8,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            "Ma's Rents Management",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'INVOICE NO.',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              invoiceNumber,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFromToSection() {
    return Row(
      children: [
        Expanded(
          child: _buildContactCard('FROM', landlordName, 'Landlord'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildContactCard('TO', tenantName, 'Tenant'),
        ),
      ],
    );
  }

  Widget _buildContactCard(String label, String name, String role) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            role,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatesRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ELECTRIC BILL PAID DATE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                paidDate,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00C853),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'DUE DATE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dueDate,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE53935),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadingDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reading Details',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
          ),
        ),
        const SizedBox(height: 12),

        // Table header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: const BoxDecoration(
            color: Color(0xFF1A237E),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                'Values',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),

        // Table rows
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Column(
            children: [
              _buildTableRow(
                'Previous Reading',
                'Reading at start of period',
                _formatReading(previousReading),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _buildTableRow(
                'Current Reading',
                'Reading at end of period',
                _formatReading(currentReading),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _buildTableRow(
                'Consumed Units',
                'Total units used',
                _formatReading(unitsConsumed),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _buildTableRow(
                'Rate per Unit',
                'Standard tariff',
                _formatAmount(ratePerUnit),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableRow(String title, String subtitle, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.grey.shade50,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A237E),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00C853), Color(0xFF7B1FA2)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'TOTAL AMOUNT DUE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            _formatAmount(totalAmount),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
