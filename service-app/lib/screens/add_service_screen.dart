import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/service_event.dart';
import '../services/api_client.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key, required this.carId});

  final String carId;

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  late ApiClient _api;
  ServiceEventType _type = ServiceEventType.inspection;
  DateTime _date = DateTime.now();
  final _odometerController = TextEditingController();
  final _engineHoursController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _partsController = TextEditingController();
  final _costController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _api = ApiClient();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    _engineHoursController.dispose();
    _descriptionController.dispose();
    _partsController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final odometer = int.tryParse(_odometerController.text.trim());
    if (odometer == null) {
      setState(() => _error = 'Odometer is required');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _api.createBusinessServiceEvent(
        carId: widget.carId,
        type: _type.apiValue,
        date:
            '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
        odometerKm: odometer,
        engineHours: _engineHoursController.text.trim().isEmpty
            ? null
            : double.tryParse(_engineHoursController.text.trim()),
        description: _descriptionController.text.trim(),
        partsItems: _partsController.text.trim(),
        cost: _costController.text.trim().isEmpty
            ? null
            : double.tryParse(_costController.text.trim()),
      );
      if (!mounted) return;
      context.pop();
    } on ApiException catch (e) {
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add verified service'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<ServiceEventType>(
            value: _type,
            items: ServiceEventType.values
                .map((type) =>
                    DropdownMenuItem(value: type, child: Text(type.label)))
                .toList(),
            onChanged: (value) => setState(() => _type = value ?? _type),
            decoration: const InputDecoration(labelText: 'Service type'),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date'),
            subtitle: Text(
                '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}'),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) setState(() => _date = picked);
            },
          ),
          TextField(
            controller: _odometerController,
            decoration: const InputDecoration(labelText: 'Odometer (km)'),
            keyboardType: TextInputType.number,
          ),
          TextField(
            controller: _engineHoursController,
            decoration: const InputDecoration(labelText: 'Engine hours'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 2,
          ),
          TextField(
            controller: _partsController,
            decoration: const InputDecoration(labelText: 'Parts / items'),
            maxLines: 2,
          ),
          TextField(
            controller: _costController,
            decoration: const InputDecoration(labelText: 'Cost'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const CircularProgressIndicator()
                : const Text('Save verified service'),
          ),
        ],
      ),
    );
  }
}
