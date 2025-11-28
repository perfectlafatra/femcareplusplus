//femcare_plus\lib\screens\cycle_input_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cycle_model.dart';
import '../providers/cycle_provider.dart';
import '../widgets/custom_button.dart';
import '../utils/date_utils.dart';

class CycleInputScreen extends StatefulWidget {
  const CycleInputScreen({super.key});

  @override
  CycleInputScreenState createState() => CycleInputScreenState();
}

class CycleInputScreenState extends State<CycleInputScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _startDate;
  DateTime? _endDate;
  final List<String> _symptoms = [];
  final TextEditingController _notesController = TextEditingController();
  final List<String> _availableSymptoms = [
    'Crampes abdominales',
    'Maux de tête',
    'Douleurs lombaires',
    'Seins sensibles',
    'Fatigue',
    'Acné',
    'Ballonnements',
    'Nausées',
    'Fringales',
    'Sautes d\'humeur'
  ];

  @override
  Widget build(BuildContext context) {
    final cycleProvider = Provider.of<CycleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un cycle'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Date de début
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Date de début',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
                controller: TextEditingController(
                  text: _startDate != null
                      ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                      : '',
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() {
                      _startDate = date;
                      // Calculer la date de fin par défaut (28 jours)
                      if (_endDate == null) {
                        _endDate = date.add(const Duration(days: 28));
                      }
                    });
                  }
                },
                validator: (value) => _startDate == null ? 'Sélectionnez une date de début' : null,
              ),
              const SizedBox(height: 16),

              // Date de fin
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Date de fin',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
                controller: TextEditingController(
                  text: _endDate != null
                      ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                      : '',
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _startDate?.add(const Duration(days: 28)) ?? DateTime.now(),
                    firstDate: _startDate ?? DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() {
                      _endDate = date;
                    });
                  }
                },
                validator: (value) => _endDate == null ? 'Sélectionnez une date de fin' : null,
              ),
              const SizedBox(height: 16),

              // Symptômes
              const Text(
                'Symptômes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableSymptoms.map((symptom) {
                  final isSelected = _symptoms.contains(symptom);
                  return FilterChip(
                    label: Text(symptom),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _symptoms.add(symptom);
                        } else {
                          _symptoms.remove(symptom);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optionnel)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Bouton Enregistrer
              CustomButton(
                text: 'Enregistrer le cycle',
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _startDate != null && _endDate != null) {
                    try {
                      // Calculer la longueur du cycle
                      final length = _endDate!.difference(_startDate!).inDays + 1;

                      final cycle = CycleModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        startDate: _startDate!,
                        endDate: _endDate!,
                        length: length,
                        symptoms: _symptoms,
                        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
                        createdAt: DateTime.now(),
                      );

                      // TODO: Remplacer 'userId' par l'ID utilisateur réel
                      final userId = 'current_user_id';
                      await cycleProvider.addCycle(userId, cycle);

                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cycle enregistré avec succès!')),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erreur: $e')),
                        );
                      }
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
}