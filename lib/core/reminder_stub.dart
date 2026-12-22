bool get supported => false;
Future<bool> allowed() async => false;
Future<bool> requestPermission() async => false;
Future<void> schedule(List<DateTime> times) async {}
Future<void> cancel() async {}
