// femcare_plus/lib/utils/cycle_calculations.dart
import 'package:flutter/foundation.dart';
import '../models/cycle_model.dart' as model;
import '../constants/cycle_defaults.dart';

/// Classe utilitaire pour les calculs liés au cycle menstruel
class CycleCalculations {
  /// Calcule la longueur d'un cycle en jours
  static int calculateCycleLength(DateTime startDate, DateTime? endDate) {
    if (endDate == null) {
      return CycleDefaults.averageCycleLength;
    }

    final length = endDate.difference(startDate).inDays;
    return length.clamp(CycleDefaults.minCycleLength, CycleDefaults.maxCycleLength);
  }

  /// Calcule la longueur moyenne des cycles
  static double calculateAverageCycleLength(List<model.CycleModel> cycles) {
    if (cycles.isEmpty) {
      return CycleDefaults.averageCycleLength.toDouble();
    }

    // Filtrer les cycles invalides
    final validCycles = cycles.where((cycle) {
      final length = cycle.calculatedLength;
      return length >= CycleDefaults.minCycleLength && length <= CycleDefaults.maxCycleLength;
    }).toList();

    if (validCycles.isEmpty) {
      return CycleDefaults.averageCycleLength.toDouble();
    }

    final totalLength = validCycles.fold<int>(0, (sum, cycle) => sum + cycle.calculatedLength);
    final average = totalLength / validCycles.length;

    debugPrint('📊 Calcul longueur moyenne: ${validCycles.length} cycles valides, '
        'moyenne: ${average.toStringAsFixed(1)} jours');

    return average;
  }

  /// Prédit la date de la prochaine période
  static DateTime predictNextPeriod(DateTime lastPeriodStart, int averageCycleLength) {
    final validCycleLength = averageCycleLength.clamp(
      CycleDefaults.minCycleLength,
      CycleDefaults.maxCycleLength,
    );

    final nextPeriod = lastPeriodStart.add(Duration(days: validCycleLength));

    debugPrint('📅 Prédiction prochaine période: '
        'Dernière: ${lastPeriodStart.toLocal()}, '
        'Prochaine: ${nextPeriod.toLocal()}, '
        'Cycle: $validCycleLength jours');

    return nextPeriod;
  }

  /// Calcule la fenêtre fertile
  static Map<String, DateTime> calculateFertileWindow(DateTime nextPeriod, int averageCycleLength) {
    final ovulationDate = nextPeriod.subtract(const Duration(days: CycleDefaults.lutealPhaseLength));
    final fertileStart = ovulationDate.subtract(const Duration(days: CycleDefaults.fertileWindowDays ~/ 2));
    final fertileEnd = ovulationDate.add(const Duration(days: CycleDefaults.fertileWindowDays ~/ 2));

    final result = {
      'fertileStart': fertileStart,
      'fertileEnd': fertileEnd,
      'ovulationDate': ovulationDate,
    };

    debugPrint('🎯 Fenêtre fertile calculée: '
        'Ovulation: ${ovulationDate.toLocal()}, '
        'Fertile: ${fertileStart.toLocal()} à ${fertileEnd.toLocal()}');

    return result;
  }

  /// Vérifie si un cycle est dans la plage normale
  static bool isCycleNormal(int cycleLength) {
    return cycleLength >= CycleDefaults.minCycleLength && cycleLength <= CycleDefaults.maxCycleLength;
  }

  /// Calcule le jour du cycle actuel
  static int calculateCurrentCycleDay(DateTime lastPeriodStart) {
    final today = DateTime.now();
    final difference = today.difference(lastPeriodStart).inDays;
    return difference + 1; // Jour 1 = premier jour des règles
  }

