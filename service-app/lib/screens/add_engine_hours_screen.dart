import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_client.dart';

class AddEngineHoursScreen extends StatefulWidget {
  const AddEngineHoursScreen({super.key, required this.carId});

  final String carId;

  @override
  State<AddEngineHoursScreen> createState() => _AddEngineHoursScreenState();
}

class _AddEngineHoursScreenState extends State<AddEngineHoursScreen> {
  late ApiClient _api;
  final _controller = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _api = ApiClient();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = double.tryParse(_controller.text.trim());
    if (value == null || value < 0) {
      setState(() => _error = 'Enter a valid engine hours value');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _api.createBusinessEngineHours(carId: widget.carId, value: value);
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
        title: const Text('Add verified engine hours'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(labelText: 'Engine hours'),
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
                : const Text('Save verified reading'),
          ),
        ],
      ),
    );
  }
}
