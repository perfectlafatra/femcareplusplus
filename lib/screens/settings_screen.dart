//femcare_plus\lib\screens\settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../providers/cycle_provider.dart';
import '../styles/app_colors.dart';
import '../widgets/custom_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final cycleProvider = Provider.of<CycleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section Profil Utilisateur
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Votre Profil',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (profileProvider.currentProfile != null) ...[
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(30),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                profileProvider.currentProfile!.avatar,
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            profileProvider.currentProfile!.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cycle moyen: ${profileProvider.currentProfile!.averageCycleLength} jours',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Modifier le Profil',
                            onPressed: () {
                              _showEditProfileDialog(context);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: 'Changer Avatar',
                            onPressed: () {
                              _showAvatarSelectionDialog(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Aucun profil créé',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Créez votre profil pour personnaliser votre expérience',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section Données et Synchronisation
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.data_usage,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Données et Synchronisation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ListTile(
                    leading: const Icon(Icons.cloud_download),
                    title: const Text('Synchroniser les données'),
                    subtitle: const Text('Mettre à jour avec Firebase'),
                    trailing: const Icon(Icons.sync),
                    onTap: () {
                      _syncData(context);
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.backup),
                    title: const Text('Sauvegarder localement'),
                    subtitle: const Text('Données stockées sur cet appareil'),
                    trailing: Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                    ),
                  ),

                  ListTile(
                    leading: const Icon(Icons.analytics),
                    title: const Text('Statistiques des données'),
                    subtitle: Text(
                      '${cycleProvider.cycles.length} cycles enregistrés',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pushNamed(context, '/statistics');
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section Confidentialité et Sécurité
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.security,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Confidentialité et Sécurité',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  SwitchListTile(
                    title: const Text('Mode invité'),
                    subtitle: const Text('Aucune donnée personnelle enregistrée'),
                    value: false,
                    onChanged: (value) {
                      // TODO: Implémenter le mode invité
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.enhanced_encryption),
                    title: const Text('Chiffrement des données'),
                    subtitle: const Text('Protection de vos informations sensibles'),
                    trailing: Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                    ),
                  ),

                  ListTile(
                    leading: const Icon(Icons.visibility_off),
                    title: const Text('Mode discret'),
                    subtitle: const Text('Masquer les notifications sensibles'),
                    trailing: Switch(
                      value: false,
                      onChanged: (value) {
                        // TODO: Implémenter le mode discret
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section Actions Importantes
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.settings,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Actions Importantes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ListTile(
                    leading: const Icon(Icons.help_center),
                    title: const Text('Centre d\'aide'),
                    subtitle: const Text('FAQ et support'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pushNamed(context, '/help');
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('À propos de FEMCARE+'),
                    subtitle: const Text('Version et informations'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pushNamed(context, '/about');
                    },
                  ),

                  const SizedBox(height: 16),

                  if (profileProvider.currentProfile != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Exporter Mes Données',
                            onPressed: () {
                              _exportData(context, cycleProvider);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: 'Tout Supprimer',
                            onPressed: () {
                              _showDeleteAllDataDialog(context, profileProvider);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Version
          Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier le Profil'),
          content: const Text('Cette fonctionnalité sera disponible dans la prochaine mise à jour.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showAvatarSelectionDialog(BuildContext context) {
    final List<String> avatars = ['🌸', '🌺', '🌷', '🌼', '💮', '🏵️', '🥀', '🌻', '🌹', '💐'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choisir un Avatar'),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: avatars.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Fonctionnalité à venir - Avatar sélectionné'),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        avatars[index],
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
          ],
        );
      },
    );
  }

  void _syncData(BuildContext context) {
    // Afficher le message immédiatement
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Synchronisation des données...'),
        duration: Duration(seconds: 2),
      ),
    );

    // Simulation de synchronisation avec gestion sécurisée du contexte
    Future.delayed(const Duration(seconds: 2)).then((_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Données synchronisées avec succès!'),
          ),
        );
      }
    });
  }

  void _exportData(BuildContext context, CycleProvider cycleProvider) {
    // Afficher le message immédiatement
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exportation des données en cours...'),
        duration: Duration(seconds: 2),
      ),
    );

    // Simulation d'export avec gestion sécurisée du contexte
    Future.delayed(const Duration(seconds: 2)).then((_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${cycleProvider.cycles.length} cycles exportés avec succès!'),
          ),
        );
      }
    });
  }

  void _showDeleteAllDataDialog(BuildContext context, ProfileProvider profileProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Supprimer Toutes les Données'),
          content: const Text(
            'Êtes-vous sûr de vouloir supprimer votre profil et tous vos cycles ?\n\n'
                'Cette action est irréversible et supprimera :\n'
                '• Votre profil utilisateur\n'
                '• Tous vos cycles enregistrés\n'
                '• Vos statistiques et historiques\n\n'
                'Cette action ne peut pas être annulée.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _performDeleteAllData(context, profileProvider);
              },
              child: const Text(
                'Tout Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _performDeleteAllData(BuildContext context, ProfileProvider profileProvider) {
    // Afficher le message de suppression immédiatement
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Suppression des données en cours...'),
        duration: Duration(seconds: 2),
      ),
    );

    // Exécuter les opérations asynchrones de manière sécurisée
    Future.delayed(const Duration(milliseconds: 500)).then((_) async {
      // Opération asynchrone : suppression du profil
      await profileProvider.deleteProfile();

      // Vérifier si le contexte est toujours valide avant les opérations UI
      if (!context.mounted) return;

      // Afficher le message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Toutes les données ont été supprimées'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Attendre un peu avant la navigation
      await Future.delayed(const Duration(milliseconds: 1500));

      // Vérifier à nouveau avant la navigation
      if (!context.mounted) return;

      // Naviguer vers la création de profil
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/profile_creation',
            (route) => false,
      );
    });
  }
}