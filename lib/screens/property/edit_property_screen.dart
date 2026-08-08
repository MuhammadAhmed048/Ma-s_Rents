import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/property.dart';
import '../../providers/property_provider.dart';
import '../../core/constants.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/blue_button.dart';

class EditPropertyScreen extends StatefulWidget {
  final Property property;

  const EditPropertyScreen({super.key, required this.property});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _rentController;
  late final TextEditingController _depositController;
  late final TextEditingController _addressController;
  late final TextEditingController _roomsController;
  late String _selectedType;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.property.propertyName);
    _rentController =
        TextEditingController(text: widget.property.monthlyRent.toStringAsFixed(2));
    _depositController =
        TextEditingController(text: widget.property.advanceDeposit.toStringAsFixed(2));
    _addressController = TextEditingController(text: widget.property.fullAddress);
    _roomsController =
        TextEditingController(text: widget.property.totalRooms.toString());
    _selectedType = widget.property.propertyType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _addressController.dispose();
    _roomsController.dispose();
    super.dispose();
  }

  Future<void> _updateProperty() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updated = widget.property.copyWith(
      propertyName: _nameController.text.trim(),
      propertyType: _selectedType,
      monthlyRent: double.tryParse(_rentController.text.trim()) ?? 0,
      advanceDeposit: double.tryParse(_depositController.text.trim()) ?? 0,
      fullAddress: _addressController.text.trim(),
      totalRooms: int.tryParse(_roomsController.text.trim()) ?? 0,
    );

    await context.read<PropertyProvider>().updateProperty(updated);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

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
          'Edit Property',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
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
                        prefixIcon: Icon(Icons.home_outlined,
                            color: Colors.grey.shade500, size: 22),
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
                            horizontal: 16, vertical: 16),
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

              BlueButton(
                text: 'Update Property',
                onPressed: _updateProperty,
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
