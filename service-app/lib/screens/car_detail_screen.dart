import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/car.dart';
import '../models/record_source.dart';
import '../models/service_event.dart';
import '../models/timeline_item.dart';
import '../services/api_client.dart';

class CarDetailScreen extends StatefulWidget {
  const CarDetailScreen({super.key, required this.carId});

  final String carId;

  @override
  State<CarDetailScreen> createState() => _CarDetailScreenState();
}

class _CarDetailScreenState extends State<CarDetailScreen> {
  late ApiClient _api;
  Car? _car;
  List<TimelineItem> _timeline = [];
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
      final car = await _api.getBusinessCar(widget.carId);
      final timeline = await _api.getBusinessTimeline(widget.carId);
      if (!mounted) return;
      setState(() {
        _car = car;
        _timeline = timeline;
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
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Car')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _car == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Car')),
        body: Center(child: Text(_error ?? 'Car not found')),
      );
    }
    final car = _car!;
    return Scaffold(
      appBar: AppBar(
        title: Text(car.displayName),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VIN: ${car.vin}'),
                    const SizedBox(height: 8),
                    Text('Owner: ${car.userId}'),
                    Text('Initial odometer: ${car.initialOdometerKm} km'),
                    Text(
                        'Initial engine hours: ${car.initialEngineHours ?? '-'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context
                        .push('/cars/${car.id}/service')
                        .then((_) => _load()),
                    icon: const Icon(Icons.build),
                    label: const Text('Add verified service'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => context
                  .push('/cars/${car.id}/engine-hours')
                  .then((_) => _load()),
              icon: const Icon(Icons.speed),
              label: const Text('Add verified engine hours'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (_timeline.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No records yet.'),
              )
            else
              ..._timeline.map((item) => _TimelineTile(item: item)),
          ],
        ),
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.item});

  final TimelineItem item;

  String _serviceTypeLabel(ServiceEventType type) {
    switch (type) {
      case ServiceEventType.oilChange:
        return 'Oil change';
      case ServiceEventType.tireChange:
        return 'Tire change';
      case ServiceEventType.repair:
        return 'Repair';
      case ServiceEventType.partReplacement:
        return 'Part replacement';
      case ServiceEventType.inspection:
        return 'Inspection';
      case ServiceEventType.other:
        return 'Other';
    }
  }

  String _sourceLabel() {
    switch (item.source) {
      case RecordSource.user:
        return 'Owner-reported';
      case RecordSource.device:
        return 'Device-reported';
      case RecordSource.service:
        return 'Business-verified';
    }
  }

  @override
  Widget build(BuildContext context) {
    final date =
        '${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}';
    final title = item.kind == 'service_event'
        ? (item.event != null
            ? _serviceTypeLabel(item.event!.type)
            : 'Service event')
        : '${item.reading?.value.toStringAsFixed(1) ?? '-'} hours';
    final subtitle = item.kind == 'service_event'
        ? '${item.event?.odometerKm ?? 0} km'
        : 'Engine hours reading';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$date · $subtitle'),
            if (item.event?.description case final description?
                when description.isNotEmpty)
              Text(description),
            Text(
              _sourceLabel(),
              style: TextStyle(
                fontSize: 12,
                color: item.source == RecordSource.service
                    ? Colors.green.shade700
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
