import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/subscription.dart';
import '../../l10n/app_localizations.dart';
import '../../viewmodels/subscription_viewmodel.dart';

class AddSubscriptionScreen extends StatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  State<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _costController = TextEditingController();
  final _sharedWithController = TextEditingController();

  late DateTime _selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    _sharedWithController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _selectedDate.isBefore(today) ? today : _selectedDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveSubscription() async {
    FocusScope.of(context).unfocus();
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final String newId = 'sub_${DateTime.now().millisecondsSinceEpoch}';
    final List<String> sharedList = _sharedWithController.text
        .split(',')
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toList();

    final newSub = Subscription(
      id: newId,
      name: _nameController.text.trim(),
      monthlyCost: int.parse(_costController.text.trim()),
      nextBillingDate: _selectedDate,
      logoAssetPath: 'assets/images/card.png',
      sharedWith: sharedList,
    );

    final vm = context.read<SubscriptionViewModel>();
    final saved = await vm.addSubscription(newSub);

    if (!mounted) return;

    if (!saved) {
      final l10n = AppLocalizations.of(context)!;
      final errorMsg = vm.errorMessage ?? l10n.offlineSaveError;
      vm.clearError();

      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            behavior: SnackBarBehavior.floating,
          ),
        );

      Navigator.pop(context);
      return;
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.newSubscriptionTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                enabled: !_isSaving,
                decoration: InputDecoration(
                  labelText: l10n.subscriptionNameLabel,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.subscriptionNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _costController,
                enabled: !_isSaving,
                decoration: InputDecoration(
                  labelText: l10n.monthlyCostLabel,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return l10n.monthlyCostRequired;
                  final parsed = int.tryParse(text);
                  if (parsed == null) return l10n.monthlyCostInvalidNumber;
                  if (parsed <= 0) return l10n.monthlyCostMustBePositive;
                  return null;
                },
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _sharedWithController,
                enabled: !_isSaving,
                decoration: InputDecoration(
                  labelText: l10n.shareWithLabel,
                  hintText: l10n.shareWithHint,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.group_add),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.nextBillingDateLabel),
                subtitle: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: _isSaving ? null : () => _pickDate(context),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isSaving ? null : _saveSubscription,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
                    : Text(
                  l10n.saveSubscriptionButton,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}