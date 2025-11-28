// femcare_plus/lib/screens/charts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cycle_provider.dart';
import '../widgets/cycle_chart.dart';
import '../styles/app_colors.dart';

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cycleProvider = Provider.of<CycleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Graphiques'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: cycleProvider.cycles.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucune donnée de cycle disponible',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des cycles pour voir les graphiques',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statistiques résumées
            _buildStatsSummary(cycleProvider),
            const SizedBox(height: 20),

            // Graphique
            const Text(
              'Évolution des symptômes par cycle',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: CycleChart(cycles: cycleProvider.cycles),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSummary(CycleProvider cycleProvider) {
    final cycles = cycleProvider.cycles;
    if (cycles.isEmpty) return const SizedBox();

    final totalCycles = cycles.length;

    // Calcul sécurisé de la longueur moyenne
    final totalLength = cycles.fold<int>(0, (sum, cycle) {
      final length = cycle.length ?? cycle.calculatedLength;
      return sum + length;
    });
    final averageLength = totalLength / totalCycles;

    // Calcul sécurisé du total des symptômes
    final totalSymptoms = cycles.fold<int>(0, (sum, cycle) {
      return sum + cycle.symptoms.length;
    });

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Cycles', totalCycles.toString()),
            _buildStatItem('Moyenne', '${averageLength.round()}j'),
            _buildStatItem('Symptômes', totalSymptoms.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}