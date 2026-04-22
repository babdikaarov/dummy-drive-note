import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/car.dart';
import '../services/api_client.dart';
import '../services/app_settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  late ApiClient _api;
  Car? _car;
  bool _loading = false;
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

  String _extractCarId(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('{')) {
      final json = jsonDecode(trimmed) as Map<String, dynamic>;
      final value = json['car_id'];
      if (value is String && value.isNotEmpty) return value;
    }
    return trimmed;
  }

  Future<void> _lookup() async {
    setState(() {
      _loading = true;
      _error = null;
      _car = null;
    });
    try {
      _api = ApiClient();
      final carId = _extractCarId(_controller.text);
      final car = await _api.getBusinessCar(carId);
      if (!mounted) return;
      setState(() {
        _car = car;
        _loading = false;
      });
    } on FormatException {
      setState(() {
        _error = 'Invalid QR payload JSON';
        _loading = false;
      });
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KZRN Service'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/settings');
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Business: ${AppSettings.instance.businessId}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            'API: ${AppSettings.instance.apiBaseUrl}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          const Text(
            'Scan or paste the QR payload / car id to load the car profile for service.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'QR payload or car id',
              hintText: 'Paste JSON from the owner QR or the raw car id',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loading ? null : _lookup,
            icon: const Icon(Icons.search),
            label: Text(_loading ? 'Loading...' : 'Lookup car'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_car != null) ...[
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                title: Text(_car!.displayName),
                subtitle: Text('VIN: ${_car!.vin}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/cars/${_car!.id}'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