  /// Calcule la phase du cycle
  static String calculateCyclePhase(DateTime lastPeriodStart, int averageCycleLength) {
    final currentDay = calculateCurrentCycleDay(lastPeriodStart);

    if (currentDay <= CycleDefaults.periodDuration) {
      return 'Période menstruelle';
    }

    final ovulationDay = averageCycleLength - CycleDefaults.lutealPhaseLength;
    final fertileStart = ovulationDay - (CycleDefaults.fertileWindowDays ~/ 2);
    final fertileEnd = ovulationDay + (CycleDefaults.fertileWindowDays ~/ 2);

    if (currentDay >= fertileStart && currentDay <= fertileEnd) {
      return 'Phase fertile';
    } else if (currentDay > fertileEnd && currentDay <= averageCycleLength) {
      return 'Phase lutéale';
    } else {
      return 'Phase folliculaire';
    }
  }

  /// Vérifie la cohérence des dates du cycle
  static bool areCycleDatesValid(DateTime startDate, DateTime? endDate) {
    if (endDate == null) return true;

    if (endDate.isBefore(startDate)) {
      debugPrint('❌ Date de fin avant date de début');
      return false;
    }

    final length = endDate.difference(startDate).inDays;
    if (length < CycleDefaults.minCycleLength || length > CycleDefaults.maxCycleLength) {
      debugPrint('❌ Longueur de cycle invalide: $length jours');
      return false;
    }

    return true;
  }

  /// Formate une durée en jours pour l'affichage
  static String formatCycleDuration(int days) {
    if (days == 1) return '1 jour';
    return '$days jours';
  }

  /// Calcule la variance des cycles
  static double calculateCycleVariance(List<model.CycleModel> cycles) {
    if (cycles.length < 2) return 0.0;

    final average = calculateAverageCycleLength(cycles);
    final squaredDifferences = cycles.fold<double>(0.0, (sum, cycle) {
      final difference = cycle.calculatedLength - average;
      return sum + (difference * difference);
    });

    return squaredDifferences / cycles.length;
  }

  // ============================================================
  // 🎯 MÉTHODES DE PROBABILITÉ DE GROSSESSE RÉALISTES
  // ============================================================

  /// 📊 CALCULER LA PROBABILITÉ DE GROSSESSE (RÉALISTE)
  static int calculatePregnancyProbability(
      DateTime currentDate,
      DateTime lastPeriodStart,
      int averageCycleLength
      ) {
    final cycleDay = currentDate.difference(lastPeriodStart).inDays + 1;
    final ovulationDay = averageCycleLength - CycleDefaults.lutealPhaseLength;

    // Basé sur les données scientifiques réelles
    if (cycleDay <= 5) return 0;  // Menstruation - infertile
    if (cycleDay <= 8) return 1;  // Phase post-menstruelle - très faible
    if (cycleDay <= ovulationDay - 3) return 5; // Approche fenêtre fertile
    if (cycleDay <= ovulationDay - 1) return 15; // Début fenêtre fertile
    if (cycleDay == ovulationDay) return 25; // Jour d'ovulation
    if (cycleDay == ovulationDay + 1) return 20; // Jour après ovulation
    if (cycleDay == ovulationDay + 2) return 10; // 2 jours après ovulation
    if (cycleDay <= ovulationDay + 5) return 5;  // Phase lutéale précoce
    return 1; // Phase lutéale tardive - très faible
  }

  /// 📈 OBTENIR LA PHASE DE FERTILITÉ
  static String getFertilityPhase(int probability) {
    if (probability >= 20) return 'Fertilité Maximale';
    if (probability >= 10) return 'Fertilité Élevée';
    if (probability >= 5) return 'Fertilité Moyenne';
    return 'Fertilité Faible';
  }

  /// 🔒 VÉRIFIER SI C'EST UN JOUR "SAFE" (basé sur la science)
  static bool isSafeDay(DateTime currentDate, DateTime lastPeriodStart, int averageCycleLength) {
    final probability = calculatePregnancyProbability(currentDate, lastPeriodStart, averageCycleLength);
    return probability <= 1; // Seulement les jours vraiment sûrs
  }

  /// 💡 OBTENIR DES CONSEILS DE FERTILITÉ RÉALISTES
  static String getFertilityAdvice(int probability) {
    if (probability >= 20) {
      return '🎯 Période de fertilité maximale - Moment idéal pour concevoir';
    } else if (probability >= 10) {
      return '💫 Période fertile - Bonnes chances de conception';
    } else if (probability >= 5) {
      return '📊 Fertilité modérée - Possibilité de grossesse';
    } else {
      return '🛡️ Fertilité basse - Probabilité très faible';
    }
  }

