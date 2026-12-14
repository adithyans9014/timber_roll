import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Motion sensor reading normalized for TimberRoll's physics controller.
class MotionSample {
  const MotionSample({
    required this.accelX,
    required this.accelY,
    required this.accelZ,
    required this.gyroY,
  });

  final double accelX;
  final double accelY;
  final double accelZ;
  final double gyroY;
}

/// Cross-platform bridge for motion sensors, optional Android mic blow/clap,
/// and tactile sound/haptic effects.
abstract class PlatformBridge {
  bool get supportsMotionSensors;
  bool get supportsMicSensor;
  Stream<MotionSample> get motionStream;
  Future<bool> hasSensorHardware();
  Future<bool> startMicMonitor({required bool requestPermission});
  Future<void> stopMicMonitor();
  Future<double> getMicLevel();
  Future<void> playTone({required int freqHz, int durationMs = 45});
  Future<void> vibratePulse({int durationMs = 25, int amplitude = 140});
  void dispose();
}

class NativePlatformBridge implements PlatformBridge {
  static const MethodChannel _channel =
      MethodChannel('com.adithyan.timber_roll/native');

  StreamController<MotionSample>? _motionController;
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  double _lastGyroY = 0.0;

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  bool get supportsMotionSensors => _isMobile;

  @override
  bool get supportsMicSensor =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<MotionSample> get motionStream {
    if (!_isMobile) {
      return const Stream<MotionSample>.empty();
    }
    _motionController ??= StreamController<MotionSample>.broadcast(
      onListen: _startMotionListeners,
      onCancel: _stopMotionListeners,
    );
    return _motionController!.stream;
  }

  void _startMotionListeners() {
    try {
      _gyroSub = gyroscopeEventStream(
        samplingPeriod: const Duration(milliseconds: 25),
      ).listen(
        (g) => _lastGyroY = g.y,
        onError: (_) {},
      );
      _accelSub = accelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 25),
      ).listen(
        (a) {
          _motionController?.add(
            MotionSample(
              accelX: a.x,
              accelY: a.y,
              accelZ: a.z,
              gyroY: _lastGyroY,
            ),
          );
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  void _stopMotionListeners() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _accelSub = null;
    _gyroSub = null;
  }

  @override
  Future<bool> hasSensorHardware() async {
    if (!supportsMicSensor) return _isMobile;
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('hasSensors');
      return (res?['accelerometer'] as bool?) ?? true;
    } catch (_) {
      return _isMobile;
    }
  }

  @override
  Future<bool> startMicMonitor({required bool requestPermission}) async {
    if (!supportsMicSensor) return false;
    try {
      var granted = await Permission.microphone.isGranted;
      if (!granted && requestPermission) {
        granted = (await Permission.microphone.request()).isGranted;
      }
      if (!granted) return false;
      final ok = await _channel.invokeMethod<bool>('startMicMonitor');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stopMicMonitor() async {
    if (!supportsMicSensor) return;
    try {
      await _channel.invokeMethod<void>('stopMicMonitor');
    } catch (_) {}
  }

  @override
  Future<double> getMicLevel() async {
    if (!supportsMicSensor) return 0.0;
    try {
      final level = await _channel.invokeMethod<double>('getMicLevel');
      return level ?? 0.0;
    } catch (_) {
      return 0.0;
    }
  }

  @override
  Future<void> playTone({required int freqHz, int durationMs = 45}) async {
    if (!supportsMicSensor) return;
    try {
      await _channel.invokeMethod<void>('playTone', {
        'freqHz': freqHz,
        'durationMs': durationMs,
      });
    } catch (_) {}
  }

  @override
  Future<void> vibratePulse({int durationMs = 25, int amplitude = 140}) async {
    if (!_isMobile) return;
    try {
      if (supportsMicSensor) {
        await _channel.invokeMethod<void>('vibratePulse', {
          'durationMs': durationMs,
          'amplitude': amplitude,
        });
      } else {
        await HapticFeedback.lightImpact();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopMotionListeners();
    _motionController?.close();
    _motionController = null;
    stopMicMonitor();
  }
}
