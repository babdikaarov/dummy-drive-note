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
  late ApiClient _api;
  List<Car> _cars = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _api = ApiClient();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _api = ApiClient();
      final list = await _api.listCars();
      if (!mounted) return;
      setState(() {
        _cars = list;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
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
        title: const Text('KZRN'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/settings');
              await _load();
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _body(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/cars/add').then((_) => _load()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'API: ${AppSettings.instance.apiBaseUrl}\nUser: ${AppSettings.instance.userId}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_cars.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'No cars yet. Add your first car to start your diary.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'API: ${AppSettings.instance.apiBaseUrl}\nUser: ${AppSettings.instance.userId}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.push('/cars/add').then((_) => _load()),
                icon: const Icon(Icons.add),
                label: const Text('Add car'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _cars.length,
        itemBuilder: (context, i) {
          final car = _cars[i];
          return Card(
            child: ListTile(
              title: Text(car.displayName),
              subtitle: Text('VIN: ${car.vin}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/cars/${car.id}').then((_) => _load()),
            ),
          );
        },
      ),
    );
  }
}
