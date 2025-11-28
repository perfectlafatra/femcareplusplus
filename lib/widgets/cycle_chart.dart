// femcare_plus/lib/widgets/cycle_chart.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/cycle_model.dart';
import '../styles/app_colors.dart';

class CycleChart extends StatelessWidget {
  final List<CycleModel> cycles;

  const CycleChart({super.key, required this.cycles});

  @override
  Widget build(BuildContext context) {
    if (cycles.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bar_chart,
                size: 48,
                color: AppColors.textLight,
              ),
              SizedBox(height: 8),
              Text(
                'Aucune donnée de cycle disponible',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Ajoutez des cycles pour voir les graphiques',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ CORRECTION : Calcul des données robuste
    final spots = _calculateChartData(cycles);
    final maxSymptoms = spots.isNotEmpty
        ? spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ CORRECTION : En-tête du graphique
          const Text(
            'Évolution des symptômes par cycle',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${cycles.length} cycle(s) analysé(s)',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // ✅ CORRECTION : Graphique avec gestion d'erreur
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                // ✅ CORRECTION : Grille améliorée
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  drawHorizontalLine: true,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.borderLight,
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    return FlLine(
                      color: AppColors.borderLight,
                      strokeWidth: 1,
                    );
                  },
                ),

                // ✅ CORRECTION : Titres améliorés
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < cycles.length && value.toInt() >= 0) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'C${value.toInt() + 1}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),

                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // ✅ CORRECTION : Bordure améliorée
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                ),

                // ✅ CORRECTION : Ligne de graphique améliorée avec .withAlpha()
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withAlpha(76), // ✅ CORRECTION : 0.3 * 255 ≈ 76
                          AppColors.primary.withAlpha(25), // ✅ CORRECTION : 0.1 * 255 ≈ 25
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ],

                // ✅ CORRECTION : Plages Y dynamiques
                minY: 0,
                maxY: maxSymptoms > 0 ? maxSymptoms + 1 : 5,
                minX: 0,
                maxX: cycles.length > 1 ? (cycles.length - 1).toDouble() : 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ CORRECTION : Méthode de calcul robuste des données
  List<FlSpot> _calculateChartData(List<CycleModel> cycles) {
    try {
      return cycles.asMap().entries.map((entry) {
        final cycle = entry.value;
        final symptomsCount = cycle.symptoms.length.toDouble();

        return FlSpot(
          entry.key.toDouble(),
          symptomsCount,
        );
      }).toList();
    } catch (e) {
      debugPrint('❌ Erreur calcul données graphique: $e');
      return [];
    }
  }
}