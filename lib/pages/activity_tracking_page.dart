import 'dart:async';

import 'package:eaglefit_app/model/activities/activities_request.dart';
import 'package:eaglefit_app/services/activities/activities_service.dart';
import 'package:eaglefit_app/services/sensors/sensor_service.dart';
import 'package:eaglefit_app/utils/activity_type.dart';
import 'package:flutter/material.dart';

class ActivityTrackingPage extends StatefulWidget {
  final ActivityType activityType;

  const ActivityTrackingPage({super.key, required this.activityType});

  @override
  State<StatefulWidget> createState() => _ActivityTrackingPageState();
}

class _ActivityTrackingPageState extends State<ActivityTrackingPage> {
  final Sensorservice _sensorService = Sensorservice();
  final ActivitiesService _activitiesService = ActivitiesService();

  Timer? _timer;
  int _seconds = 0;
  bool _isTracking = false;
  bool _isSaving = false;
  DateTime? _startTime;
  bool _permissionsGranted = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final granted = await _sensorService.requestPermissions();
    setState(() {
      _permissionsGranted = granted;
    });

    if (!granted) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Permisos requeridos'),
            content: const Text(
              'Esta aplicación necesita acceso a tu actividad física y ubicación para rastrear tus entrenamientos.\n\n'
              '¿Deseas conceder los permisos?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  final newPermission = await _sensorService
                      .requestPermissions();
                  setState(() {
                    _permissionsGranted = newPermission;
                  });
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _startTracking() async {
    if (!_permissionsGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes conceder los permisos para iniciar'),
          backgroundColor: Colors.orange,
        ),
      );
      await _requestPermissions();
      return;
    }

    setState(() {
      _isTracking = true;
      _startTime = DateTime.now();
      _seconds = 0;
    });

    await _sensorService.startTracking();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
      });
    });
  }

  Future<void> _stopTracking() async {
    _timer?.cancel();
    await _sensorService.stopTracking();

    if (_startTime == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final request = ActivitiesRequest(
        activityType: widget.activityType.apiValue,
        distance: _sensorService.distance > 0 ? _sensorService.distance : null,
        duration: _seconds,
        steps: _sensorService.steps > 0 ? _sensorService.steps : null,
        endDateTime: DateTime.now(),
        startDateTime: _startTime!,
      );

      await _activitiesService.createActivity(request);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Actividad guardada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSaving = false;
        _isTracking = false;
      });
    }
  }

  String _formatDuration(int seconds) {
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sensorService.stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.activityType.displayName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Cronómetro mejorado
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade50, Colors.blue.shade100],
                    ),
                    border: Border.all(color: Colors.blue, width: 6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatDuration(_seconds),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                            letterSpacing: 2,
                          ),
                        ),
                        if (_isTracking)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'En progreso',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 48),

                // Métricas mejoradas
                if (_isTracking) ...[
                  _buildMetricCard(
                    icon: Icons.directions_walk,
                    label: 'Pasos',
                    value: _sensorService.steps.toString(),
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricCard(
                    icon: Icons.straighten,
                    label: 'Distancia',
                    value:
                        '${(_sensorService.distance / 1000).toStringAsFixed(2)} km',
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricCard(
                    icon: Icons.speed,
                    label: 'Ritmo',
                    value: _calculatePace(),
                    color: Colors.purple,
                  ),
                  const SizedBox(height: 48),
                ],

                // Botones mejorados
                if (_isSaving)
                  const CircularProgressIndicator()
                else if (!_isTracking)
                  ElevatedButton(
                    onPressed: _startTracking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 64,
                        vertical: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 8,
                      shadowColor: Colors.green.withOpacity(0.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_arrow, size: 36),
                        SizedBox(width: 12),
                        Text(
                          'Iniciar',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: _stopTracking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 64,
                        vertical: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 8,
                      shadowColor: Colors.red.withOpacity(0.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stop, size: 36),
                        SizedBox(width: 12),
                        Text(
                          'Finalizar',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _calculatePace() {
    if (_seconds == 0 || _sensorService.distance == 0) {
      return '0:00 min/km';
    }
    final distanceKm = _sensorService.distance / 1000;
    final paceMinutes = (_seconds / 60) / distanceKm;
    final minutes = paceMinutes.floor();
    final seconds = ((paceMinutes - minutes) * 60).floor();
    return '$minutes:${seconds.toString().padLeft(2, '0')} min/km';
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 32, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
