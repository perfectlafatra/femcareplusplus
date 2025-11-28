// femcare_plus\lib\providers\cycle_provider.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cycle_model.dart';

class CycleProvider with ChangeNotifier {
  final List<CycleModel> _cycles = [];
  static const String _cyclesKey = 'user_cycles';
  bool _isLoading = true;

  List<CycleModel> get cycles => _cycles;
  bool get isLoading => _isLoading;

  CycleProvider() {
    _loadCyclesFromStorage();
  }

  Future<void> _loadCyclesFromStorage() async {
    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final cyclesJson = prefs.getStringList(_cyclesKey);

      if (cyclesJson != null && cyclesJson.isNotEmpty) {
        _cycles.clear();
        for (final cycleJson in cyclesJson) {
          try {
            final Map<String, dynamic> cycleData = await _parseCycleJson(cycleJson);
            _cycles.add(CycleModel.fromJson(cycleData));
          } catch (e) {
            debugPrint('❌ Erreur parsing cycle: $e');
          }
        }
        _cycles.sort((a, b) => b.startDate.compareTo(a.startDate));
        debugPrint('✅ ${_cycles.length} cycles chargés depuis le stockage local');
      } else {
        debugPrint('ℹ️ Aucun cycle trouvé dans le stockage local');
      }
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement des cycles: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> _parseCycleJson(String jsonString) async {
    final data = <String, dynamic>{};
    try {
      // Format: "key:value,key2:value2"
      final pairs = jsonString.split(',');
      for (final pair in pairs) {
        final parts = pair.split(':');
        if (parts.length == 2) {
          final key = parts[0].trim();
          final value = parts[1].trim();

          // Conversion des types spécifiques
          switch (key) {
            case 'length':
              data[key] = int.tryParse(value) ?? 28;
              break;
            case 'startDate':
            case 'endDate':
            case 'createdAt':
            // Les dates seront converties dans le modèle CycleModel
              data[key] = value;
              break;
            case 'symptoms':
            // Gestion de la liste de symptômes
              if (value.startsWith('[') && value.endsWith(']')) {
                final symptomsList = value
                    .substring(1, value.length - 1)
                    .split(',')
                    .map((s) => s.trim().replaceAll("'", ""))
                    .where((s) => s.isNotEmpty)
                    .toList();
                data[key] = symptomsList;
              } else {
                data[key] = [];
              }
              break;
            case 'notes':
              data[key] = value == 'null' ? null : value;
              break;
            case 'id':
              data[key] = value;
              break;
            default:
              data[key] = value;
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur parsing JSON cycle: $e');
    }
    return data;
  }

  Future<void> _saveCyclesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cyclesJson = _cycles.map((cycle) {
        return cycle.toJson().entries.map((e) => '${e.key}:${e.value}').join(',');
      }).toList();

      await prefs.setStringList(_cyclesKey, cyclesJson);
      debugPrint('✅ ${_cycles.length} cycles sauvegardés localement');
    } catch (e) {
      debugPrint('❌ Erreur lors de la sauvegarde des cycles: $e');
    }
  }

  Future<void> loadCycles(String userId) async {
    try {
      await _loadCyclesFromStorage();
      debugPrint('✅ Cycles chargés pour l\'utilisateur: $userId');
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement des cycles: $e');
    }
  }

  Future<void> addCycle(String userId, CycleModel cycle) async {
    try {
      _cycles.insert(0, cycle);
      await _saveCyclesToStorage();
      notifyListeners();
      debugPrint('✅ Cycle ajouté: ${cycle.startDate}');
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'ajout du cycle: $e');
      rethrow;
    }
  }

  Future<void> updateCycle(String userId, CycleModel cycle) async {
    try {
      final index = _cycles.indexWhere((c) => c.id == cycle.id);
      if (index != -1) {
        _cycles[index] = cycle;
        await _saveCyclesToStorage();
        notifyListeners();
        debugPrint('✅ Cycle mis à jour: ${cycle.startDate}');
      }
    } catch (e) {
      debugPrint('❌ Erreur lors de la mise à jour du cycle: $e');
      rethrow;
    }
  }

  Future<void> deleteCycle(String userId, String cycleId) async {
    try {
      _cycles.removeWhere((c) => c.id == cycleId);
      await _saveCyclesToStorage();
      notifyListeners();
      debugPrint('✅ Cycle supprimé: $cycleId');
    } catch (e) {
      debugPrint('❌ Erreur lors de la suppression du cycle: $e');
      rethrow;
    }
  }
}