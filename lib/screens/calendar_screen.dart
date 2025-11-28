// femcare_plus/lib/screens/calendar_screen.dart

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../providers/cycle_provider.dart';
import '../providers/profile_provider.dart';
import '../utils/cycle_calculations.dart';
import '../styles/app_colors.dart';

/// 📅 ÉCRAN CALENDRIER DE FERTILITÉ
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  CalendarScreenState createState() => CalendarScreenState();
}

class CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final cycleProvider = Provider.of<CycleProvider>(context);
    final profileProvider = Provider.of<ProfileProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendrier de Fertilité'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildEnhancedLegend(),
          const SizedBox(height: 8),
          Expanded(
            child: TableCalendar(
              firstDay: DateTime.now().subtract(const Duration(days: 365)),
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
              eventLoader: (day) {
                return _getEventsForDay(day, cycleProvider, profileProvider);
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Color.lerp(AppColors.primary, Colors.white, 0.7),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  return _buildDayCell(day, cycleProvider, profileProvider);
                },
                markerBuilder: (context, day, events) {
                  if (events.isNotEmpty) {
                    final event = events.first;
                    if (event is CalendarEvent) {
                      return Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: event.color,
                          shape: BoxShape.circle,
                        ),
                        width: 6,
                        height: 6,
                      );
                    }
                  }
                  return null;
                },
              ),
            ),
          ),
          if (_selectedDay != null)
            _buildEnhancedDayDetails(_selectedDay!, cycleProvider, profileProvider),
        ],
      ),
    );
  }

  Widget _buildEnhancedLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade50,
      child: Column(
        children: [
          const Text(
            'Légende Fertilité - Méthode Symptothermique',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildLegendItem('🔴', 'Règles (0%)', Colors.red),
              _buildLegendItem('⚪', 'Sûr (0-1%)', Colors.grey),
              _buildLegendItem('🟡', 'Faible (5%)', Colors.orange),
              _buildLegendItem('🟢', 'Moyen (10-15%)', Colors.green),
              _buildLegendItem('🟠', 'Élevé (20-25%)', Colors.deepOrange),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Probabilités basées sur les données scientifiques réelles',
            style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String emoji, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 10, color: color),
        ),
      ],
    );
  }

  Widget _buildDayCell(DateTime day, CycleProvider cycleProvider, ProfileProvider profileProvider) {
    final cycleLength = profileProvider.currentProfile?.averageCycleLength ?? 28;

    if (cycleProvider.cycles.isNotEmpty) {
      final lastCycle = cycleProvider.cycles.first;

      // ✅ CORRECTION : Vérification que la date n'est pas dans le passé du cycle
      if (day.isBefore(lastCycle.startDate)) {
        return _buildPastDayCell(day);
      }

      final probability = CycleCalculations.calculatePregnancyProbability(
          day, lastCycle.startDate, cycleLength
      );
      final emoji = _getFertilityEmoji(probability);
      final color = _getProbabilityColor(probability);

      return Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Color.lerp(Colors.grey, Colors.transparent, 0.7)!,
            width: 0.5,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                day.day.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: probability >= 20 ? Colors.red : Colors.black87,
                ),
              ),
              Text(
                emoji,
                style: const TextStyle(fontSize: 10),
              ),
              if (probability > 0)
                Text(
                  '$probability%',
                  style: TextStyle(
                    fontSize: 8,
                    color: probability >= 20 ? Colors.red : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return _buildDefaultDayCell(day);
  }

  Widget _buildPastDayCell(DateTime day) {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha((0.1 * 255).toInt()),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color.lerp(Colors.grey, Colors.transparent, 0.7)!),
      ),
      child: Center(
        child: Text(
          day.day.toString(),
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultDayCell(DateTime day) {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color.lerp(Colors.grey, Colors.transparent, 0.7)!),
      ),
      child: Center(
        child: Text(
          day.day.toString(),
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  String _getFertilityEmoji(int probability) {
    if (probability >= 20) return '🔴';
    if (probability >= 10) return '🟠';
    if (probability >= 5) return '🟢';
    if (probability > 0) return '🟡';
    return '⚪';
  }

  Color _getProbabilityColor(int probability) {
    if (probability >= 20) return Colors.red.withAlpha((0.3 * 255).toInt());
    if (probability >= 10) return Colors.orange.withAlpha((0.3 * 255).toInt());
    if (probability >= 5) return Colors.green.withAlpha((0.3 * 255).toInt());
    if (probability > 0) return Colors.yellow.withAlpha((0.3 * 255).toInt());
    return Colors.grey.withAlpha((0.1 * 255).toInt());
  }

  List<CalendarEvent> _getEventsForDay(
      DateTime day,
      CycleProvider cycleProvider,
      ProfileProvider profileProvider
      ) {
    final events = <CalendarEvent>[];
    final cycleLength = profileProvider.currentProfile?.averageCycleLength ?? 28;

    if (cycleProvider.cycles.isNotEmpty) {
      final lastCycle = cycleProvider.cycles.first;

      // Ne pas afficher d'événements pour les dates avant le début du cycle
      if (day.isBefore(lastCycle.startDate)) {
        return events;
      }

      final probability = CycleCalculations.calculatePregnancyProbability(
          day, lastCycle.startDate, cycleLength
      );

      // Marquer les jours de règles
      if (day.isAfter(lastCycle.startDate.subtract(const Duration(days: 1))) &&
          day.isBefore(lastCycle.startDate.add(const Duration(days: 5)))) {
        events.add(CalendarEvent('Règles', Colors.red));
      }

      // ✅ CORRECTION : Suppression des accolades inutiles dans l'interpolation
      // Marquer la fenêtre fertile
      if (CycleCalculations.isInFertileWindow(day, lastCycle.startDate, cycleLength)) {
        events.add(CalendarEvent(
            'Fertile $probability%',  // ✅ CORRECTION ICI
            _getProbabilityColor(probability)
        ));
      }

      // Marquer l'ovulation exacte
      final nextPeriod = CycleCalculations.predictNextPeriod(lastCycle.startDate, cycleLength);
      final ovulationDate = nextPeriod.subtract(const Duration(days: 14));
      if (isSameDay(ovulationDate, day)) {
        events.add(CalendarEvent('OVULATION', Colors.red));
      }
    }

    // Marquer les débuts de cycle
    for (final cycle in cycleProvider.cycles) {
      if (isSameDay(cycle.startDate, day)) {
        events.add(CalendarEvent('Début cycle', AppColors.primary));
      }
    }

    return events;
  }

  Widget _buildEnhancedDayDetails(
      DateTime day,
      CycleProvider cycleProvider,
      ProfileProvider profileProvider
      ) {
    final cycleLength = profileProvider.currentProfile?.averageCycleLength ?? 28;
    CycleDayInfo? dayInfo;

    if (cycleProvider.cycles.isNotEmpty) {
      final lastCycle = cycleProvider.cycles.first;

      // Ne pas afficher de détails pour les dates avant le début du cycle
      if (day.isBefore(lastCycle.startDate)) {
        return _buildPastDayDetails(day);
      }

      final probability = CycleCalculations.calculatePregnancyProbability(
          day, lastCycle.startDate, cycleLength
      );
      final phase = CycleCalculations.getFertilityPhase(probability);
      final isSafe = CycleCalculations.isSafeDay(day, lastCycle.startDate, cycleLength);
      final advice = CycleCalculations.getFertilityAdvice(probability);

      dayInfo = CycleDayInfo(
        date: day,
        probability: probability,
        phase: phase,
        isSafe: isSafe,
        description: advice,
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: const Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${day.day}/${day.month}/${day.year}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (dayInfo != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: dayInfo.isSafe ?
                const Color(0xFFE8F5E8) :
                const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: dayInfo.isSafe ? Colors.green : Colors.orange,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    dayInfo.isSafe ? Icons.check_circle : Icons.warning,
                    color: dayInfo.isSafe ? Colors.green : Colors.orange,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    dayInfo.isSafe ? 'JOUR SÛR' : 'PÉRIODE FERTILE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: dayInfo.isSafe ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildDetailRow('Probabilité de grossesse:', '${dayInfo.probability}%'),
            _buildDetailRow('Phase du cycle:', dayInfo.phase),
            _buildDetailRow('Recommandation:', dayInfo.description),
          ] else ...[
            const Text(
              'Aucune donnée de cycle disponible',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajoutez votre premier cycle pour voir les prédictions de fertilité',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),
          const Text(
            '📋 Méthode Symptothermique',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Text(
            '• Jours sûrs: Probabilité < 1%\n'
                '• Fenêtre fertile: 6 jours autour de l\'ovulation\n'
                '• Pic de fertilité: 3 jours autour de l\'ovulation\n'
                '• Phase lutéale: 14 jours après ovulation\n'
                '• Efficacité: 99% si correctement appliquée',
            style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPastDayDetails(DateTime day) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: const Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${day.day}/${day.month}/${day.year}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Date dans le passé - Aucune prédiction disponible',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Les prédictions de fertilité ne sont disponibles que pour les dates futures',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarEvent {
  final String title;
  final Color color;

  CalendarEvent(this.title, this.color);
}

class CycleDayInfo {
  final DateTime date;
  final int probability;
  final String phase;
  final bool isSafe;
  final String description;

  CycleDayInfo({
    required this.date,
    required this.probability,
    required this.phase,
    required this.isSafe,
    required this.description,
  });
}