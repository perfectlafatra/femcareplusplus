//femcare_plus\lib\widgets\cycle_chart.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/cycle_model.dart';

class CycleChart extends StatelessWidget {
  final List<CycleModel> cycles;

  const CycleChart({super.key, required this.cycles});

  @override
  Widget build(BuildContext context) {
    if (cycles.isEmpty) {
      return const Center(
        child: Text(
          'Aucune donnée de cycle disponible',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true), // const supprimé
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < cycles.length) {
                  return Text('C${value.toInt() + 1}');
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles( // const supprimé
            sideTitles: SideTitles( // const supprimé
              showTitles: true,
              reservedSize: 40,
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade300),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: cycles.asMap().entries.map((entry) {
              return FlSpot(
                  entry.key.toDouble(),
                  entry.value.symptoms.length.toDouble()
              );
            }).toList(),
            isCurved: true,
            color: Colors.pink,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(show: true), // const supprimé
            belowBarData: BarAreaData(show: false),
          ),
        ],
        minY: 0,
      ),
    );
  }
}