  /// 🔍 DÉTECTER SI UNE GROSSESSE EST POSSIBLE (réaliste)
  static String detectPregnancyPossibility(DateTime lastPeriod, int cycleLength) {
    final today = DateTime.now();
    final expectedPeriod = predictNextPeriod(lastPeriod, cycleLength);
    final daysLate = today.difference(expectedPeriod).inDays;

    if (daysLate < 0) {
      return 'Période attendue dans ${daysLate.abs()} jours';
    } else if (daysLate == 0) {
      return 'Période attendue aujourd\'hui';
    } else if (daysLate <= 3) {
      return 'Retard de $daysLate jour(s) - Normal pour beaucoup de femmes';
    } else if (daysLate <= 7) {
      return 'Retard de $daysLate jours - Test de grossesse possible';
    } else {
      return 'Retard de $daysLate jours - Consultation médicale conseillée';
    }
  }

  /// 🎯 CALCULER LA DATE D'ACCOUCHEMENT ESTIMÉE
  static DateTime? calculateEstimatedDueDate(DateTime lastPeriod) {
    try {
      // Méthode de Naegele : dernière période + 280 jours
      final dueDate = lastPeriod.add(const Duration(days: 280));
      return dueDate;
    } catch (e) {
      debugPrint('❌ Erreur calcul date d\'accouchement: $e');
      return null;
    }
  }

  /// 📅 CALCULER L'ÂGE GESTATIONNEL
  static Map<String, dynamic> calculateGestationalAge(DateTime lastPeriod) {
    final today = DateTime.now();
    final weeks = today.difference(lastPeriod).inDays ~/ 7;
    final days = today.difference(lastPeriod).inDays % 7;

    return {
      'weeks': weeks,
      'days': days,
      'description': '$weeks semaines et $days jours'
    };
  }

  /// 🔄 VÉRIFIER LA RÉGULARITÉ DES CYCLES
  static String assessCycleRegularity(List<model.CycleModel> cycles) {
    if (cycles.length < 3) return 'Données insuffisantes';

    final variance = calculateCycleVariance(cycles);

    if (variance <= 2.0) return 'Très régulier';
    if (variance <= 5.0) return 'Régulier';
    if (variance <= 8.0) return 'Modérément régulier';
    return 'Irregular';
  }

  /// 🌡️ CALCULER LA TEMPÉRATURE BASALE MOYENNE
  static double calculateAverageBasalTemperature(List<double> temperatures) {
    if (temperatures.isEmpty) return 36.5;

    final sum = temperatures.reduce((a, b) => a + b);
    return sum / temperatures.length;
  }

  /// 📈 DÉTECTER LE PIC DE TEMPÉRATURE
  static bool detectTemperatureShift(List<double> temperatures, int windowSize) {
    if (temperatures.length < windowSize * 2) return false;

    // Calculer la moyenne des températures avant et après
    final previousAvg = temperatures.sublist(0, windowSize).reduce((a, b) => a + b) / windowSize;
    final currentAvg = temperatures.sublist(windowSize, windowSize * 2).reduce((a, b) => a + b) / windowSize;

    // Vérifier si l'augmentation est significative (au moins 0.2°C)
    return (currentAvg - previousAvg) >= 0.2;
  }

  /// 🎯 PRÉDIRE LA PROCHAINE OVULATION (réaliste)
  static DateTime? predictNextOvulation(List<model.CycleModel> cycles) {
    if (cycles.isEmpty) return null;

    try {
      final averageLength = calculateAverageCycleLength(cycles).round();
      final lastCycle = cycles.first;

      // L'ovulation se produit généralement 14 jours avant les prochaines règles
      final nextPeriod = predictNextPeriod(lastCycle.startDate, averageLength);
      final ovulationDate = nextPeriod.subtract(const Duration(days: 14));

      return ovulationDate;
    } catch (e) {
      debugPrint('❌ Erreur prédiction ovulation: $e');
      return null;
    }
  }

