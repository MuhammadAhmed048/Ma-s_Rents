import 'package:flutter/material.dart';

enum InvoiceType { rent, electricity }

class InvoiceCard extends StatelessWidget {
  final InvoiceType invoiceType;
  final String tenantName;
  final String propertyInfo;
  final String invoiceNumber;
  final String date;
  final String amount;
  final String? units;
  final bool isPaid;
  final VoidCallback? onTap;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const InvoiceCard({
    super.key,
    required this.invoiceType,
    required this.tenantName,
    required this.propertyInfo,
    required this.invoiceNumber,
    required this.date,
    required this.amount,
    this.units,
    this.isPaid = false,
    this.onTap,
    this.onMarkPaid,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isRent = invoiceType == InvoiceType.rent;
    final accentColor = isRent ? const Color(0xFF2962FF) : const Color(0xFF7B1FA2);
    final iconData = isRent ? Icons.apartment : Icons.electric_bolt;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left accent border
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Leading icon
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              iconData,
                              color: accentColor,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tenantName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '$propertyInfo • $invoiceNumber',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  date,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                if (invoiceType == InvoiceType.electricity &&
                                    units != null) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    'Units: $units',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.amber.shade800,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Amount
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                amount,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A237E),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (onEdit != null)
                            GestureDetector(
                              onTap: onEdit,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: const Color(0xFF2962FF).withOpacity(0.1),
                                child: const Icon(Icons.edit, color: Color(0xFF2962FF), size: 16),
                              ),
                            ),
                          if (onEdit != null) const SizedBox(width: 8),
                          if (onDelete != null)
                            GestureDetector(
                              onTap: onDelete,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.red.withOpacity(0.1),
                                child: const Icon(Icons.delete, color: Colors.red, size: 16),
                              ),
                            ),
                          if (onDelete != null) const SizedBox(width: 8),
                          if (!isPaid)
                            SizedBox(
                              height: 32,
                              child: ElevatedButton.icon(
                                onPressed: onMarkPaid,
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text(
                                  'Mark as Paid',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2962FF),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
