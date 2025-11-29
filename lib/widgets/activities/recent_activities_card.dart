import 'package:eaglefit_app/widgets/activities/activity_item.dart';
import 'package:flutter/material.dart';

class RecentActivitiesCard extends StatelessWidget {
  const RecentActivitiesCard({super.key});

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
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Actividades Recientes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(onPressed: () {}, child: const Text('Ver todas')),
                ],
              ),
              const SizedBox(height: 16),
              const ActivityItem(
                icon: Icons.directions_run,
                iconColor: Colors.orange,
                title: 'Carrera Matutina',
                subtitle: '5.2 km • 32 min • 245 cal',
                time: 'Hoy 7:30',
              ),
              const SizedBox(height: 12),
              const ActivityItem(
                icon: Icons.directions_walk,
                iconColor: Colors.blue,
                title: 'Caminata',
                subtitle: '2.1 km • 25 min • 89 cal',
                time: 'Ayer 18:45',
              ),
              const SizedBox(height: 12),
              const ActivityItem(
                icon: Icons.fitness_center,
                iconColor: Colors.green,
                title: 'Entrenamiento',
                subtitle: '45 min • 312 cal',
                time: 'Ayer 16:20',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
