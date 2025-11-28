// femcare_plus/lib/constants/cycle_defaults.dart

/// 🎯 CONSTANTES MÉTIER OPTIMISÉES POUR FEMCARE+
///
/// 📚 BASÉ SUR :
/// - Recommandations OMS 2024
/// - Méthode symptothermique validée
/// - Données épidémiologiques récentes
///
/// ⚠️ UTILISATION :
/// - Initialisation seulement
/// - Validation des saisies
/// - Éducation utilisatrice
/// - Les données utilisateur réelles ont TOUJOURS priorité
class CycleDefaults {
  // ========================
  // 🩸 PARAMÈTRES CYCLES (OMS)
  // ========================

  /// Durées de cycle normales (OMS 2024)
  static const int minCycleLength = 21;
  static const int maxCycleLength = 35;
  static const int averageCycleLength = 28;
  static const int periodDuration = 5;

  /// Phases symptothermiques validées
  static const int lutealPhaseLength = 14;
  static const int fertileWindowDays = 6;
  static const int regularityTolerance = 3;

  // ========================
  // 📊 VALEURS PAR DÉFAUT UI
  // ========================

  static const int defaultFlowIntensity = 3; // Échelle 1-5

  // ========================
  // 🎨 COULEURS PHASES
  // ========================

  static const Map<String, int> phaseColors = {
    'menstruelle': 0xFFFF6B6B, // Rouge
    'folliculaire': 0xFF4ECDC4, // Turquoise
    'ovulatoire': 0xFF45B7D1,  // Bleu
    'luteale': 0xFF96CEB4,     // Vert
  };

  // ========================
  // 📝 SYMPTÔMES COURANTS
  // ========================

  /// Symptômes les plus fréquents (études récentes)
  static const List<String> commonSymptoms = [
    'Crampes abdominales',
    'Fatigue',
    'Humeur changeante',
    'Maux de tête',
    'Seins sensibles',
    'Ballonnements',
    'Douleurs lombaires',
    'Acné',
    'Fringales',
    'Nausées',
    'Rétention d\'eau',
    'Troubles du sommeil',
  ];

  // ========================
  // 😊 HUMEURS PRÉDÉFINIES
  // ========================

  static const List<String> commonMoods = [
    'Heureuse',
    'Triste',
    'Irritable',
    'Anxieuse',
    'Énergique',
    'Fatiguée',
    'Détendue',
    'Stressée',
  ];

  // ========================
  // 🔬 PROBABILITÉS SCIENCE
  // ========================

  /// Probabilités de conception (études cliniques)
  static const Map<int, int> pregnancyProbabilities = {
    -5: 10,  // J-5
    -4: 16,  // J-4
    -3: 23,  // J-3
    -2: 33,  // J-2
    -1: 42,  // J-1 (MAX)
    0: 33,   // J0
    1: 8,    // J+1
  };

  // ========================
  // 💡 CONSEILS PAR PHASE
  // ========================

  /// Conseils personnalisés par phase
  static const Map<String, List<String>> phaseAdvice = {
    'menstruelle': [
      'Repos et hydratation prioritaire',
      'Bouillotte pour les crampes',
      'Aliments riches en fer',
    ],
    'folliculaire': [
      'Énergie croissante - Nouveaux projets',
      'Activité physique intense',
      'Socialisation favorable',
    ],
    'ovulatoire': [
      'Pic de fertilité - Planification',
      'Énergie maximale',
      'Libido souvent augmentée',
    ],
    'luteale': [
      'Ralentissement naturel',
      'Activités calmes et détente',
      'Aliments riches en magnésium',
    ],
  };

  // ========================
  // 🎯 MESSAGES ÉDUCATIFS
  // ========================

  static const Map<String, String> phaseDescriptions = {
    'menstruelle': 'Phase de renouvellement - Écoutez votre corps',
    'folliculaire': 'Croissance et énergie - Moment de création',
    'ovulatoire': 'Fertilité maximale - Pic hormonal',
    'luteale': 'Préparation - Introspection et ralentissement',
  };

  // ========================
  // ⚠️ ALERTES MÉDICALES
  // ========================

  /// Seuils pour alertes médicales
  static const Map<String, dynamic> medicalAlerts = {
    'cycleTooShort': 21,
    'cycleTooLong': 35,
    'periodTooLong': 7,
    'maxFlowIntensity': 5,
  };

  // ========================
  // 🔧 CONFIGURATION APP
  // ========================

  /// Paramètres techniques
  static const int maxCyclesToStore = 60; // ~5 ans de données
  static const int minCyclesForPrediction = 3;
  static const int reminderMaxDays = 90; // Rappels sur 3 mois

  // ========================
  // 🎮 METHODES UTILITAIRES
  // ========================

  /// Vérifie si une durée de cycle est normale
  static bool isCycleLengthNormal(int length) {
    return length >= minCycleLength && length <= maxCycleLength;
  }

  /// Obtient la couleur d'une phase
  static int getPhaseColor(String phase) {
    return phaseColors[phase] ?? 0xFF666666; // Gris par défaut
  }

  /// Vérifie si un symptôme est commun
  static bool isCommonSymptom(String symptom) {
    return commonSymptoms.contains(symptom);
  }

  /// Obtient les conseils pour une phase
  static List<String> getAdviceForPhase(String phase) {
    return phaseAdvice[phase] ?? ['Prenez soin de vous 🌸'];
  }

  /// Calcule la date d'ovulation estimée
  static DateTime calculateOvulationDate(DateTime nextPeriod) {
    return nextPeriod.subtract(const Duration(days: lutealPhaseLength));
  }

  /// Obtient la probabilité de grossesse pour un jour
  static int getPregnancyProbability(int daysFromOvulation) {
    return pregnancyProbabilities[daysFromOvulation] ?? 0;
  }
}