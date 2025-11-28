// femcare_plus/lib/utils/validation_utils.dart
class ValidationUtils {
  /// Valide qu'un champ n'est pas vide
  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName ne peut pas être vide';
    }
    return null;
  }

  /// Valide qu'une date est sélectionnée
  static String? validateDate(DateTime? date) {
    if (date == null) {
      return 'La date doit être sélectionnée';
    }
    return null;
  }

  /// Valide un nom (2 caractères minimum)
  static String? validateName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Le nom ne peut pas être vide';
    }

    if (name.length < 2) {
      return 'Le nom doit contenir au moins 2 caractères';
    }

    return null;
  }

  /// Valide la longueur d'un cycle (entre 21 et 35 jours)
  static String? validateCycleLength(int? length) {
    if (length == null) {
      return 'La longueur du cycle est requise';
    }

    if (length < 21 || length > 35) {
      return 'La longueur du cycle doit être entre 21 et 35 jours';
    }

    return null;
  }

  /// Valide une note ou description (longueur maximale)
  static String? validateNote(String? note, {int maxLength = 500}) {
    if (note == null || note.isEmpty) {
      return null; // Les notes sont optionnelles
    }

    if (note.length > maxLength) {
      return 'La note ne peut pas dépasser $maxLength caractères';
    }

    return null;
  }

  /// Valide un symptôme (liste non vide)
  static String? validateSymptoms(List<String> symptoms) {
    if (symptoms.isEmpty) {
      return 'Veuillez sélectionner au moins un symptôme';
    }

    return null;
  }

  /// Valide un avatar (doit être sélectionné)
  static String? validateAvatar(String? avatar) {
    if (avatar == null || avatar.isEmpty) {
      return 'Veuillez sélectionner un avatar';
    }
    return null;
  }

  /// Valide un flux menstruel (échelle 1-5)
  static String? validateFlowIntensity(int? intensity) {
    if (intensity == null) {
      return 'Veuillez sélectionner l\'intensité du flux';
    }

    if (intensity < 1 || intensity > 5) {
      return 'L\'intensité doit être entre 1 et 5';
    }

    return null;
  }

  /// Valide une humeur (doit être sélectionnée)
  static String? validateMood(String? mood) {
    if (mood == null || mood.isEmpty) {
      return 'Veuillez sélectionner une humeur';
    }
    return null;
  }
}