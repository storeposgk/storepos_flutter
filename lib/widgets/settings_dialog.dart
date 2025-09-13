// widgets/settings_dialog.dart
import 'package:flutter/material.dart';
import '../services/preferences_service.dart';
import '../utils/validators.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({Key? key}) : super(key: key);

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;
  
  // Business info controllers
  final _businessNameController = TextEditingController();
  final _businessAddressController = TextEditingController();
  final _businessPhoneController = TextEditingController();
  final _businessVatController = TextEditingController();
  
  // System settings controllers
  final _taxRateController = TextEditingController();
  final _lowStockController = TextEditingController();
  final _currencyController = TextEditingController();
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSettings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _businessNameController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessVatController.dispose();
    _taxRateController.dispose();
    _lowStockController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final businessName = await PreferencesService.getBusinessName();
      final businessAddress = await PreferencesService.getBusinessAddress();
      final businessPhone = await PreferencesService.getBusinessPhone();
      final businessVat = await PreferencesService.getBusinessVat();
      final taxRate = await PreferencesService.getTaxRate();
      final lowStock = await PreferencesService.getLowStockThreshold();
      final currency = await PreferencesService.getCurrency();

      setState(() {
        _businessNameController.text = businessName;
        _businessAddressController.text = businessAddress;
        _businessPhoneController.text = businessPhone;
        _businessVatController.text = businessVat;
        _taxRateController.text = (taxRate * 100).toStringAsFixed(0);
        _lowStockController.text = lowStock.toString();
        _currencyController.text = currency;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Settings'),
      content: SizedBox(
        width: 600,
        height: 500,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'Business Info'),
                      Tab(text: 'System Settings'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildBusinessInfoTab(),
                        _buildSystemSettingsTab(),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveSettings,
          child: const Text('Save'),
        ),
      ],
    );
  }

  Widget _buildBusinessInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _businessNameController,
              decoration: const InputDecoration(
                labelText: 'Business Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => Validators.validateRequired(value, 'Business name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _businessAddressController,
              decoration: const InputDecoration(
                labelText: 'Business Address',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) => Validators.validateRequired(value, 'Business address'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _businessPhoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
              validator: Validators.validatePhone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _businessVatController,
              decoration: const InputDecoration(
                labelText: 'VAT Number',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextFormField(
            controller: _currencyController,
            decoration: const InputDecoration(
              labelText: 'Currency',
              border: OutlineInputBorder(),
              hintText: 'e.g., SSP, USD, EUR',
            ),
            validator: (value) => Validators.validateRequired(value, 'Currency'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _taxRateController,
            decoration: const InputDecoration(
              labelText: 'Tax Rate (%)',
              border: OutlineInputBorder(),
              suffixText: '%',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Tax rate is required';
              }
              final rate = double.tryParse(value);
              if (rate == null || rate < 0 || rate > 100) {
                return 'Please enter a valid tax rate (0-100)';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lowStockController,
            decoration: const InputDecoration(
              labelText: 'Low Stock Threshold',
              border: OutlineInputBorder(),
              helperText: 'Alert when stock falls below this number',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Low stock threshold is required';
              }
              final threshold = int.tryParse(value);
              if (threshold == null || threshold < 1) {
                return 'Please enter a valid threshold (minimum 1)';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await PreferencesService.setBusinessName(_businessNameController.text.trim());
      await PreferencesService.setBusinessAddress(_businessAddressController.text.trim());
      await PreferencesService.setBusinessPhone(_businessPhoneController.text.trim());
      await PreferencesService.setBusinessVat(_businessVatController.text.trim());
      await PreferencesService.setCurrency(_currencyController.text.trim());
      
      final taxRate = double.parse(_taxRateController.text) / 100;
      await PreferencesService.setTaxRate(taxRate);
      
      final lowStock = int.parse(_lowStockController.text);
      await PreferencesService.setLowStockThreshold(lowStock);

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save settings'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
