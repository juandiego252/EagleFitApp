import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class Sensorservice {
  StreamSubscription<StepCount>? _stepCountSubscription;
  StreamSubscription<Position>? _positionSubscription;

  int _initialSteps = 0;
  int _currentSteps = 0;
  double _totalDistance = 0.0;
  Position? _lastPosition;

  int get steps => _currentSteps - _initialSteps;
  double get distance => _totalDistance;

  Future<bool> requestPermissions() async {
    PermissionStatus activityStatus = await Permission.activityRecognition.status;
    if (!activityStatus.isGranted) {
      activityStatus = await Permission.activityRecognition.request();
    }

    PermissionStatus locationStatus = await Permission.locationWhenInUse.status;
    if (!locationStatus.isGranted) {
      locationStatus = await Permission.locationWhenInUse.request();
    }

    final allGranted = activityStatus.isGranted && locationStatus.isGranted;

    if (activityStatus.isPermanentlyDenied ||
        locationStatus.isPermanentlyDenied) {
      await openAppSettings();
    }

    return allGranted;
  }

  Future<void> startTracking() async {
    _initialSteps = _currentSteps;
    _totalDistance = 0.0;
    _lastPosition = null;

    _stepCountSubscription = Pedometer.stepCountStream.listen(
      (StepCount event) {
        if (_initialSteps == 0) {
          _initialSteps = event.steps;
        }
        _currentSteps = event.steps;
      },
      onError: (error) {
        print('Error en pedometer: $error');
      },
    );

    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen((Position position) {
          if (_lastPosition != null) {
            final distance = Geolocator.distanceBetween(
              _lastPosition!.latitude,
              _lastPosition!.longitude,
              position.latitude,
              position.longitude,
            );
            _totalDistance += distance;
          }
          _lastPosition = position;
        });
  }

  Future<void> stopTracking() async {
    await _stepCountSubscription?.cancel();
    await _positionSubscription?.cancel();
    _stepCountSubscription = null;
    _positionSubscription = null;
  }

  void reset() {
    _initialSteps = 0;
    _currentSteps = 0;
    _totalDistance = 0.0;
    _lastPosition = null;
  }
}
