//femcare_plus\lib\providers\profile_provider.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile_model.dart';

class ProfileProvider with ChangeNotifier {
  UserProfileModel? _currentProfile;
  static const String _profileKey = 'user_profile';
  bool _isLoading = true;

  UserProfileModel? get currentProfile => _currentProfile;
  bool get hasProfile => _currentProfile != null;
  bool get isLoading => _isLoading;

  ProfileProvider() {
    _loadProfileFromStorage();
  }

  Future<void> _loadProfileFromStorage() async {
    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString(_profileKey);

      if (profileJson != null) {
        final Map<String, dynamic> profileData = await _parseProfileJson(profileJson);
        _currentProfile = UserProfileModel.fromJson(profileData);
        debugPrint('✅ Profil chargé depuis le stockage local: ${_currentProfile!.name}');
      } else {
        debugPrint('ℹ️ Aucun profil trouvé dans le stockage local');
      }
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement du profil: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> _parseProfileJson(String jsonString) async {
    final data = <String, dynamic>{};
    try {
      // Format: "key:value,key2:value2"
      final pairs = jsonString.split(',');
      for (final pair in pairs) {
        final parts = pair.split(':');
        if (parts.length == 2) {
          final key = parts[0].trim();
          final value = parts[1].trim();

          // Conversion des types spécifiques
          switch (key) {
            case 'averageCycleLength':
              data[key] = int.tryParse(value) ?? 28;
              break;
            case 'createdAt':
            case 'updatedAt':
            // Pour les dates, on garde la valeur telle quelle
            // Le modèle UserProfileModel gère la conversion
              data[key] = value;
              break;
            default:
              data[key] = value;
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur parsing JSON profil: $e');
    }
    return data;
  }

  Future<void> _saveProfileToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentProfile != null) {
        final profileJson = _currentProfile!.toJson().entries.map(
                (e) => '${e.key}:${e.value}'
        ).join(',');
        await prefs.setString(_profileKey, profileJson);
        debugPrint('✅ Profil sauvegardé localement: ${_currentProfile!.name}');
      } else {
        await prefs.remove(_profileKey);
        debugPrint('✅ Profil supprimé du stockage local');
      }
    } catch (e) {
      debugPrint('❌ Erreur lors de la sauvegarde du profil: $e');
    }
  }

  Future<void> createProfile({
    required String name,
    required int averageCycleLength,
    required String avatar,
  }) async {
    try {
      _currentProfile = UserProfileModel(
        userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        averageCycleLength: averageCycleLength,
        avatar: avatar,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _saveProfileToStorage();
      notifyListeners();
      debugPrint('✅ Profil créé avec succès: $name');
    } catch (e) {
      debugPrint('❌ Erreur lors de la création du profil: $e');
      rethrow;
    }
  }

  Future<void> updateProfile(UserProfileModel updatedProfile) async {
    try {
      _currentProfile = updatedProfile.copyWith(updatedAt: DateTime.now());
      await _saveProfileToStorage();
      notifyListeners();
      debugPrint('✅ Profil mis à jour: ${updatedProfile.name}');
    } catch (e) {
      debugPrint('❌ Erreur lors de la mise à jour du profil: $e');
      rethrow;
    }
  }

  Future<void> deleteProfile() async {
    try {
      _currentProfile = null;
      await _saveProfileToStorage();
      notifyListeners();
      debugPrint('✅ Profil supprimé');
    } catch (e) {
      debugPrint('❌ Erreur lors de la suppression du profil: $e');
      rethrow;
    }
  }
}