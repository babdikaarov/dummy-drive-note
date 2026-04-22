import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/service_event.dart';
import '../services/api_client.dart';

class LogServiceScreen extends StatefulWidget {
  const LogServiceScreen({super.key, required this.carId});

  final String carId;

  @override
  State<LogServiceScreen> createState() => _LogServiceScreenState();
}

class _LogServiceScreenState extends State<LogServiceScreen> {
  final _api = ApiClient();
  ServiceEventType _type = ServiceEventType.oilChange;
  DateTime _date = DateTime.now();
  final _odometerController = TextEditingController();
  final _engineHoursController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _partsController = TextEditingController();
  final _costController = TextEditingController();

  String? _error;
  bool _saving = false;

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
    final odometer = int.tryParse(_odometerController.text.trim()) ?? 0;
    final dateStr =
        '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
    final engineHoursStr = _engineHoursController.text.trim();
    final costStr = _costController.text.trim();

    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await _api.createServiceEvent(
        carId: widget.carId,
        type: _type.apiValue,
        date: dateStr,
        odometerKm: odometer,
        engineHours:
            engineHoursStr.isEmpty ? null : double.tryParse(engineHoursStr),
        description: _descriptionController.text.trim(),
        partsItems: _partsController.text.trim(),
        cost: costStr.isEmpty ? null : double.tryParse(costStr),
      );
      if (mounted) context.pop();
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log service'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Type', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            DropdownButtonFormField<ServiceEventType>(
              value: _type,
              items: ServiceEventType.values
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.label),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Date'),
              subtitle: Text(
                '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
              ),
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
              decoration: const InputDecoration(
                labelText: 'Odometer (km)',
                hintText: 'Optional',
              ),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _engineHoursController,
              decoration: const InputDecoration(
                labelText: 'Engine hours at service',
                hintText: 'Optional',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Optional',
              ),
              maxLines: 2,
            ),
            TextField(
              controller: _partsController,
              decoration: const InputDecoration(
                labelText: 'Parts / items',
                hintText: 'Optional',
              ),
              maxLines: 2,
            ),
            TextField(
              controller: _costController,
              decoration: const InputDecoration(
                labelText: 'Cost',
                hintText: 'Optional',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
