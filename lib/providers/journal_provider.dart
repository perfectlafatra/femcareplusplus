// femcare_plus/lib/providers/journal_provider.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/journal_entry_model.dart';

class JournalProvider with ChangeNotifier {
  final List<JournalEntryModel> _entries = [];
  static const String _journalKey = 'journal_entries';

  List<JournalEntryModel> get entries => _entries;

  JournalProvider() {
    _loadEntriesFromStorage();
  }

  Future<void> _loadEntriesFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getStringList(_journalKey);

      if (entriesJson != null && entriesJson.isNotEmpty) {
        _entries.clear();
        for (final entryJson in entriesJson) {
          try {
            final Map<String, dynamic> entryData = Map<String, dynamic>.from(
                await compute(_parseJsonString, entryJson)
            );
            _entries.add(JournalEntryModel.fromJson(entryData));
          } catch (e) {
            debugPrint('❌ Erreur parsing entrée journal: $e');
          }
        }
        _entries.sort((a, b) => b.date.compareTo(a.date));
        notifyListeners();
        debugPrint('✅ ${_entries.length} entrées journal chargées depuis le stockage local');
      }
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement du journal: $e');
    }
  }

  static Future<Map<String, dynamic>> _parseJsonString(String jsonString) async {
    await Future.delayed(const Duration(milliseconds: 10));
    final data = <String, dynamic>{};
    final lines = jsonString.split(',');
    for (final line in lines) {
      final parts = line.split(':');
      if (parts.length == 2) {
        data[parts[0].trim()] = parts[1].trim();
      }
    }
    return data;
  }

  Future<void> _saveEntriesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = _entries.map((entry) {
        return entry.toJson().entries.map((e) => '${e.key}:${e.value}').join(',');
      }).toList();

      await prefs.setStringList(_journalKey, entriesJson);
      debugPrint('✅ ${_entries.length} entrées journal sauvegardées localement');
    } catch (e) {
      debugPrint('❌ Erreur lors de la sauvegarde du journal: $e');
    }
  }

  Future<void> addEntry(JournalEntryModel entry) async {
    try {
      _entries.insert(0, entry);
      await _saveEntriesToStorage();
      notifyListeners();
      debugPrint('✅ Entrée journal ajoutée: ${entry.title}');
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'ajout de l\'entrée: $e');
      rethrow;
    }
  }

  Future<void> updateEntry(JournalEntryModel entry) async {
    try {
      final index = _entries.indexWhere((e) => e.id == entry.id);
      if (index != -1) {
        _entries[index] = entry;
        await _saveEntriesToStorage();
        notifyListeners();
        debugPrint('✅ Entrée journal mise à jour: ${entry.title}');
      }
    } catch (e) {
      debugPrint('❌ Erreur lors de la mise à jour de l\'entrée: $e');
      rethrow;
    }
  }

  Future<void> deleteEntry(String entryId) async {
    try {
      _entries.removeWhere((e) => e.id == entryId);
      await _saveEntriesToStorage();
      notifyListeners();
      debugPrint('✅ Entrée journal supprimée: $entryId');
    } catch (e) {
      debugPrint('❌ Erreur lors de la suppression de l\'entrée: $e');
      rethrow;
    }
  }
}