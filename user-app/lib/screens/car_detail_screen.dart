import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/car.dart';
import '../models/service_event.dart';
import '../models/timeline_item.dart';
import '../services/api_client.dart';

enum QrTemplate { resale, serviceDesk, private }

enum TimelineFilter { all, serviceEvents, engineHours }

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
  QrTemplate _template = QrTemplate.resale;
  TimelineFilter _timelineFilter = TimelineFilter.all;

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
      final car = await _api.getCar(widget.carId);
      final timeline = await _api.getTimeline(widget.carId);
      if (!mounted) return;
      setState(() {
        _car = car;
        _timeline = timeline;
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

  String _qrPayload(Car car) {
    final payload = switch (_template) {
      QrTemplate.resale => {
          'type': 'resale',
          'car_id': car.id,
          'make': car.make,
          'model': car.model,
          'year': car.year,
        },
      QrTemplate.serviceDesk => {
          'type': 'service_desk',
          'car_id': car.id,
          'vin': car.vin,
          'make': car.make,
          'model': car.model,
          'year': car.year,
        },
      QrTemplate.private => {
          'type': 'private',
          'car_id': car.id,
        },
    };
    return jsonEncode(payload);
  }

  List<TimelineItem> _filteredTimeline() {
    switch (_timelineFilter) {
      case TimelineFilter.all:
        return _timeline;
      case TimelineFilter.serviceEvents:
        return _timeline.where((item) => item.kind == 'service_event').toList();
      case TimelineFilter.engineHours:
        return _timeline.where((item) => item.kind == 'engine_hours').toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
            title: const Text('Car'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _car == null) {
      return Scaffold(
        appBar: AppBar(
            title: const Text('Car'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error ?? 'Car not found', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: () => context.pop(), child: const Text('Back')),
              ],
            ),
          ),
        ),
      );
    }

    final car = _car!;
    final qrPayload = _qrPayload(car);
    final filteredTimeline = _filteredTimeline();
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
                    Text(car.vin,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text('Odometer: ${car.initialOdometerKm} km'),
                    if (car.initialEngineHours != null)
                      Text(
                          'Engine hours: ${car.initialEngineHours!.toStringAsFixed(1)}'),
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
                        .push('/cars/${widget.carId}/log-service')
                        .then((_) => _load()),
                    icon: const Icon(Icons.build),
                    label: const Text('Log service'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context
                        .push('/cars/${widget.carId}/log-engine-hours')
                        .then((_) => _load()),
                    icon: const Icon(Icons.speed),
                    label: const Text('Log engine hours'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Car QR',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<QrTemplate>(
              value: _template,
              decoration: const InputDecoration(labelText: 'Template'),
              items: const [
                DropdownMenuItem(
                    value: QrTemplate.resale, child: Text('Resale view')),
                DropdownMenuItem(
                    value: QrTemplate.serviceDesk,
                    child: Text('Service desk view')),
                DropdownMenuItem(
                    value: QrTemplate.private, child: Text('Private lookup')),
              ],
              onChanged: (value) =>
                  setState(() => _template = value ?? QrTemplate.resale),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose what a scan reveals. Resale shares basic profile, service desk shares VIN + car identity, private shares only the internal car lookup id.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Center(
                child: QrImageView(
                    data: qrPayload, version: QrVersions.auto, size: 180)),
            const SizedBox(height: 12),
            SelectableText(
              qrPayload,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            const Text('Timeline',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<TimelineFilter>(
              segments: const [
                ButtonSegment(value: TimelineFilter.all, label: Text('All')),
                ButtonSegment(
                    value: TimelineFilter.serviceEvents,
                    label: Text('Service')),
                ButtonSegment(
                    value: TimelineFilter.engineHours, label: Text('Hours')),
              ],
              selected: {_timelineFilter},
              onSelectionChanged: (selection) {
                setState(() => _timelineFilter = selection.first);
              },
            ),
            const SizedBox(height: 12),
            if (filteredTimeline.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No history entries yet.'),
              )
            else
              ...filteredTimeline.map((item) => _TimelineTile(item: item)),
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
              item.isUserRecorded
                  ? 'Recorded by you'
                  : 'Recorded by business/device',
              style: TextStyle(
                fontSize: 12,
                color:
                    item.isUserRecorded ? Colors.grey : Colors.green.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
