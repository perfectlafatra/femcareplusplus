// femcare_plus/lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cycle_provider.dart';
import '../providers/profile_provider.dart';
import '../styles/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/cycle_calculations.dart';
import '../utils/scroll_utils.dart';
import '../widgets/custom_button.dart';

/// 🏠 ÉCRAN D'ACCUEIL PRINCIPAL
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  bool _isInitialized = false;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  void _initializeApp() async {
    await Future.delayed(const Duration(milliseconds: 100));

    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
      _loadDataInBackground();
    }
  }

  void _loadDataInBackground() async {
    final cycleProvider = Provider.of<CycleProvider>(context, listen: false);
    await cycleProvider.loadCycles('current_user_id');

    if (mounted) {
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);

    if (!_isInitialized) {
      return _buildLoadingScreen('Initialisation...');
    }

    if (!profileProvider.hasProfile) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/profile_creation',
              (route) => false,
        );
      });
      return _buildLoadingScreen('Création de profil...');
    }

    if (_isLoadingData) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('FEMCARE+'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: _buildLoadingScreen('Chargement de vos données...'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('FEMCARE+'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.pushNamed(context, '/reminders');
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/cycle_input');
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppColors.primary,
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final cycleProvider = Provider.of<CycleProvider>(context);

    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerHeader(profileProvider),
                _buildDrawerItem(
                  context,
                  Icons.home,
                  'Accueil',
                      () => _navigateAndCloseDrawer(context, '/'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.calendar_today,
                  'Calendrier Fertilité',
                      () => _navigateAndCloseDrawer(context, '/calendar'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.show_chart,
                  'Graphiques',
                      () => _navigateAndCloseDrawer(context, '/charts'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.book,
                  'Journal',
                      () => _navigateAndCloseDrawer(context, '/journal'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.school,
                  'Éducation',
                      () => _navigateAndCloseDrawer(context, '/education'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.notifications,
                  'Rappels',
                      () => _navigateAndCloseDrawer(context, '/reminders'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.analytics,
                  'Statistiques',
                      () => _navigateAndCloseDrawer(context, '/statistics'),
                ),
                const Divider(),
                _buildDrawerItem(
                  context,
                  Icons.settings,
                  'Paramètres',
                      () => _navigateAndCloseDrawer(context, '/settings'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.help,
                  'Aide',
                      () => _navigateAndCloseDrawer(context, '/help'),
                ),
                _buildDrawerItem(
                  context,
                  Icons.info,
                  'À propos',
                      () => _navigateAndCloseDrawer(context, '/about'),
                ),
                const Divider(),
                _buildProfileManagementSection(context, profileProvider, cycleProvider),
              ],
            ),
          ),
          _buildDrawerFooter(),
        ],
      ),
    );
  }

  Widget _buildProfileManagementSection(BuildContext context, ProfileProvider profileProvider, CycleProvider cycleProvider) {
    return Column(
      children: [
        _buildDrawerItem(
          context,
          Icons.person_off,
          'Changer de profil',
              () => _showProfileChangeDialog(context, profileProvider, cycleProvider),
        ),
        _buildDrawerItem(
          context,
          Icons.delete_forever,
          'Supprimer le profil',
              () => _showDeleteProfileDialog(context, profileProvider, cycleProvider),
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildDrawerHeader(ProfileProvider profileProvider) {
    return DrawerHeader(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFFDB2777)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 25,
            child: profileProvider.currentProfile != null
                ? Text(
              profileProvider.currentProfile!.avatar,
              style: const TextStyle(fontSize: 20),
            )
                : const Icon(
              Icons.female,
              color: AppColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profileProvider.currentProfile?.name ?? 'FEMCARE+',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profileProvider.currentProfile != null
                ? 'Cycle: ${profileProvider.currentProfile!.averageCycleLength} jours'
                : 'Votre santé féminine',
            style: const TextStyle(
              color: Color.fromRGBO(255, 255, 255, 230),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Text(
        'Prenez soin de vous 💕',
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  void _navigateAndCloseDrawer(BuildContext context, String routeName) {
    Navigator.pop(context);
    Navigator.pushNamed(context, routeName);
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    final isCurrentRoute = ModalRoute.of(context)?.settings.name == '/';
    final color = isDestructive ? Colors.red : (isCurrentRoute ? AppColors.primary : AppColors.secondary);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isCurrentRoute && !isDestructive ? AppColors.primary.withAlpha(25) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: color,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isCurrentRoute ? FontWeight.w600 : FontWeight.normal,
            color: color,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  void _showProfileChangeDialog(BuildContext context, ProfileProvider profileProvider, CycleProvider cycleProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Changer de profil'),
          content: const Text(
            'Voulez-vous vraiment créer un nouveau profil ?\n\n'
                'Vos données actuelles seront conservées mais vous devrez créer un nouveau profil utilisateur.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/profile_creation',
                      (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Créer nouveau profil', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteProfileDialog(BuildContext context, ProfileProvider profileProvider, CycleProvider cycleProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Supprimer le profil'),
          content: const Text(
            '⚠️ ACTION IRRÉVERSIBLE ⚠️\n\n'
                'Voulez-vous vraiment supprimer votre profil et toutes vos données ?\n\n'
                'Cette action supprimera :\n'
                '• Votre profil utilisateur\n'
                '• Tous vos cycles enregistrés\n'
                '• Votre historique complet\n'
                '• Vos statistiques\n\n'
                'Cette action ne peut pas être annulée !',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                Navigator.pop(context);
                await _performProfileDeletion(context, profileProvider, cycleProvider);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('TOUT SUPPRIMER', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performProfileDeletion(BuildContext context, ProfileProvider profileProvider, CycleProvider cycleProvider) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Suppression en cours...'),
              ],
            ),
          );
        },
      );

      await profileProvider.deleteProfile();
      cycleProvider.cycles.clear();

      if (context.mounted) {
        Navigator.pop(context);
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/profile_creation',
              (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil et données supprimés avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la suppression: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildBody(BuildContext context) {
    final cycleProvider = Provider.of<CycleProvider>(context);
    final profileProvider = Provider.of<ProfileProvider>(context);

    return ScrollUtils.buildProfessionalScrollView(
      context: context,
      onRefresh: () async {
        await cycleProvider.loadCycles('current_user_id');
      },
      children: [
        _buildWelcomeHeader(profileProvider),
        const SizedBox(height: 16),
        _buildFertilityOverview(cycleProvider, profileProvider),
        const SizedBox(height: 16),
        _buildPredictionsSection(context, cycleProvider, profileProvider),
        const SizedBox(height: 24),
        _buildFeatureGrid(context),
        const SizedBox(height: 24),
        _buildRecentActivity(context, cycleProvider),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildWelcomeHeader(ProfileProvider profileProvider) {
    return ScrollUtils.buildSectionContainer(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profileProvider.currentProfile != null
                      ? 'Bonjour, ${profileProvider.currentProfile!.name}! 👋'
                      : 'Bienvenue sur FEMCARE+',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profileProvider.currentProfile != null
                      ? 'Votre cycle moyen: ${profileProvider.currentProfile!.averageCycleLength} jours'
                      : 'Votre compagnon pour le suivi de votre cycle menstruel',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: profileProvider.currentProfile != null
                ? Text(
              profileProvider.currentProfile!.avatar,
              style: const TextStyle(fontSize: 20),
            )
                : Icon(
              Icons.female,
              color: AppColors.primary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFertilityOverview(CycleProvider cycleProvider, ProfileProvider profileProvider) {
    if (cycleProvider.cycles.isEmpty) return const SizedBox();

    final currentFertility = _calculateCurrentFertility(cycleProvider, profileProvider);
    if (currentFertility == null) return const SizedBox();

    final probability = currentFertility['probability'] as int;
    final isSafe = currentFertility['isSafe'] as bool;
    final phase = currentFertility['phase'] as String;
    final description = currentFertility['description'] as String;

    return ScrollUtils.buildAnimatedCard(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSafe ? Colors.green.withAlpha(25) : Colors.orange.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSafe ? Icons.verified_user : Icons.favorite,
                color: isSafe ? Colors.green : Colors.orange,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Aujourd\'hui',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSafe ? Colors.green : Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSafe ? Colors.green.withAlpha(25) : Colors.orange.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          phase,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSafe ? Colors.green : Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$probability% de probabilité de grossesse',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic>? _calculateCurrentFertility(CycleProvider cycleProvider, ProfileProvider profileProvider) {
    if (cycleProvider.cycles.isEmpty) return null;

    try {
      final lastCycle = cycleProvider.cycles.first;
      final cycleLength = profileProvider.currentProfile?.averageCycleLength ?? 28;
      final today = DateTime.now();

      final probability = CycleCalculations.calculatePregnancyProbability(
          today,
          lastCycle.startDate,
          cycleLength
      );

      final phase = CycleCalculations.getFertilityPhase(probability);
      final isSafe = CycleCalculations.isSafeDay(today, lastCycle.startDate, cycleLength);
      final advice = CycleCalculations.getFertilityAdvice(probability);

      return {
        'probability': probability,
        'phase': phase,
        'isSafe': isSafe,
        'description': advice,
      };
    } catch (e) {
      debugPrint('Erreur calcul fertilité: $e');
      return null;
    }
  }

  Widget _buildPredictionsSection(BuildContext context, CycleProvider cycleProvider, ProfileProvider profileProvider) {
    if (cycleProvider.cycles.isEmpty) return const SizedBox();

    return FutureBuilder<Map<String, dynamic>>(
      future: _calculatePredictions(cycleProvider, profileProvider),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox();
        }

        final predictions = snapshot.data!;

        // ✅ CORRECTION : Vérification si c'est un message d'erreur
        if (predictions.containsKey('message')) {
          return ScrollUtils.buildSectionContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📊 Prédictions du Cycle',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  predictions['message'] as String,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          );
        }

        return ScrollUtils.buildSectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📊 Prédictions du Cycle',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (predictions['nextPeriod'] != null)
                _buildPredictionItem(
                  'Prochaine période',
                  _formatDate(predictions['nextPeriod'] as DateTime),
                  Icons.calendar_today,
                  AppColors.primary,
                ),

              if (predictions['fertileStart'] != null && predictions['fertileEnd'] != null)
                _buildPredictionItem(
                  'Période fertile',
                  '${_formatDate(predictions['fertileStart'] as DateTime)} - ${_formatDate(predictions['fertileEnd'] as DateTime)}',
                  Icons.favorite,
                  Colors.green,
                ),

              if (predictions['ovulation'] != null)
                _buildPredictionItem(
                  'Ovulation estimée',
                  _formatDate(predictions['ovulation'] as DateTime),
                  Icons.egg,
                  Colors.orange,
                ),

              if (predictions['regularity'] != null)
                _buildPredictionItem(
                  'Régularité du cycle',
                  '${predictions['regularity']}%',
                  Icons.trending_up,
                  AppColors.accent,
                ),

              if (predictions['pregnancyPossibility'] != null)
                _buildPredictionItem(
                  'État actuel',
                  predictions['pregnancyPossibility'] as String,
                  Icons.pregnant_woman,
                  Colors.pink,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPredictionItem(String title, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _calculatePredictions(
      CycleProvider cycleProvider,
      ProfileProvider profileProvider
      ) async {
    final cycles = cycleProvider.cycles;

    // ✅ CORRECTION : Seulement les cycles complets
    final completeCycles = cycles.where((cycle) => cycle.endDate != null).toList();
    if (completeCycles.isEmpty) return {'message': 'Aucun cycle complet enregistré'};

    try {
      final lastCycle = completeCycles.first;
      final averageLength = profileProvider.currentProfile?.averageCycleLength ?? 28;

      // Vérifier que le cycle n'est pas trop ancien
      final today = DateTime.now();
      final daysSinceLastCycle = today.difference(lastCycle.startDate).inDays;
      if (daysSinceLastCycle > 45) {
        return {'message': 'Cycle trop ancien pour des prédictions fiables'};
      }

      final nextPeriod = CycleCalculations.predictNextPeriod(lastCycle.startDate, averageLength);
      final fertileWindow = CycleCalculations.calculateFertileWindow(nextPeriod, averageLength);

      final pregnancyPossibility = CycleCalculations.detectPregnancyPossibility(
          lastCycle.startDate,
          averageLength
      );

      // Calcul de régularité seulement avec cycles complets
      double regularity = 0.0;
      if (completeCycles.length >= 3) {
        int regularCount = 0;
        for (int i = 1; i < completeCycles.length; i++) {
          final currentLength = completeCycles[i].calculatedLength;
          final previousLength = completeCycles[i-1].calculatedLength;
          final diff = (currentLength - previousLength).abs();
          if (diff <= 3) regularCount++;
        }
        regularity = (regularCount / (completeCycles.length - 1)) * 100;
      }

      return {
        'nextPeriod': nextPeriod,
        'fertileStart': fertileWindow['fertileStart'],
        'fertileEnd': fertileWindow['fertileEnd'],
        'ovulation': fertileWindow['ovulationDate'],
        'regularity': regularity.round(),
        'pregnancyPossibility': pregnancyPossibility,
      };
    } catch (e) {
      debugPrint('Erreur calcul prédictions: $e');
      return {'message': 'Erreur lors du calcul des prédictions'};
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildFeatureGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fonctionnalités',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            _buildFeatureCard(
              'Calendrier Fertilité',
              Icons.calendar_today,
              AppColors.primary,
                  () => Navigator.pushNamed(context, '/calendar'),
            ),
            _buildFeatureCard(
              'Graphiques',
              Icons.show_chart,
              AppColors.accent,
                  () => Navigator.pushNamed(context, '/charts'),
            ),
            _buildFeatureCard(
              'Journal',
              Icons.book,
              const Color(0xFF8B5CF6),
                  () => Navigator.pushNamed(context, '/journal'),
            ),
            _buildFeatureCard(
              'Éducation',
              Icons.school,
              const Color(0xFF06B6D4),
                  () => Navigator.pushNamed(context, '/education'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return ScrollUtils.buildAnimatedCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, CycleProvider cycleProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Activité récente',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Spacer(),
            if (cycleProvider.cycles.isNotEmpty)
              Text(
                '${cycleProvider.cycles.length} cycle(s)',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.secondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (cycleProvider.cycles.isEmpty)
          ScrollUtils.buildSectionContainer(
            child: Column(
              children: [
                Icon(
                  Icons.autorenew,
                  size: 72,
                  color: AppColors.secondary.withAlpha(76),
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucun cycle enregistré',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Commencez à suivre votre cycle menstruel pour voir vos prédictions de fertilité',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.secondary.withAlpha(178),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Commencer le suivi',
                  onPressed: () {
                    Navigator.pushNamed(context, '/cycle_input');
                  },
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (int index = 0; index < cycleProvider.cycles.length; index++)
                _buildCycleItem(context, cycleProvider.cycles[index], cycleProvider.cycles.length - index),
            ],
          ),
      ],
    );
  }

  Widget _buildCycleItem(BuildContext context, dynamic cycle, int cycleNumber) {
    return ScrollUtils.buildAnimatedCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.autorenew,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(
          'Cycle $cycleNumber - ${formatDate(cycle.startDate)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${cycle.length ?? cycle.calculatedLength} jours • ${cycle.symptoms.length} symptôme(s)',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: AppColors.secondary.withAlpha(127),
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Détails du cycle du ${formatDate(cycle.startDate)}'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }
}