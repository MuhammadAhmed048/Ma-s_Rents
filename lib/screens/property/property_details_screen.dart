import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/property.dart';
import '../../providers/property_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/delete_confirmation_dialog.dart';
import 'edit_property_screen.dart';
import '../tenant/add_tenant_screen.dart';

class PropertyDetailsScreen extends StatelessWidget {
  final Property property;

  const PropertyDetailsScreen({super.key, required this.property});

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
        title: const Text(
          'Property',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Property Details Card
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
                children: [
                  // Property Name row
                  _buildDetailRow(
                    context,
                    icon: Icons.apartment,
                    label: 'PROPERTY NAME',
                    value: property.propertyName,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildIconButton(
                          Icons.edit,
                          const Color(0xFF2962FF),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditPropertyScreen(property: property),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildIconButton(
                          Icons.delete,
                          const Color(0xFFE53935),
                          () => _deleteProperty(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Property Type
                  _buildDetailRow(
                    context,
                    icon: Icons.home_outlined,
                    label: 'PROPERTY TYPE',
                    value: property.propertyType,
                  ),
                  const SizedBox(height: 16),

                  // Monthly Rent
                  _buildDetailRow(
                    context,
                    icon: Icons.attach_money,
                    label: 'MONTHLY RENT',
                    value: Formatters.formatCurrency(property.monthlyRent),
                  ),
                  const SizedBox(height: 16),

                  // Advance Deposit
                  _buildDetailRow(
                    context,
                    icon: Icons.attach_money,
                    label: 'ADVANCE DEPOSIT MONEY',
                    value: Formatters.formatCurrency(property.advanceDeposit),
                  ),
                  const SizedBox(height: 16),

                  // Full Address
                  _buildDetailRow(
                    context,
                    icon: Icons.location_on_outlined,
                    label: 'FULL ADDRESS',
                    value: property.fullAddress,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Number of Rooms card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2962FF), Color(0xFF1565C0)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2962FF).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NUMBER OF ROOMS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.85),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${property.totalRooms} Rooms',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.meeting_room,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddTenantScreen(preselectedProperty: property),
          ),
        ),
        backgroundColor: const Color(0xFF2962FF),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF2962FF), size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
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
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A237E),
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildIconButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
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
    );
  }

  Future<void> _deleteProperty(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const DeleteConfirmationDialog(
        title: 'Delete Property?',
        subtitle:
            'This will permanently remove this property and all associated data.',
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<PropertyProvider>().deleteProperty(property.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}
