import 'package:flutter/material.dart';

class RentInvoiceWidget extends StatelessWidget {
  final String invoiceNumber;
  final String landlordName;
  final String tenantName;
  final String issueDate;
  final String dueDate;
  final double monthlyRent;
  final String billingMonth;
  final double previousBalance;
  final double amountPaid;
  final double remainingBalance;


  const RentInvoiceWidget({
    super.key,
    required this.invoiceNumber,
    required this.landlordName,
    required this.tenantName,
    required this.issueDate,
    required this.dueDate,
    required this.monthlyRent,
    required this.billingMonth,
    this.previousBalance = 0.0,
    this.amountPaid = 0.0,
    this.remainingBalance = 0.0,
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

  @override
  Widget build(BuildContext context) {
    return Container(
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
          // Header
          _buildHeader(),
          const SizedBox(height: 12),

          // Rent Bill Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2962FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'RENT BILL',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2962FF),
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Divider
          Divider(color: Colors.grey.shade300, height: 1),
          const SizedBox(height: 16),

          // FROM and TO cards
          _buildFromToSection(),
          const SizedBox(height: 16),

          // Dates row
          _buildDatesRow(),
          const SizedBox(height: 16),

          // Divider
          Divider(color: Colors.grey.shade300, height: 1),
          const SizedBox(height: 16),

          // Rent Details
          _buildRentDetails(),
          const SizedBox(height: 20),

          // Total Amount Card
          _buildTotalCard(),
        ],
      ),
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
                'ISSUE DATE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                issueDate,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A237E),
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

  Widget _buildRentDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rent Details',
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
          decoration: BoxDecoration(
            color: const Color(0xFF1A237E),
            borderRadius: const BorderRadius.only(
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
                'Amount',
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Column(
            children: [
              _buildDetailRow('Standard Monthly Rent', monthlyRent, subtitle: billingMonth),
              if (previousBalance > 0) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Previous Outstanding', previousBalance),
              ],
              if (previousBalance < 0) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Previous Advance', previousBalance.abs()),
              ],
              const Divider(height: 24),
              _buildDetailRow('Total Payable', previousBalance + monthlyRent, isBold: true),
              const Divider(height: 24),
              _buildDetailRow('Amount Paid', amountPaid),
              if (remainingBalance > 0) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Remaining Balance', remainingBalance, color: Colors.red),
              ],
              if (remainingBalance < 0) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Advance Balance', remainingBalance.abs(), color: Colors.green),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String title, double amount, {String? subtitle, bool isBold = false, Color? color}) {
    final textColor = color ?? const Color(0xFF1A237E);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                  color: textColor,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ],
          ),
        ),
        Text(
          _formatAmount(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalCard() {
    final String label = remainingBalance < 0 ? 'ADVANCE BALANCE' : 'REMAINING BALANCE';
    final double amount = remainingBalance.abs();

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
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            _formatAmount(amount),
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
