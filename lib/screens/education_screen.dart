//femcare_plus\lib\screens\education_screen.dart
import 'package:flutter/material.dart';
import '../data/educational_content.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Éducation'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    // Grouper le contenu par catégorie
    final categories = _groupByCategory(educationalContent);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // En-tête
        _buildHeader(),
        const SizedBox(height: 20),

        // Liste des catégories avec contenu
        ...categories.entries.map((entry) => _buildCategorySection(context, entry.key, entry.value)),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink.shade50, Colors.purple.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📚 Centre Éducatif',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.pink,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Découvrez tout sur votre cycle menstruel et votre santé reproductive',
            style: TextStyle(
              fontSize: 14,
              color: Colors.pink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context, String category, List<Map<String, String>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          category,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.pink,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildEducationCard(context, item)),
      ],
    );
  }

  Widget _buildEducationCard(BuildContext context, Map<String, String> content) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigation vers le détail du contenu
          Navigator.pushNamed(
            context,
            '/education_detail',
            arguments: content,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      content['title']!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _getPreview(content['content']!),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              if (content['category'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(236, 72, 153, 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    content['category']!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.pink,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPreview(String content) {
    try {
      // Nettoyer le contenu markdown pour l'aperçu
      String cleanedContent = content
          .replaceAll('**', '')
          .replaceAll('•', '')
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .take(2)
          .join(' ')
          .trim();

      // Éviter l'erreur RangeError avec substring
      if (cleanedContent.length <= 100) {
        return cleanedContent;
      } else {
        return '${cleanedContent.substring(0, 100)}...';
      }
    } catch (e) {
      // Fallback en cas d'erreur
      return 'Découvrez cet article éducatif sur votre santé reproductive...';
    }
  }

  Map<String, List<Map<String, String>>> _groupByCategory(List<Map<String, String>> content) {
    final Map<String, List<Map<String, String>>> categories = {};

    for (var item in content) {
      final category = item['category'] ?? 'Général';
      if (!categories.containsKey(category)) {
        categories[category] = [];
      }
      categories[category]!.add(item);
    }

    return categories;
  }
}