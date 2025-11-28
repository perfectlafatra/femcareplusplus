import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/cycle_provider.dart';
import '../styles/app_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scaleAnimation =
        Tween<double>(begin: 0.85, end: 1.0).animate(_fadeAnimation);

    // Démarre l’animation au chargement
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cycleProvider = Provider.of<CycleProvider>(context);
    final cycles = cycleProvider.cycles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: cycles.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucune statistique disponible',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des cycles pour voir les statistiques',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildCycleStats(cycles),
            const SizedBox(height: 20),
            _buildSymptomsStats(cycles),
            const SizedBox(height: 20),
            _buildRegularityStats(cycles),
          ],
        ),
      ),
    );
  }

  // --- Statistiques des cycles ---
  Widget _buildCycleStats(List<dynamic> cycles) {
    final totalCycles = cycles.length;
    final averageLength =
        cycles.map((c) => c.length).reduce((a, b) => a + b) / totalCycles;
    final minLength = cycles.map((c) => c.length).reduce((a, b) => a < b ? a : b);
    final maxLength = cycles.map((c) => c.length).reduce((a, b) => a > b ? a : b);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 Statistiques des Cycles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatRow('Nombre de cycles', totalCycles.toString()),
            _buildStatRow('Durée moyenne', '${averageLength.round()} jours'),
            _buildStatRow('Durée minimum', '$minLength jours'),
            _buildStatRow('Durée maximum', '$maxLength jours'),
          ],
        ),
      ),
    );
  }

  // --- Symptômes les plus fréquents ---
  Widget _buildSymptomsStats(List<dynamic> cycles) {
    final symptomCount = <String, int>{};

    for (final cycle in cycles) {
      for (final symptom in cycle.symptoms) {
        symptomCount[symptom] = (symptomCount[symptom] ?? 0) + 1;
      }
    }

    final sortedSymptoms = symptomCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedSymptoms.isEmpty) {
      return const Card(
        elevation: 3,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Aucun symptôme enregistré',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🩺 Symptômes les plus fréquents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...sortedSymptoms.take(5).map(
                  (entry) =>
                  _buildStatRow(entry.key, '${entry.value} occurrence(s)'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Régularité avec Pie Chart animé ---
  Widget _buildRegularityStats(List<dynamic> cycles) {
    if (cycles.length < 3) {
      return const Card(
        elevation: 3,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Pas assez de données pour analyser la régularité (minimum 3 cycles).',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ),
      );
    }

    int regularCount = 0;
    final averageLength =
        cycles.map((c) => c.length).reduce((a, b) => a + b) / cycles.length;

    for (int i = 1; i < cycles.length; i++) {
      final diff = (cycles[i].length - cycles[i - 1].length).abs();
      if (diff <= 3) regularCount++;
    }

    final irregularCount = (cycles.length - 1) - regularCount;
    final regularity = (regularCount / (cycles.length - 1)) * 100;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📊 Régularité des Cycles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatRow('Durée moyenne', '${averageLength.round()} jours'),
            _buildStatRow('Régularité', '${regularity.round()}%'),
            _buildStatRow('Cycles réguliers', '$regularCount/${cycles.length - 1}'),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: [
                        PieChartSectionData(
                          value: regularCount.toDouble(),
                          color: Colors.green,
                          title: 'Réguliers\n${regularity.round()}%',
                          radius: 80,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        PieChartSectionData(
                          value: irregularCount.toDouble(),
                          color: Colors.redAccent,
                          title: 'Irréguliers\n${(100 - regularity).round()}%',
                          radius: 70,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  // --- Légende colorée ---
  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(Colors.green, 'Réguliers'),
        const SizedBox(width: 20),
        _buildLegendItem(Colors.redAccent, 'Irréguliers'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  // --- Ligne d'affichage ---
  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(flex: 2, child: Text(label, style: const TextStyle(fontSize: 14))),
          Flexible(
            flex: 1,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
