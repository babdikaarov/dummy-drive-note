import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_client.dart';

class LogEngineHoursScreen extends StatefulWidget {
  const LogEngineHoursScreen({super.key, required this.carId});

  final String carId;

  @override
  State<LogEngineHoursScreen> createState() => _LogEngineHoursScreenState();
}

class _LogEngineHoursScreenState extends State<LogEngineHoursScreen> {
  final _api = ApiClient();
  final _valueController = TextEditingController();

  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = double.tryParse(_valueController.text.trim());
    if (value == null || value < 0) {
      setState(() => _error = 'Enter a valid engine hours value');
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await _api.createEngineHours(carId: widget.carId, value: value);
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
        title: const Text('Log engine hours'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: 'Engine hours',
                hintText: 'e.g. 1250.5',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _error = null),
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
