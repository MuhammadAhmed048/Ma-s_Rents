import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/tenant.dart';
import '../../models/property.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/property_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/blue_button.dart';
import '../../widgets/landlord_avatar.dart';
import '../landlord/edit_landlord_screen.dart';

class AddTenantScreen extends StatefulWidget {
  final Property? preselectedProperty;

  const AddTenantScreen({super.key, this.preselectedProperty});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _roomController = TextEditingController();
  final _rentController = TextEditingController();
  final _depositController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _joiningDate = DateTime.now();
  String? _selectedPropertyId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().loadAll();
      if (widget.preselectedProperty != null) {
        setState(() {
          _selectedPropertyId = widget.preselectedProperty!.id;
          _addressController.text = widget.preselectedProperty!.fullAddress;
          _rentController.text = widget.preselectedProperty!.monthlyRent.toStringAsFixed(2);
          _roomController.text = widget.preselectedProperty!.totalRooms.toString();
          _depositController.text = widget.preselectedProperty!.advanceDeposit.toStringAsFixed(2);
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _roomController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _joiningDate = picked);
    }
  }

  Future<void> _saveTenant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final properties = context.read<PropertyProvider>().properties;
    final selectedProperty = properties.firstWhere(
      (p) => p.id == _selectedPropertyId,
      orElse: () => properties.first,
    );

    final tenant = Tenant(
      id: const Uuid().v4(),
      propertyId: _selectedPropertyId ?? '',
      tenantName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      propertyAddress: _addressController.text.trim(),
      propertyName: selectedProperty.propertyName,
      roomNumber: _roomController.text.trim(),
      monthlyRent: double.tryParse(_rentController.text.trim()) ?? 0,
      securityDeposit: double.tryParse(_depositController.text.trim()) ?? 0,
      joiningDate: _joiningDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdDate: DateTime.now(),
    );

    await context.read<TenantProvider>().addTenant(tenant);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final landlord = context.watch<LandlordProvider>().landlord;
    final properties = context.watch<PropertyProvider>().properties;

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
          'Add Tenant',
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
          child: Container(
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
                CustomTextField(
                  label: 'Tenant Name',
                  hintText: 'e.g. John Doe',
                  prefixIcon: Icons.person_outline,
                  controller: _nameController,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Tenant name is required'
                      : null,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Phone Number',
                  hintText: 'e.g. +1 234 567 8900',
                  prefixIcon: Icons.phone_outlined,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Phone number is required'
                      : null,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Property Address',
                  hintText: 'Enter full property address...',
                  prefixIcon: Icons.apartment,
                  controller: _addressController,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Property Name Dropdown
                Text(
                  'PROPERTY NAME',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedPropertyId,
                  hint: const Text('Select a property'),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.apartment,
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
                  items: properties
                      .map((p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.propertyName),
                          ))
                      .toList(),
                  onChanged: (v) {
                    setState(() {
                      _selectedPropertyId = v;
                      final prop = properties.firstWhere((p) => p.id == v);
                      _addressController.text = prop.fullAddress;
                      _rentController.text = prop.monthlyRent.toStringAsFixed(2);
                      _roomController.text = prop.totalRooms.toString();
                      _depositController.text = prop.advanceDeposit.toStringAsFixed(2);
                    });
                  },
                  validator: (v) =>
                      v == null ? 'Please select a property' : null,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Room Number',
                  hintText: 'e.g. 4A',
                  prefixIcon: Icons.meeting_room_outlined,
                  controller: _roomController,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Monthly Rent',
                  hintText: 'e.g. 45000',
                  prefixIcon: Icons.attach_money,
                  controller: _rentController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Monthly rent is required'
                      : null,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Security Deposit',
                  hintText: 'e.g. 100000',
                  prefixIcon: Icons.attach_money,
                  controller: _depositController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),

                // Joining Date
                Text(
                  'JOINING DATE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today,
                            color: Colors.grey.shade500, size: 22),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('dd MMM yyyy').format(_joiningDate),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Notes',
                  hintText: 'Optional notes...',
                  prefixIcon: Icons.note_outlined,
                  controller: _notesController,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                BlueButton(
                  text: 'Save Tenant',
                  onPressed: _saveTenant,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
