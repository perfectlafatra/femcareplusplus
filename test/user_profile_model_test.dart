// test/user_profile_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:femcare/models/user_profile_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('UserProfileModel Tests', () {
    test('Création profile avec valeurs par défaut', () {
      final profile = UserProfileModel(
        userId: 'user123',
        name: 'Marie',
      );

      expect(profile.name, 'Marie');
      expect(profile.averageCycleLength, 28);
      expect(profile.avatar, '🌸');
      expect(profile.userId, 'user123');
      expect(profile.healthNotes, isNull);
    });

    test('Création profile avec valeurs personnalisées', () {
      final profile = UserProfileModel(
        userId: 'user456',
        name: 'Sophie',
        averageCycleLength: 30,
        avatar: '🌺',
        healthNotes: 'Allergie à certains médicaments',
      );

      expect(profile.name, 'Sophie');
      expect(profile.averageCycleLength, 30);
      expect(profile.avatar, '🌺');
      expect(profile.healthNotes, 'Allergie à certains médicaments');
    });

    test('Sérialisation JSON aller-retour', () {
      final original = UserProfileModel(
        userId: 'user123',
        name: 'Alice',
        averageCycleLength: 32,
        avatar: '🐬',
        healthNotes: 'Notes importantes',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 2),
      );

      final json = original.toJson();
      final fromJson = UserProfileModel.fromJson(json);

      expect(fromJson.userId, original.userId);
      expect(fromJson.name, original.name);
      expect(fromJson.averageCycleLength, original.averageCycleLength);
      expect(fromJson.avatar, original.avatar);
      expect(fromJson.healthNotes, original.healthNotes);
    });

    test('CopyWith fonctionne correctement', () {
      final original = UserProfileModel(
        userId: 'user123',
        name: 'Alice',
        averageCycleLength: 28,
      );

      final updated = original.copyWith(
        name: 'Alice Updated',
        averageCycleLength: 32,
        avatar: '🦋',
        healthNotes: 'Nouvelles notes',
      );

      expect(updated.name, 'Alice Updated');
      expect(updated.averageCycleLength, 32);
      expect(updated.avatar, '🦋');
      expect(updated.healthNotes, 'Nouvelles notes');
      expect(updated.userId, 'user123'); // Inchangé
    });

    test('CopyWith partiel garde les valeurs originales', () {
      final original = UserProfileModel(
        userId: 'user123',
        name: 'Claire',
        averageCycleLength: 30,
        avatar: '🌹',
      );

      final updated = original.copyWith(
        name: 'Claire Modifiée',
        // Les autres champs restent inchangés
      );

      expect(updated.name, 'Claire Modifiée');
      expect(updated.averageCycleLength, 30); // Inchangé
      expect(updated.avatar, '🌹'); // Inchangé
    });

    test('Parse timestamp Firestore', () {
      final timestamp = Timestamp.now();
      final json = {
        'userId': 'test123',
        'name': 'Test User',
        'averageCycleLength': 28,
        'avatar': '🌸',
        'createdAt': timestamp,
        'updatedAt': timestamp,
      };

      final profile = UserProfileModel.fromJson(json);

      expect(profile.createdAt, timestamp.toDate());
      expect(profile.updatedAt, timestamp.toDate());
    });

    test('JSON avec valeurs nulles', () {
      final json = {
        'userId': 'test123',
        'name': 'Test User',
        // averageCycleLength manquant -> valeur par défaut
        // avatar manquant -> valeur par défaut
        'healthNotes': null,
        'createdAt': null,
        'updatedAt': null,
      };

      final profile = UserProfileModel.fromJson(json);

      expect(profile.averageCycleLength, 28); // Valeur par défaut
      expect(profile.avatar, '🌸'); // Valeur par défaut
      expect(profile.healthNotes, isNull);
      expect(profile.createdAt, isNull);
      expect(profile.updatedAt, isNull);
    });
  });
}