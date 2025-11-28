// femcare_plus/lib/services/cycle_prediction_service.dart
import 'package:flutter/foundation.dart';
import '../models/cycle_model.dart' as model;
import '../utils/cycle_calculations.dart';
import '../constants/cycle_defaults.dart';
import '../services/api_service.dart';

/// Service dédié aux prédictions de cycle menstruel basées sur l'historique des cycles.
class CyclePredictionService {
  final ApiService _apiService;

  CyclePredictionService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Prédit la prochaine période menstruelle (réaliste)
  Future<DateTime?> predictNextPeriod({
    required String userId,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      List<model.CycleModel> finalCycles = cycles ?? [];

      if (finalCycles.isEmpty) {
        finalCycles = await _apiService.getCycles(userId);
      }

      if (finalCycles.isEmpty) {
        debugPrint('ℹ️ Aucun cycle trouvé - Impossible de prédire');
        return null;
      }

      finalCycles.sort((a, b) => b.startDate.compareTo(a.startDate));

      // Utiliser seulement les cycles complets pour la prédiction
      final completeCycles = finalCycles.where((cycle) => cycle.endDate != null).toList();

      if (completeCycles.isEmpty) {
        debugPrint('ℹ️ Aucun cycle complet trouvé');
        return null;
      }

      final averageLength = CycleCalculations.calculateAverageCycleLength(completeCycles);
      final lastCycle = completeCycles.first;

      return CycleCalculations.predictNextPeriod(lastCycle.startDate, averageLength.round());
    } catch (e) {
      debugPrint('❌ Erreur lors de la prédiction de la prochaine période: $e');
      return null;
    }
  }

  /// Prédit la fenêtre fertile (réaliste)
  Future<List<DateTime>> predictFertileWindow({
    required String userId,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      final nextPeriod = await predictNextPeriod(userId: userId, cycles: cycles);
      if (nextPeriod == null) return [];

      List<model.CycleModel> finalCycles = cycles ?? [];
      if (finalCycles.isEmpty) finalCycles = await _apiService.getCycles(userId);

      final completeCycles = finalCycles.where((cycle) => cycle.endDate != null).toList();
      if (completeCycles.isEmpty) return [];

      final averageLength = CycleCalculations.calculateAverageCycleLength(completeCycles);
      final fertileWindowMap = CycleCalculations.calculateFertileWindow(nextPeriod, averageLength.round());

      final fertileStart = fertileWindowMap['fertileStart']!;
      final fertileEnd = fertileWindowMap['fertileEnd']!;

      final fertileWindow = <DateTime>[];
      DateTime currentDay = fertileStart;

      while (currentDay.isBefore(fertileEnd) || currentDay.isAtSameMomentAs(fertileEnd)) {
        fertileWindow.add(DateTime(currentDay.year, currentDay.month, currentDay.day));
        currentDay = currentDay.add(const Duration(days: 1));
      }

      debugPrint('✅ Fenêtre fertile prédite: ${fertileWindow.length} jours (${fertileStart.toLocal()} à ${fertileEnd.toLocal()})');
      return fertileWindow;
    } catch (e) {
      debugPrint('❌ Erreur lors de la prédiction de la fenêtre fertile: $e');
      return [];
    }
  }

  /// Prédit le jour d'ovulation (réaliste)
  Future<DateTime?> predictOvulation({
    required String userId,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      final nextPeriod = await predictNextPeriod(userId: userId, cycles: cycles);
      if (nextPeriod == null) return null;

      final ovulationDay = nextPeriod.subtract(const Duration(days: CycleDefaults.lutealPhaseLength));

      // Vérifier que l'ovulation n'est pas dans le passé récent
      final today = DateTime.now();
      if (ovulationDay.isBefore(today.subtract(const Duration(days: 2)))) {
        debugPrint('⚠️ L\'ovulation prédite est dans le passé');
        return null;
      }

      return ovulationDay;
    } catch (e) {
      debugPrint('❌ Erreur lors de la prédiction de l\'ovulation: $e');
      return null;
    }
  }

