//femcare_plus\lib\services\api_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cycle_model.dart';
import '../models/user_profile_model.dart';
import '../models/journal_entry_model.dart';
import '../models/notification_model.dart';

class ApiService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter un profil utilisateur
  Future<void> addUserProfile(UserProfileModel profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.userId)
          .set(profile.toJson());
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout du profil: $e');
    }
  }

  // Mettre à jour un profil utilisateur
  Future<void> updateUserProfile(UserProfileModel profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.userId)
          .update(profile.toJson());
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }

  // Récupérer un profil utilisateur
  Future<UserProfileModel?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserProfileModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Erreur lors de la récupération du profil: $e');
    }
  }

  // Ajouter un cycle
  Future<void> addCycle(String userId, CycleModel cycle) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cycles')
          .doc(cycle.id)
          .set(cycle.toJson());
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout du cycle: $e');
    }
  }

  // Mettre à jour un cycle
  Future<void> updateCycle(String userId, CycleModel cycle) async {
    try {
      if (cycle.id != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('cycles')
            .doc(cycle.id)
            .update(cycle.toJson());
      }
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du cycle: $e');
    }
  }

  // Supprimer un cycle
  Future<void> deleteCycle(String userId, String cycleId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cycles')
          .doc(cycleId)
          .delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression du cycle: $e');
    }
  }

  // Récupérer les cycles d'un utilisateur
  Future<List<CycleModel>> getCycles(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('cycles')
          .orderBy('startDate', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => CycleModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des cycles: $e');
    }
  }

  // Ajouter une entrée de journal
  Future<void> addJournalEntry(String userId, JournalEntryModel entry) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('journal')
          .doc(entry.id)
          .set(entry.toJson());
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout de l\'entrée: $e');
    }
  }

  // Mettre à jour une entrée de journal
  Future<void> updateJournalEntry(String userId, JournalEntryModel entry) async {
    try {
      if (entry.id != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('journal')
            .doc(entry.id)
            .update(entry.toJson());
      }
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'entrée: $e');
    }
  }

  // Supprimer une entrée de journal
  Future<void> deleteJournalEntry(String userId, String entryId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('journal')
          .doc(entryId)
          .delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'entrée: $e');
    }
  }

  // Récupérer les entrées de journal d'un utilisateur
  Future<List<JournalEntryModel>> getJournalEntries(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('journal')
          .orderBy('date', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => JournalEntryModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des entrées: $e');
    }
  }

  // Ajouter une notification
  Future<void> addNotification(String userId, NotificationModel notification) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson());
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout de la notification: $e');
    }
  }

  // Récupérer les notifications d'un utilisateur
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .orderBy('createdAt', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => NotificationModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications: $e');
    }
  }
}