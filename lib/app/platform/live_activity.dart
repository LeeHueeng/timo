import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LiveActivity {
  static const MethodChannel _channel = MethodChannel('timo/live_activity');

  static bool get _isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static Future<void> start({
    required String goalId,
    required String goalName,
    required DateTime startedAt,
  }) async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('start', {
        'goalId': goalId,
        'goalName': goalName,
        'startedAt': startedAt.toIso8601String(),
      });
    } catch (_) {
      // iOS 16.1 미만 / 확장 미설치 등에서 안전하게 무시
    }
  }

  static Future<void> update({required String goalName}) async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('update', {'goalName': goalName});
    } catch (_) {}
  }

  static Future<void> stop() async {
    if (!_isIOS) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }
}