  /// 💧 ANALYSER LA GLAIRE CERVICALE
  static String analyzeCervicalMucus(String mucusType) {
    switch (mucusType.toLowerCase()) {
      case 'sec':
      case 'absent':
        return 'Fertilité faible';
      case 'pâteux':
      case 'blanc':
        return 'Fertilité modérée';
      case 'filant':
      case 'transparent':
      case 'blanc d\'œuf':
        return 'Fertilité élevée - Période ovulatoire';
      default:
        return 'Non spécifié';
    }
  }

  /// 🩺 ÉVALUER LES SYMPTÔMES OVULATOIRES
  static Map<String, dynamic> assessOvulationSymptoms(Map<String, bool> symptoms) {
    int score = 0;
    final presentSymptoms = <String>[];

    if (symptoms['douleur_ovulatoire'] == true) {
      score += 3;
      presentSymptoms.add('Douleur ovulatoire');
    }
    if (symptoms['glaire_filante'] == true) {
      score += 3;
      presentSymptoms.add('Glaire filante');
    }
    if (symptoms['temperature_elevee'] == true) {
      score += 2;
      presentSymptoms.add('Température élevée');
    }
    if (symptoms['libido_elevee'] == true) {
      score += 1;
      presentSymptoms.add('Libido élevée');
    }
    if (symptoms['sein_sensible'] == true) {
      score += 1;
      presentSymptoms.add('Seins sensibles');
    }

    String assessment;
    if (score >= 5) {
      assessment = 'Fortes indications d\'ovulation';
    } else if (score >= 3) {
      assessment = 'Indications modérées d\'ovulation';
    } else {
      assessment = 'Faibles indications d\'ovulation';
    }

    return {
      'score': score,
      'assessment': assessment,
      'symptoms': presentSymptoms,
    };
  }

  /// 📊 GÉNÉRER UN RAPPORT DE FERTILITÉ COMPLET (réaliste)
  static Map<String, dynamic> generateFertilityReport(
      List<model.CycleModel> cycles,
      DateTime currentDate,
      int averageCycleLength
      ) {
    final lastCycle = cycles.isNotEmpty ? cycles.first : null;

    if (lastCycle == null) {
      return {
        'status': 'Données insuffisantes',
        'message': 'Aucun cycle enregistré pour générer un rapport',
      };
    }

    final probability = calculatePregnancyProbability(currentDate, lastCycle.startDate, averageCycleLength);
    final phase = getFertilityPhase(probability);
    final advice = getFertilityAdvice(probability);
    final isSafe = isSafeDay(currentDate, lastCycle.startDate, averageCycleLength);
    final regularity = assessCycleRegularity(cycles);
    final nextOvulation = predictNextOvulation(cycles);
    final pregnancyPossibility = detectPregnancyPossibility(lastCycle.startDate, averageCycleLength);

    return {
      'probability': probability,
      'phase': phase,
      'advice': advice,
      'isSafe': isSafe,
      'regularity': regularity,
      'nextOvulation': nextOvulation,
      'pregnancyPossibility': pregnancyPossibility,
      'currentCycleDay': calculateCurrentCycleDay(lastCycle.startDate),
      'cyclePhase': calculateCyclePhase(lastCycle.startDate, averageCycleLength),
      'generatedAt': DateTime.now(),
    };
  }

  /// 🔍 VÉRIFIER SI UNE DATE EST DANS LA FENÊTRE FERTILE
  static bool isInFertileWindow(DateTime date, DateTime lastPeriodStart, int averageCycleLength) {
    final nextPeriod = predictNextPeriod(lastPeriodStart, averageCycleLength);
    final fertileWindow = calculateFertileWindow(nextPeriod, averageCycleLength);

    final fertileStart = fertileWindow['fertileStart']!;
    final fertileEnd = fertileWindow['fertileEnd']!;

    return (date.isAfter(fertileStart.subtract(const Duration(days: 1))) &&
        date.isBefore(fertileEnd.add(const Duration(days: 1))));
  }
}