// femcare_plus/lib/screens/education_detail_screen.dart
import 'package:flutter/material.dart';

class EducationDetailScreen extends StatelessWidget {
  final Map<String, String> content;

  const EducationDetailScreen({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(content['title'] ?? 'Détail'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Titre principal ---
              Text(
                content['title'] ?? '',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
              const SizedBox(height: 16),

              // --- Catégorie (si disponible) ---
              if (content['category'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.pink.withValues(alpha: 0.1), // ✅ Correction ici
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    content['category']!,
                    style: const TextStyle(
                      color: Colors.pink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              const SizedBox(height: 20),

              // --- Contenu principal ---
              Text(
                content['content'] ?? '',
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