  /// Évalue la régularité des cycles (réaliste)
  Future<double> assessCycleRegularity({
    required String userId,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      List<model.CycleModel> finalCycles = cycles ?? [];
      if (finalCycles.isEmpty) finalCycles = await _apiService.getCycles(userId);

      // Seulement les cycles complets
      final completeCycles = finalCycles.where((cycle) => cycle.endDate != null).toList();

      if (completeCycles.length < 3) return 0.0;

      completeCycles.sort((a, b) => a.startDate.compareTo(b.startDate));

      double totalVariation = 0.0;
      int variationCount = 0;

      for (int i = 1; i < completeCycles.length; i++) {
        final variation = (completeCycles[i].calculatedLength - completeCycles[i - 1].calculatedLength).abs();
        totalVariation += variation;
        variationCount++;
      }

      final averageVariation = totalVariation / variationCount;
      final regularityScore = (1 - (averageVariation / CycleDefaults.averageCycleLength)) * 100;
      return regularityScore.clamp(0.0, 100.0);
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'évaluation de la régularité: $e');
      return 0.0;
    }
  }

  /// Génère des insights personnalisés (réalistes)
  Future<List<String>> generateInsights({
    required String userId,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      List<model.CycleModel> finalCycles = cycles ?? [];
      if (finalCycles.isEmpty) finalCycles = await _apiService.getCycles(userId);

      final insights = <String>[];
      if (finalCycles.isEmpty) {
        insights.add('Commencez à enregistrer vos cycles pour obtenir des insights personnalisés.');
        return insights;
      }

      final completeCycles = finalCycles.where((cycle) => cycle.endDate != null).toList();

      if (completeCycles.length < 3) {
        insights.add('Enregistrez au moins 3 cycles complets pour des insights détaillés.');
        return insights;
      }

      final regularity = await assessCycleRegularity(userId: userId, cycles: completeCycles);
      if (regularity > 80) {
        insights.add('Vos cycles sont très réguliers ! (${regularity.round()}%)');
      } else if (regularity > 60) {
        insights.add('Vos cycles sont assez réguliers (${regularity.round()}%)');
      } else {
        insights.add('Vos cycles présentent des variations. Consultez un professionnel si cela vous inquiète.');
      }

      final averageLength = CycleCalculations.calculateAverageCycleLength(completeCycles);
      if (averageLength >= 21 && averageLength <= 35) {
        insights.add('Votre cycle moyen de ${averageLength.round()} jours est dans la normale.');
      } else {
        insights.add('Votre cycle moyen de ${averageLength.round()} jours peut nécessiter une attention médicale.');
      }

      final cyclesWithSymptoms = completeCycles.where((c) => c.symptoms.isNotEmpty).length;
      if (cyclesWithSymptoms > completeCycles.length * 0.7) {
        insights.add('Vous enregistrez régulièrement des symptômes - excellent pour le suivi !');
      }

      if (insights.isEmpty) {
        insights.add('Continuez à enregistrer vos cycles pour obtenir des insights plus détaillés.');
      }

      return insights;
    } catch (e) {
      debugPrint('❌ Erreur lors de la génération d\'insights: $e');
      return ['Impossible de générer des insights pour le moment.'];
    }
  }

  /// Vérifie si une date est dans la fenêtre fertile (réaliste)
  Future<bool> isFertileDay({
    required String userId,
    required DateTime date,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      final fertileWindow = await predictFertileWindow(userId: userId, cycles: cycles);
      final targetDate = DateTime(date.year, date.month, date.day);

      return fertileWindow.any((day) =>
      day.year == targetDate.year &&
          day.month == targetDate.month &&
          day.day == targetDate.day);
    } catch (e) {
      debugPrint('❌ Erreur lors de la vérification du jour fertile: $e');
      return false;
    }
  }

  /// Calcule la probabilité de grossesse (réaliste)
  Future<int> calculatePregnancyProbability({
    required String userId,
    required DateTime date,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      List<model.CycleModel> finalCycles = cycles ?? [];
      if (finalCycles.isEmpty) finalCycles = await _apiService.getCycles(userId);

      final completeCycles = finalCycles.where((cycle) => cycle.endDate != null).toList();
      if (completeCycles.isEmpty) return 0;

      final averageLength = CycleCalculations.calculateAverageCycleLength(completeCycles).round();
      final lastCycle = completeCycles.first;

      return CycleCalculations.calculatePregnancyProbability(date, lastCycle.startDate, averageLength);
    } catch (e) {
      debugPrint('❌ Erreur lors du calcul de la probabilité de grossesse: $e');
      return 0;
    }
  }

  /// Prédit les dates des 3 prochains cycles (réaliste)
  Future<List<DateTime>> predictNextThreeCycles({
    required String userId,
    List<model.CycleModel>? cycles,
  }) async {
    try {
      List<model.CycleModel> finalCycles = cycles ?? [];
      if (finalCycles.isEmpty) finalCycles = await _apiService.getCycles(userId);

      final completeCycles = finalCycles.where((cycle) => cycle.endDate != null).toList();
      if (completeCycles.isEmpty) return [];

      final averageLength = CycleCalculations.calculateAverageCycleLength(completeCycles);
      final lastCycle = completeCycles.first;

      final predictions = <DateTime>[];
      DateTime currentStart = lastCycle.startDate;

      for (int i = 0; i < 3; i++) {
        currentStart = currentStart.add(Duration(days: averageLength.round()));
        predictions.add(currentStart);
      }

      return predictions;
    } catch (e) {
      debugPrint('❌ Erreur lors de la prédiction des prochains cycles: $e');
      return [];
    }
  }

  /// Vérifie la validité des données pour les prédictions
  static bool hasEnoughDataForPrediction(List<model.CycleModel> cycles) {
    final completeCycles = cycles.where((cycle) => cycle.endDate != null).toList();
    return completeCycles.length >= 3;
  }

  /// Obtient le statut de prédiction
  static String getPredictionStatus(List<model.CycleModel> cycles) {
    final completeCycles = cycles.where((cycle) => cycle.endDate != null).toList();

    if (completeCycles.isEmpty) {
      return 'Aucune donnée';
    } else if (completeCycles.length < 3) {
      return 'Données insuffisantes';
    } else {
      return 'Prédictions disponibles';
    }
  }
}