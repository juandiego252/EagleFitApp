import 'package:flutter/material.dart';

class BarChartItem extends StatelessWidget {
  final String label;
  final int value;
  final double maxValue;
  final bool isToday;
  final bool isHighlighted;

  const BarChartItem({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.isToday,
    required this.isHighlighted,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = value / maxValue;
    Color barColor;

    if (isHighlighted) {
      barColor = Colors.green;
    } else if (isToday) {
      barColor = Colors.blue;
    } else {
      barColor = Colors.grey.shade400;
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 150 * percentage,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
