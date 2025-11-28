// femcare_plus/lib/widgets/calendar_widget.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../styles/app_colors.dart';

class CalendarWidget extends StatefulWidget {
  final List<dynamic> events;
  final DateTime focusedDay;
  final Function(DateTime, DateTime)? onDaySelected;
  final Function(DateTime)? onPageChanged;

  const CalendarWidget({
    super.key,
    required this.events,
    required this.focusedDay,
    this.onDaySelected,
    this.onPageChanged,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.focusedDay;
    _selectedDay = widget.focusedDay;
  }

  @override
  void didUpdateWidget(covariant CalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusedDay != oldWidget.focusedDay) {
      setState(() {
        _focusedDay = widget.focusedDay;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      // ✅ CORRECTION : Plages de dates réalistes
      firstDay: DateTime.now().subtract(const Duration(days: 365)),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: _focusedDay,

      // ✅ CORRECTION : Sélection de jour
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });
        widget.onDaySelected?.call(selectedDay, focusedDay);
      },

      // ✅ CORRECTION : Format et navigation
      calendarFormat: _calendarFormat,
      onFormatChanged: (format) {
        setState(() {
          _calendarFormat = format;
        });
      },
      onPageChanged: (focusedDay) {
        setState(() {
          _focusedDay = focusedDay;
        });
        widget.onPageChanged?.call(focusedDay);
      },

      // ✅ CORRECTION : Chargement des événements robuste
      eventLoader: (day) {
        try {
          return widget.events.where((event) {
            final eventDate = event.startDate;
            return isSameDay(eventDate, day);
          }).toList();
        } catch (e) {
          debugPrint('❌ Erreur chargement événements: $e');
          return [];
        }
      },

      // ✅ CORRECTION : Style cohérent avec l'app
      calendarStyle: CalendarStyle(
        // ✅ CORRECTION : Style des jours
        defaultTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        weekendTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        outsideTextStyle: const TextStyle(
          color: AppColors.textLight,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        disabledTextStyle: const TextStyle(
          color: AppColors.disabled,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),

        // ✅ CORRECTION : Style des décoration avec .withAlpha() au lieu de .withOpacity()
        todayDecoration: BoxDecoration(
          color: AppColors.primary.withAlpha(25), // ✅ CORRECTION : 0.1 * 255 ≈ 25
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary,
            width: 1,
          ),
        ),
        selectedDecoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        weekendDecoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background.withAlpha(127), // ✅ CORRECTION : 0.5 * 255 ≈ 127
        ),
        outsideDecoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        withinRangeDecoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),

        // ✅ CORRECTION : Style des marqueurs d'événements
        markersAlignment: Alignment.bottomCenter,
        markersAutoAligned: true,
        markerSize: 4,
        markerMargin: const EdgeInsets.symmetric(horizontal: 1),
        markerDecoration: const BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
        ),
      ),

      // ✅ CORRECTION : Style des en-têtes
      headerStyle: const HeaderStyle(
        formatButtonVisible: true,
        titleCentered: true,
        formatButtonShowsNext: false,
        formatButtonDecoration: BoxDecoration(
          border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        formatButtonTextStyle: TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        leftChevronIcon: Icon(
          Icons.chevron_left,
          color: AppColors.primary,
          size: 20,
        ),
        rightChevronIcon: Icon(
          Icons.chevron_right,
          color: AppColors.primary,
          size: 20,
        ),
      ),

      // ✅ CORRECTION : Style des jours de la semaine
      daysOfWeekStyle: const DaysOfWeekStyle(
        weekdayStyle: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        weekendStyle: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}