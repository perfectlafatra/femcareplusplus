//femcare_plus\lib\models\user_profile_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  final String userId;
  final String name;
  final int averageCycleLength;
  final String avatar;
  final String? healthNotes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfileModel({
    required this.userId,
    required this.name,
    this.averageCycleLength = 28,
    this.avatar = '🌸',
    this.healthNotes,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'averageCycleLength': averageCycleLength,
      'avatar': avatar,
      'healthNotes': healthNotes,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : Timestamp.now(),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : Timestamp.now(),
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      userId: json['userId'],
      name: json['name'],
      averageCycleLength: json['averageCycleLength'] ?? 28,
      avatar: json['avatar'] ?? '🌸',
      healthNotes: json['healthNotes'],
      createdAt: _parseTimestamp(json['createdAt']),
      updatedAt: _parseTimestamp(json['updatedAt']),
    );
  }

  static DateTime? _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return null;
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    return null;
  }

  UserProfileModel copyWith({
    String? userId,
    String? name,
    int? averageCycleLength,
    String? avatar,
    String? healthNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfileModel(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      avatar: avatar ?? this.avatar,
      healthNotes: healthNotes ?? this.healthNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}