//femcare_plus\lib\services\profile_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:femcare/models/user_profile_model.dart';
import 'api_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createProfile(String name, int averageCycleLength) async {
    final user = _auth.currentUser;
    if (user != null) {
      final profile = UserProfileModel(
        userId: user.uid,
        name: name,
        averageCycleLength: averageCycleLength,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _apiService.addUserProfile(profile);
    } else {
      throw Exception('Utilisateur non connecté');
    }
  }

  Future<UserProfileModel?> getProfile() async {
    final user = _auth.currentUser;
    if (user != null) {
      return await _apiService.getUserProfile(user.uid);
    }
    return null;
  }

  Future<void> updateProfile(UserProfileModel profile) async {
    final user = _auth.currentUser;
    if (user != null) {
      final updatedProfile = profile.copyWith(updatedAt: DateTime.now());
      await _apiService.updateUserProfile(updatedProfile);
    } else {
      throw Exception('Utilisateur non connecté');
    }
  }
}