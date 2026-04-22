enum RecordSource { user, device, service }

extension RecordSourceExt on RecordSource {
  static RecordSource fromApi(String value) {
    switch (value) {
      case 'device':
        return RecordSource.device;
      case 'service':
        return RecordSource.service;
      default:
        return RecordSource.user;
    }
  }

  String get label {
    switch (this) {
      case RecordSource.user:
        return 'Owner-reported';
      case RecordSource.device:
        return 'Device-reported';
      case RecordSource.service:
        return 'Business-verified';
    }
  }
}
