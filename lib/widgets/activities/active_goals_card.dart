import 'package:eaglefit_app/widgets/activities/goal_progress_item.dart';
import 'package:flutter/material.dart';

class ActiveGoalsCard extends StatelessWidget {
  const ActiveGoalsCard({super.key});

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
            children: const [
              Text(
                'Metas Activas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              GoalProgressItem(
                title: 'Pasos Diarios',
                current: 8547,
                target: 10000,
                unit: 'pasos',
                color: Colors.orange,
              ),
              SizedBox(height: 16),
              GoalProgressItem(
                title: 'Calorías Semanales',
                current: 1440,
                target: 2000,
                unit: 'calorías',
                color: Colors.green,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
