// femcare_plus/lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// 🏠 ÉCRANS DE L'APPLICATION
import 'screens/home_screen.dart';
import 'screens/profile_creation_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/cycle_input_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/education_screen.dart';
import 'screens/education_detail_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/charts_screen.dart';
import 'screens/statistics_screen.dart';

// 🎨 STYLES ET THÈMES
import 'styles/app_theme.dart';
import 'styles/app_colors.dart';

// 🔧 PROVIDERS (GESTION D'ÉTAT)
import 'providers/cycle_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/journal_provider.dart';

// 🔔 SERVICES
import 'services/notification_service.dart';

// 🎯 UTILITAIRES
import 'utils/scroll_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialisé avec succès');
  } catch (e) {
    debugPrint('❌ Erreur d\'initialisation Firebase: $e');
  }

  try {
    final notificationService = NotificationService();
    await notificationService.initialize();
    debugPrint('✅ Service de notifications initialisé avec succès');
  } catch (e) {
    debugPrint('❌ Erreur initialisation notifications: $e');
  }

  runApp(const FemCarePlusApp());
}

class FemCarePlusApp extends StatelessWidget {
  const FemCarePlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => CycleProvider()),
        ChangeNotifierProvider(create: (_) => JournalProvider()),
      ],
      child: MaterialApp(
        title: 'FEMCARE+ - Suivi Menstruel Intelligent',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/profile_creation': (context) => const ProfileCreationScreen(),
          '/calendar': (context) => const CalendarScreen(),
          '/cycle_input': (context) => const CycleInputScreen(),
          '/journal': (context) => const JournalScreen(),
          '/charts': (context) => const ChartsScreen(),
          '/statistics': (context) => const StatisticsScreen(),
          '/education': (context) => const EducationScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/reminders': (context) => const RemindersScreen(),
          '/help': (context) => const HelpScreen(),
          '/about': (context) => const AboutScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/education_detail') {
            final args = settings.arguments;
            if (args is Map<String, String>) {
              return MaterialPageRoute(
                builder: (context) => EducationDetailScreen(content: args),
              );
            }
          }
          return null;
        },
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(1.0),
              alwaysUse24HourFormat: true,
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

// 🔔 ÉCRAN DES RAPPELS
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rappels Intelligents'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ScrollUtils.buildStructuredScrollView(
        sections: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha((0.1 * 255).round()),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Rappels Intelligents',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bientôt disponible !\n\n'
                    'Recevez des rappels personnalisés pour :\n'
                    '• Le début de votre période fertile\n'
                    '• L\'ovulation\n'
                    '• La prochaine période menstruelle\n'
                    '• La prise de vos symptômes',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.build, size: 16, color: Colors.orange),
                    SizedBox(width: 8),
                    Text(
                      'En cours de développement',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ❓ ÉCRAN D'AIDE
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Centre d\'Aide'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ScrollUtils.buildStructuredScrollView(
        sections: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha((0.9 * 255).round()),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.help_center,
                  size: 80,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Centre d\'Aide & Support',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nous préparons une documentation complète pour vous accompagner :\n\n'
                    '• Guide d\'utilisation de l\'application\n'
                    '• Méthode symptothermique expliquée\n'
                    '• FAQ sur le suivi menstruel\n'
                    '• Conseils pour une utilisation optimale\n'
                    '• Support technique dédié',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: const [
                    Text(
                      'Besoin d\'aide immédiate ?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Contactez notre équipe support :\nsupport@femcareplus.com',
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
          ),
        ],
      ),
    );
  }
}

// ℹ️ ÉCRAN À PROPOS
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('À Propos'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: ScrollUtils.buildProfessionalScrollView(
        context: context,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.female,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'FEMCARE+',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Votre compagnon intelligent pour la santé reproductive',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.secondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              _buildFeatureCard(
                Icons.medical_services,
                'Suivi Scientifique',
                'Basé sur la méthode symptothermique reconnue par l\'OMS',
              ),
              const SizedBox(height: 16),
              _buildFeatureCard(
                Icons.insights,
                'Analyses Intelligentes',
                'Prédictions précises de fertilité et cycles menstruels',
              ),
              const SizedBox(height: 16),
              _buildFeatureCard(
                Icons.security,
                'Confidentialité Totale',
                'Vos données restent privées et sécurisées',
              ),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informations Techniques',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Version', '1.0.0'),
                    _buildInfoRow('Dernière mise à jour', 'Novembre 2024'),
                    _buildInfoRow('Compatibilité', 'Android & iOS'),
                    _buildInfoRow('Méthode', 'Symptothermique (OMS)'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha((0.95 * 255).round()),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: const [
                    Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 24,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Développé avec soin pour votre bien-être quotidien',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(IconData icon, String title, String description) {
    return ScrollUtils.buildAnimatedCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha((0.9 * 255).round()),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}