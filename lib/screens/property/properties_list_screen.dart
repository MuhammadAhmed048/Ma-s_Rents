import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/property_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/property_card.dart';
import '../../widgets/delete_confirmation_dialog.dart';
import '../../widgets/landlord_avatar.dart';
import 'add_property_screen.dart';
import 'edit_property_screen.dart';
import 'property_details_screen.dart';
import '../landlord/edit_landlord_screen.dart';

class PropertiesListScreen extends StatefulWidget {
  const PropertiesListScreen({super.key});

  @override
  State<PropertiesListScreen> createState() => _PropertiesListScreenState();
}

class _PropertiesListScreenState extends State<PropertiesListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final landlord = context.watch<LandlordProvider>().landlord;
    final propertyProvider = context.watch<PropertyProvider>();
    final properties = propertyProvider.properties;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // AppBar area
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.menu, color: Colors.grey.shade700, size: 28),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Properties',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                  ),
                  const LandlordAvatar(radius: 20),
                ],
              ),
            ),

            // List
            Expanded(
              child: properties.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.home_work_outlined,
                            size: 80,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No properties yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap + to add your first property',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: properties.length,
                      itemBuilder: (context, index) {
                        final property = properties[index];
                        return PropertyCard(
                          propertyName: property.propertyName,
                          propertyType: property.propertyType,
                          address: property.fullAddress,
                          monthlyRent: Formatters.formatCurrency(property.monthlyRent),
                          roomsCount: '${property.totalRooms} Rooms',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PropertyDetailsScreen(property: property),
                            ),
                          ).then((_) => propertyProvider.loadAll()),
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditPropertyScreen(property: property),
                            ),
                          ).then((_) => propertyProvider.loadAll()),
                          onDelete: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (_) => const DeleteConfirmationDialog(
                                title: 'Delete Property?',
                                subtitle:
                                    'This action cannot be undone. All related data will be removed.',
                              ),
                            );
                            if (confirmed == true) {
                              await propertyProvider.deleteProperty(property.id);
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
        ).then((_) => propertyProvider.loadAll()),
        backgroundColor: const Color(0xFF2962FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
