import 'package:flutter/material.dart';

class FinancialOverviewCard extends StatelessWidget {
  final String title;
  final IconData titleIcon;
  final String totalExpectedLabel;
  final String totalExpectedAmount;
  final String collectedLabel;
  final String collectedAmount;
  final String pendingLabel;
  final String pendingAmount;
  final double progress;
  final Color? progressColor;

  const FinancialOverviewCard({
    super.key,
    required this.title,
    required this.titleIcon,
    required this.totalExpectedLabel,
    required this.totalExpectedAmount,
    required this.collectedLabel,
    required this.collectedAmount,
    required this.pendingLabel,
    required this.pendingAmount,
    required this.progress,
    this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveProgressColor = progressColor ?? const Color(0xFF2962FF);

    return Container(
      width: double.infinity,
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
          // Title row
          Row(
            children: [
              Icon(titleIcon, color: const Color(0xFF2962FF), size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Total Expected
          _buildRow(
            totalExpectedLabel,
            totalExpectedAmount,
            const Color(0xFF1A237E),
            FontWeight.w600,
          ),
          const SizedBox(height: 14),

          // Collected
          _buildRow(
            collectedLabel,
            collectedAmount,
            const Color(0xFF00C853),
            FontWeight.w600,
          ),
          const SizedBox(height: 8),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: effectiveProgressColor.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(effectiveProgressColor),
            ),
          ),
          const SizedBox(height: 14),

          // Pending
          _buildRow(
            pendingLabel,
            pendingAmount,
            const Color(0xFFE53935),
            FontWeight.w600,
            isItalic: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String amount,
    Color amountColor,
    FontWeight fontWeight, {
    bool isItalic = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: 15,
            fontWeight: fontWeight,
            color: amountColor,
            fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ],
    );
  }
}
