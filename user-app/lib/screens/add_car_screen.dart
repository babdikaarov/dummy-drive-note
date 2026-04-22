import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_client.dart';

class AddCarScreen extends StatefulWidget {
  const AddCarScreen({super.key});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  final _api = ApiClient();
  final _vinController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _odometerController = TextEditingController();
  final _engineHoursController = TextEditingController();

  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _vinController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _odometerController.dispose();
    _engineHoursController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vin = _vinController.text.trim().toUpperCase().replaceAll(' ', '');
    final make = _makeController.text.trim();
    final model = _modelController.text.trim();
    final year = int.tryParse(_yearController.text.trim());
    final odometer = int.tryParse(_odometerController.text.trim()) ?? 0;
    final engineHoursStr = _engineHoursController.text.trim();

    if (vin.length != 17) {
      setState(() => _error = 'VIN must be 17 characters');
      return;
    }
    if (make.isEmpty || model.isEmpty) {
      setState(() => _error = 'Make and model are required');
      return;
    }
    if (year == null || year < 1900 || year > 2100) {
      setState(() => _error = 'Enter a valid year (1900–2100)');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await _api.createCar(
        vin: vin,
        make: make,
        model: model,
        year: year,
        initialOdometerKm: odometer,
        initialEngineHours:
            engineHoursStr.isEmpty ? null : double.tryParse(engineHoursStr),
      );
      if (mounted) context.go('/');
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
        title: const Text('Add car'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _vinController,
              decoration: const InputDecoration(
                labelText: 'VIN (17 characters)',
                hintText: 'e.g. 1HGBH41JXMN109186',
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 17,
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _makeController,
              decoration: const InputDecoration(labelText: 'Make'),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _error = null),
            ),
            TextField(
              controller: _modelController,
              decoration: const InputDecoration(labelText: 'Model'),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() => _error = null),
            ),
            TextField(
              controller: _yearController,
              decoration: const InputDecoration(
                labelText: 'Year',
                hintText: 'e.g. 2020',
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() => _error = null),
            ),
            TextField(
              controller: _odometerController,
              decoration: const InputDecoration(
                labelText: 'Initial odometer (km)',
                hintText: 'Optional',
              ),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _engineHoursController,
              decoration: const InputDecoration(
                labelText: 'Initial engine hours',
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
                  : const Text('Add car'),
            ),
          ],
        ),
      ),
    );
  }
}
