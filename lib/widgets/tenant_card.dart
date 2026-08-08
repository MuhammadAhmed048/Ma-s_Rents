import 'package:flutter/material.dart';

class TenantCard extends StatelessWidget {
  final String tenantName;
  final String propertyAddress;
  final String phoneNumber;
  final String advanceDeposit;
  final String monthlyRent;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onGenerateRent;
  final VoidCallback? onGenerateElectricity;

  const TenantCard({
    super.key,
    required this.tenantName,
    required this.propertyAddress,
    required this.phoneNumber,
    required this.advanceDeposit,
    required this.monthlyRent,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onGenerateRent,
    this.onGenerateElectricity,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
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
              // Left accent border (teal/green gradient)
              Container(
                width: 4,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00BFA5), Color(0xFF00C853)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Action buttons row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildActionButton(
                            Icons.receipt_long,
                            const Color(0xFF2962FF),
                            onGenerateRent,
                            'Rent Bill',
                          ),
                          const SizedBox(width: 6),
                          _buildActionButton(
                            Icons.electric_bolt,
                            Colors.amber.shade700,
                            onGenerateElectricity,
                            'Electric Bill',
                          ),
                          const SizedBox(width: 6),
                          _buildActionButton(
                            Icons.edit,
                            const Color(0xFF2962FF),
                            onEdit,
                            'Edit',
                          ),
                          const SizedBox(width: 6),
                          _buildActionButton(
                            Icons.delete,
                            const Color(0xFFE53935),
                            onDelete,
                            'Delete',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Tenant Name
                      _buildLabelValue('TENANT NAME', tenantName),
                      const SizedBox(height: 10),

                      // Property Address
                      _buildLabelValue('PROPERTY ADDRESS', propertyAddress),
                      const SizedBox(height: 10),

                      // Phone Number
                      _buildLabelValue('PHONE NO.', phoneNumber),
                      const SizedBox(height: 14),

                      // Divider
                      Divider(color: Colors.grey.shade200, height: 1),
                      const SizedBox(height: 14),

                      // Bottom row: Advance Deposit | Monthly Rent
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ADVANCE DEPOSIT',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  advanceDeposit,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'MONTHLY RENT',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  monthlyRent,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2962FF),
                                  ),
                                ),
                              ],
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

  Widget _buildLabelValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A237E),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    Color color,
    VoidCallback? onPressed,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}
