// femcare_plus/lib/screens/profile_creation_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/custom_button.dart';

class ProfileCreationScreen extends StatefulWidget {
  const ProfileCreationScreen({super.key});

  @override
  ProfileCreationScreenState createState() => ProfileCreationScreenState();
}

class ProfileCreationScreenState extends State<ProfileCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  int _cycleLength = 28;
  String? _selectedAvatar;

  final List<String> _availableAvatars = [
    '🌸', '🌺', '🌷', '🌼', '💮', '🏵️', '🥀', '🌻',
    '🌹', '💐', '🦋', '🐞', '🐬', '🦄', '🌈', '⭐'
  ];

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer votre profil'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // --- Sélection de l'avatar ---
              const Text(
                'Choisissez votre avatar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _availableAvatars.map((avatar) {
                  final isSelected = _selectedAvatar == avatar;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAvatar = avatar;
                      });
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.pink.shade100 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: isSelected ? Colors.pink : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          avatar,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // --- Nom ---
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Votre nom',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer votre nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Durée moyenne du cycle ---
              const Text(
                'Durée moyenne de votre cycle (jours)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Slider(
                value: _cycleLength.toDouble(),
                min: 21,
                max: 35,
                divisions: 14,
                label: '$_cycleLength jours',
                onChanged: (value) {
                  setState(() {
                    _cycleLength = value.round();
                  });
                },
              ),
              Text(
                '$_cycleLength jours',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'La durée moyenne est de 28 jours, mais elle peut varier entre 21 et 35 jours.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // --- Bouton de création ---
              CustomButton(
                text: 'Créer mon profil',
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    // Capture un contexte local avant l'appel asynchrone
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);

                    try {
                      await profileProvider.createProfile(
                        name: _nameController.text,
                        averageCycleLength: _cycleLength,
                        avatar: _selectedAvatar ?? '🌸',
                      );

                      if (!mounted) return; // Vérifie le montage juste après await

                      navigator.pushNamedAndRemoveUntil('/', (route) => false);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Profil créé avec succès!')),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(content: Text('Erreur: $e')),
                      );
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
    _nameController.dispose();
    super.dispose();
  }
}
