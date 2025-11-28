// femcare_plus/lib/widgets/symptom_card.dart
import 'package:flutter/material.dart';
import '../styles/app_colors.dart';

class SymptomCard extends StatelessWidget {
  final String symptom;
  final bool isSelected;
  final VoidCallback onTap;

  const SymptomCard({
    super.key,
    required this.symptom,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      // ✅ CORRECTION : Meilleure gestion des couleurs et états
      color: isSelected ? AppColors.primary : AppColors.surface,
      elevation: isSelected ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ CORRECTION : Icône d'état
              Icon(
                isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isSelected ? Colors.white : AppColors.secondary,
                size: 20,
              ),
              const SizedBox(width: 8),

              // ✅ CORRECTION : Texte avec style adaptatif
              Expanded(
                child: Text(
                  symptom,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}