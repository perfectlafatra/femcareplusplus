// femcare_plus\lib\screens\journal_screen.dart
import 'package:flutter/material.dart';
import '../providers/journal_provider.dart';
import '../models/journal_entry_model.dart';
import 'package:provider/provider.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final journalProvider = Provider.of<JournalProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
      ),
      body: journalProvider.entries.isEmpty
          ? const Center(
        child: Text(
          'Aucune entrée de journal\nCliquez sur + pour ajouter une entrée',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: journalProvider.entries.length,
        itemBuilder: (context, index) {
          final entry = journalProvider.entries[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(
                entry.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    entry.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        _formatDate(entry.date),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (entry.mood != null && entry.mood!.isNotEmpty) ...[
                        const SizedBox(width: 16),
                        Text(
                          'Humeur: ${entry.mood}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _showEntryDetails(context, entry);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddEntryDialog(context, journalProvider);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showEntryDetails(BuildContext context, JournalEntryModel entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(entry.content),
              const SizedBox(height: 16),
              if (entry.mood != null && entry.mood!.isNotEmpty)
                Text(
                  'Humeur: ${entry.mood}',
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Date: ${_formatDate(entry.date)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showAddEntryDialog(BuildContext context, JournalProvider journalProvider) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String? selectedMood;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Nouvelle entrée'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    decoration: const InputDecoration(
                      labelText: 'Contenu',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Humeur (optionnel)',
                      border: OutlineInputBorder(),
                    ),
                    // CORRECTION : utilisation de initialValue au lieu de value
                    initialValue: selectedMood,
                    items: const [
                      DropdownMenuItem(value: '😊', child: Text('😊 Heureuse')),
                      DropdownMenuItem(value: '😐', child: Text('😐 Neutre')),
                      DropdownMenuItem(value: '😢', child: Text('😢 Triste')),
                      DropdownMenuItem(value: '😡', child: Text('😡 En colère')),
                      DropdownMenuItem(value: '😴', child: Text('😴 Fatiguée')),
                      DropdownMenuItem(value: '🤒', child: Text('🤒 Malade')),
                    ],
                    onChanged: (String? value) {
                      setState(() {
                        selectedMood = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.isNotEmpty && contentController.text.isNotEmpty) {
                    try {
                      final newEntry = JournalEntryModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        date: DateTime.now(),
                        title: titleController.text,
                        content: contentController.text,
                        mood: selectedMood,
                        createdAt: DateTime.now(),
                      );

                      await journalProvider.addEntry(newEntry);

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Entrée ajoutée avec succès!')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erreur: $e')),
                        );
                      }
                    }
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Veuillez remplir le titre et le contenu')),
                      );
                    }
                  }
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );
  }
}