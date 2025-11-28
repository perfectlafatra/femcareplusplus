//femcare_plus\lib\models\journal_entry_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntryModel {
  final String? id;
  final DateTime date;
  final String title;
  final String content;
  final String? mood;
  final DateTime? createdAt;

  JournalEntryModel({
    this.id,
    required this.date,
    required this.title,
    required this.content,
    this.mood,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'date': Timestamp.fromDate(date),
      'title': title,
      'content': content,
      'mood': mood,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : Timestamp.now(),
    };
  }

  factory JournalEntryModel.fromJson(Map<String, dynamic> json) {
    return JournalEntryModel(
      id: json['id'],
      date: _parseTimestamp(json['date']),
      title: json['title'],
      content: json['content'],
      mood: json['mood'],
      createdAt: _parseTimestamp(json['createdAt']),
    );
  }

  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    return DateTime.now();
  }

  JournalEntryModel copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? content,
    String? mood,
    DateTime? createdAt,
  }) {
    return JournalEntryModel(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}