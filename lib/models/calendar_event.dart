// femcare_plus/lib/models/calendar_event.dart
import 'package:flutter/material.dart';

class CalendarEvent {
  final String title;
  final Color color;

  CalendarEvent(this.title, this.color);

  @override
  String toString() => title;
}