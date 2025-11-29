import 'package:eaglefit_app/model/activities/activities_response.dart';
import 'package:eaglefit_app/services/activities/activities_service.dart';
import 'package:eaglefit_app/widgets/activities/metric_card.dart';
import 'package:flutter/material.dart';

class TodaySummaryCard extends StatefulWidget {
  const TodaySummaryCard({super.key});

  @override
  State<TodaySummaryCard> createState() => _TodaySummaryCardState();
}

class _TodaySummaryCardState extends State<TodaySummaryCard> {
  final ActivitiesService _activitiesService = ActivitiesService();
  ActivitiesResponse? _activities;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final activities = await _activitiesService.getActivities(period: 'day');

      setState(() {
        _activities = activities;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Resumen de hoy',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (_isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _loadActivities,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Center(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Error al cargar datos',
                        style: TextStyle(color: Colors.red[700]),
                      ),
                      TextButton(
                        onPressed: _loadActivities,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              else if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else
                _buildMetrics(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    if (_activities == null) return const SizedBox.shrink();

    // Convertir distancia de metros a kilómetros
    final distanceKm = (_activities!.totalDistance / 1000).toStringAsFixed(1);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                title: 'Pasos',
                value: _activities!.totalSteps.toString(),
                subtitle: 'Meta: 10.000',
                color: Colors.orange,
                icon: Icons.directions_walk,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Calorías',
                value: _activities!.totalCalories.toString(),
                subtitle: 'Quemadas',
                color: Colors.green,
                icon: Icons.local_fire_department,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                title: 'Distancia',
                value: distanceKm,
                subtitle: 'Kilómetros',
                color: Colors.blue,
                icon: Icons.straighten,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Actividades',
                value: _activities!.totalActivities.toString(),
                subtitle: 'Realizadas',
                color: Colors.purple,
                icon: Icons.fitness_center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
