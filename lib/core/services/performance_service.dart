import 'package:firebase_performance/firebase_performance.dart';

class PerformanceService {
  PerformanceService._();

  static final instance = PerformanceService._();
  final FirebasePerformance _performance = FirebasePerformance.instance;

  Future<void> initialize({required bool enableCollection}) async {
    await _performance.setPerformanceCollectionEnabled(enableCollection);
  }

  Future<T> trace<T>(
    String name,
    Future<T> Function() operation, {
    Map<String, String>? attributes,
  }) async {
    final trace = _performance.newTrace(name);
    attributes?.forEach(trace.putAttribute);
    await trace.start();
    try {
      return await operation();
    } finally {
      await trace.stop();
    }
  }
}
