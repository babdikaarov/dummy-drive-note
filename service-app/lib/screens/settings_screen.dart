import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _apiController;
  late final TextEditingController _businessController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _apiController =
        TextEditingController(text: AppSettings.instance.apiBaseUrl);
    _businessController =
        TextEditingController(text: AppSettings.instance.businessId);
  }

  @override
  void dispose() {
    _apiController.dispose();
    _businessController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await AppSettings.instance.save(
      apiBaseUrl: _apiController.text.trim(),
      businessId: _businessController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _apiController,
            decoration: const InputDecoration(
              labelText: 'API base URL',
              hintText: 'http://localhost:8080',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _businessController,
            decoration: const InputDecoration(
              labelText: 'Business ID',
              hintText: 'demo-service-center',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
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
    );
  }
}
