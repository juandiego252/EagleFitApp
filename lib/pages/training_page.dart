import 'package:eaglefit_app/utils/activity_type.dart';
import 'package:eaglefit_app/pages/activity_tracking_page.dart';
import 'package:flutter/material.dart';

class TrainingPage extends StatelessWidget {
  const TrainingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Entrenamientos',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildActivityCard(
              context,
              activityType: ActivityType.running,
              icon: Icons.directions_run,
              color: Colors.orange,
            ),
            _buildActivityCard(
              context,
              activityType: ActivityType.walking,
              icon: Icons.directions_walk,
              color: Colors.green,
            ),
            _buildActivityCard(
              context,
              activityType: ActivityType.cycling,
              icon: Icons.directions_bike,
              color: Colors.blue,
            ),
            _buildActivityCard(
              context,
              activityType: ActivityType.gym,
              icon: Icons.fitness_center,
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(
    BuildContext context, {
    required ActivityType activityType,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ActivityTrackingPage(activityType: activityType),
            ),
          );

          // Si se guardó exitosamente, puedes actualizar datos
          if (result == true) {
            // Opcional: actualizar resumen en HomePage
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: 0.7), color],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 64, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                activityType.displayName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
