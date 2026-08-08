import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/property.dart';
import '../../providers/property_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../core/constants.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/blue_button.dart';
import '../../widgets/landlord_avatar.dart';
import '../landlord/edit_landlord_screen.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rentController = TextEditingController();
  final _depositController = TextEditingController();
  final _addressController = TextEditingController();
  final _roomsController = TextEditingController(text: '0');
  String _selectedType = AppConstants.propertyTypes.first;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _addressController.dispose();
    _roomsController.dispose();
    super.dispose();
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final landlord = context.read<LandlordProvider>().landlord;
    final property = Property(
      id: const Uuid().v4(),
      landlordId: landlord?.id ?? '',
      propertyName: _nameController.text.trim(),
      propertyType: _selectedType,
      monthlyRent: double.tryParse(_rentController.text.trim()) ?? 0,
      advanceDeposit: double.tryParse(_depositController.text.trim()) ?? 0,
      fullAddress: _addressController.text.trim(),
      totalRooms: int.tryParse(_roomsController.text.trim()) ?? 0,
      createdDate: DateTime.now(),
    );

    await context.read<PropertyProvider>().addProperty(property);

    if (!mounted) return;
    Navigator.of(context).pop();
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
          'Add Property',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Basic Property Information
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Basic Property Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2962FF),
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: 'Property Name',
                      hintText: 'e.g. Sunset Apartments',
                      prefixIcon: Icons.apartment,
                      controller: _nameController,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Property name is required'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Property Type Dropdown
                    Text(
                      'PROPERTY TYPE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.home_outlined,
                          color: Colors.grey.shade500,
                          size: 22,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      items: AppConstants.propertyTypes
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Monthly Rent',
                      hintText: 'e.g. 15000',
                      prefixIcon: Icons.attach_money,
                      controller: _rentController,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Monthly rent is required'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Advance Deposit Money',
                      hintText: 'e.g. 50000',
                      prefixIcon: Icons.attach_money,
                      controller: _depositController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Full Address',
                      hintText: 'Enter complete address',
                      prefixIcon: Icons.location_on_outlined,
                      controller: _addressController,
                      maxLines: 3,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Address is required'
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Property Structure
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Property Structure',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2962FF),
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      label: 'Total Rooms',
                      hintText: '0',
                      prefixIcon: Icons.meeting_room_outlined,
                      controller: _roomsController,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Save Button
              BlueButton(
                text: 'Save Property',
                onPressed: _saveProperty,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
