// femcare_plus/lib/models/cycle_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CycleModel {
  final String? id;
  final DateTime startDate;
  final DateTime? endDate;
  final int? length;
  final List<String> symptoms;
  final String? notes;
  final DateTime? createdAt;

  CycleModel({
    this.id,
    required this.startDate,
    this.endDate,
    this.length,
    this.symptoms = const [],
    this.notes,
    this.createdAt,
  });

  /// Calcule la durée automatiquement si non fournie
  int get calculatedLength {
    if (endDate != null) {
      return endDate!.difference(startDate).inDays + 1;
    }
    return length ?? 28; // Valeur par défaut
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'startDate': Timestamp.fromDate(startDate),
      if (endDate != null) 'endDate': Timestamp.fromDate(endDate!),
      'length': calculatedLength,
      'symptoms': symptoms,
      'notes': notes,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : Timestamp.fromDate(DateTime.now()),
    };
  }

  factory CycleModel.fromJson(Map<String, dynamic> json) {
    return CycleModel(
      id: json['id'],
      startDate: _parseTimestamp(json['startDate']),
      endDate: _parseOptionalTimestamp(json['endDate']),
      length: json['length'] ?? 28,
      symptoms: List<String>.from(json['symptoms'] ?? []),
      notes: json['notes'],
      createdAt: _parseOptionalTimestamp(json['createdAt']),
    );
  }

  /// Parse un timestamp Firestore en DateTime
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();

    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }

    if (timestamp is String) {
      try {
        return DateTime.parse(timestamp);
      } catch (e) {
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  /// Parse un timestamp optionnel (peut être null)
  static DateTime? _parseOptionalTimestamp(dynamic timestamp) {
    if (timestamp == null) return null;
    return _parseTimestamp(timestamp);
  }

  CycleModel copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    int? length,
    List<String>? symptoms,
    String? notes,
    DateTime? createdAt,
  }) {
    return CycleModel(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      length: length ?? this.length,
      symptoms: symptoms ?? this.symptoms,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CycleModel &&
        other.id == id &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.length == length &&
        listEquals(other.symptoms, symptoms) &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      startDate,
      endDate,
      length,
      Object.hashAll(symptoms),
      notes,
    );
  }
}