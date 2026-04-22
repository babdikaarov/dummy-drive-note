enum RecordSource { user, device, service }

extension RecordSourceExt on RecordSource {
  String get apiValue {
    switch (this) {
      case RecordSource.user:
        return 'user';
      case RecordSource.device:
        return 'device';
      case RecordSource.service:
        return 'service';
    }
  }

  static RecordSource fromApi(String s) {
    switch (s) {
      case 'device':
        return RecordSource.device;
      case 'service':
        return RecordSource.service;
      default:
        return RecordSource.user;
    }
  }
}
