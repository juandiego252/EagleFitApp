import 'package:eaglefit_app/widgets/activities/active_goals_card.dart';
import 'package:eaglefit_app/widgets/activities/header_section.dart';
import 'package:eaglefit_app/widgets/activities/recent_activities_card.dart';
import 'package:eaglefit_app/widgets/activities/today_summary_card.dart';
import 'package:eaglefit_app/widgets/activities/weekly_progress_card.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: const [
              HeaderSection(),
              SizedBox(height: 20),
              TodaySummaryCard(),
              SizedBox(height: 20),
              WeeklyProgressCard(),
              SizedBox(height: 20),
              RecentActivitiesCard(),
              SizedBox(height: 20),
              ActiveGoalsCard(),
            ],
          ),
        ),
      ),
    );
  }
}
