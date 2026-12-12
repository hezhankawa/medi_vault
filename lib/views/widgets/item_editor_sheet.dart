import 'package:flutter/material.dart';
import '../../models/medical_item.dart';

class ItemEditorSheet extends StatefulWidget {
  final MedicalItem? existing;
  final void Function({
    required String name,
    required String batchNumber,
    required MedicalCategory category,
    required int quantity,
    required int minThreshold,
    required DateTime expiryDate,
  }) onSave;

  const ItemEditorSheet({super.key, this.existing, required this.onSave});

  @override
  State<ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<ItemEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _batchCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _minCtrl;
  late MedicalCategory _category;
  late DateTime _expiryDate;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _batchCtrl = TextEditingController(text: widget.existing?.batchNumber ?? 'BCH-2026-');
    _qtyCtrl = TextEditingController(text: '${widget.existing?.quantity ?? 20}');
    _minCtrl = TextEditingController(text: '${widget.existing?.minThreshold ?? 10}');
    _category = widget.existing?.category ?? MedicalCategory.medication;
    _expiryDate = widget.existing?.expiryDate ?? DateTime.now().add(const Duration(days: 180));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _batchCtrl.dispose();
    _qtyCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(
        name: _nameCtrl.text.trim(),
        batchNumber: _batchCtrl.text.trim(),
        category: _category,
        quantity: int.parse(_qtyCtrl.text.trim()),
        minThreshold: int.parse(_minCtrl.text.trim()),
        expiryDate: _expiryDate,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing != null ? 'Edit Medical Supply' : 'Register Medical Supply',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Item Name', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _batchCtrl,
                decoration: const InputDecoration(labelText: 'Batch / Lot Number', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MedicalCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                items: MedicalCategory.values
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()),
                      validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Min Alert Level', border: OutlineInputBorder()),
                      validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickExpiry,
                icon: const Icon(Icons.event_available),
                label: Text(
                  'Expiry Date: ${_expiryDate.year}-${_expiryDate.month.toString().padLeft(2, '0')}-${_expiryDate.day.toString().padLeft(2, '0')}',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Save to Inventory'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
