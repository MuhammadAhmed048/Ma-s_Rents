import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/tenant_card.dart';
import '../../widgets/landlord_avatar.dart';
import '../../widgets/delete_confirmation_dialog.dart';
import 'add_tenant_screen.dart';
import 'edit_tenant_screen.dart';
import '../rent_bill/generate_rent_invoice_screen.dart';
import '../electricity_bill/generate_electricity_invoice_screen.dart';
import '../landlord/edit_landlord_screen.dart';

class TenantsListScreen extends StatefulWidget {
  const TenantsListScreen({super.key});

  @override
  State<TenantsListScreen> createState() => _TenantsListScreenState();
}

class _TenantsListScreenState extends State<TenantsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TenantProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final landlord = context.watch<LandlordProvider>().landlord;
    final tenantProvider = context.watch<TenantProvider>();
    final tenants = tenantProvider.tenants;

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
                      'Tenants',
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
              child: tenants.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.groups_outlined,
                              size: 80, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'No tenants yet',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap + to add your first tenant',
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
                      itemCount: tenants.length,
                      itemBuilder: (context, index) {
                        final tenant = tenants[index];
                        return TenantCard(
                          tenantName: tenant.tenantName,
                          propertyAddress: tenant.propertyAddress,
                          phoneNumber: tenant.phoneNumber,
                          advanceDeposit:
                              Formatters.formatCurrency(tenant.securityDeposit),
                          monthlyRent:
                              Formatters.formatCurrency(tenant.monthlyRent),
                          onGenerateRent: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  GenerateRentInvoiceScreen(tenant: tenant),
                            ),
                          ),
                          onGenerateElectricity: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  GenerateElectricityInvoiceScreen(
                                      tenant: tenant),
                            ),
                          ),
                          onEdit: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditTenantScreen(tenant: tenant),
                            ),
                          ).then((_) => tenantProvider.loadAll()),
                          onDelete: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (_) => const DeleteConfirmationDialog(
                                title: 'Delete Tenant?',
                                subtitle:
                                    'This action cannot be undone. All related invoices will remain.',
                              ),
                            );
                            if (confirmed == true) {
                              await tenantProvider.deleteTenant(tenant.id);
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
          MaterialPageRoute(builder: (_) => const AddTenantScreen()),
        ).then((_) => tenantProvider.loadAll()),
        backgroundColor: const Color(0xFF2962FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
