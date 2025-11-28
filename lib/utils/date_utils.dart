// femcare_plus/lib/utils/date_utils.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Future<DateTime?> selectDate(BuildContext context) async {
  return await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
  );
}

String formatDate(DateTime date) {
  return DateFormat('dd/MM/yyyy').format(date);
}

String formatDateWithMonthName(DateTime date) {
  return DateFormat('dd MMMM yyyy', 'fr_FR').format(date);
}

String formatDateForDisplay(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final inputDate = DateTime(date.year, date.month, date.day);

  if (inputDate == today) {
    return 'Aujourd\'hui';
  } else if (inputDate == yesterday) {
    return 'Hier';
  } else {
    return formatDateWithMonthName(date);
  }
}

String formatDateForApi(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}

bool isSameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

int calculateDaysBetween(DateTime from, DateTime to) {
  final fromDate = DateTime(from.year, from.month, from.day);
  final toDate = DateTime(to.year, to.month, to.day);
  return toDate.difference(fromDate).inDays;
}

DateTime getStartOfDay(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

DateTime getEndOfDay(DateTime date) {
  return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
}

bool isDateInRange(DateTime date, DateTime start, DateTime end) {
  return date.isAfter(start.subtract(const Duration(days: 1))) &&
      date.isBefore(end.add(const Duration(days: 1)));
}

String getMonthName(int month) {
  final months = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  return months[month - 1];
}

String getDayName(int day) {
  final days = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];
  return days[day - 1];
}

int calculateAge(DateTime birthDate) {
  final now = DateTime.now();
  int age = now.year - birthDate.year;

  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }

  return age;
}

bool isLeapYear(int year) {
  return (year % 4 == 0) && ((year % 100 != 0) || (year % 400 == 0));
}

int getDaysInMonth(int year, int month) {
  if (month == DateTime.february) {
    return isLeapYear(year) ? 29 : 28;
  }

  const daysInMonth = [31, -1, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  return daysInMonth[month - 1];
}

DateTime addDays(DateTime date, int days) {
  return date.add(Duration(days: days));
}

DateTime subtractDays(DateTime date, int days) {
  return date.subtract(Duration(days: days));
}

List<DateTime> getDaysInRange(DateTime start, DateTime end) {
  final days = <DateTime>[];
  var current = getStartOfDay(start);
  final endDate = getStartOfDay(end);

  while (current.isBefore(endDate) || current.isAtSameMomentAs(endDate)) {
    days.add(current);
    current = addDays(current, 1);
  }

  return days;
}

String formatDuration(Duration duration) {
  if (duration.inDays > 0) {
    return '${duration.inDays} jour${duration.inDays > 1 ? 's' : ''}';
  } else if (duration.inHours > 0) {
    return '${duration.inHours} heure${duration.inHours > 1 ? 's' : ''}';
  } else if (duration.inMinutes > 0) {
    return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''}';
  } else {
    return '${duration.inSeconds} seconde${duration.inSeconds > 1 ? 's' : ''}';
  }
}