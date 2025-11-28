// femcare_plus/lib/widgets/alert_banner.dart
import 'package:flutter/material.dart';
import '../styles/app_colors.dart';

class AlertBanner extends StatelessWidget {
  final String message;
  final AlertType type;
  final IconData? icon;
  final VoidCallback? onClose;

  const AlertBanner({
    super.key,
    required this.message,
    this.type = AlertType.info,
    this.icon,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ CORRECTION : Configuration par type d'alerte
    final (Color backgroundColor, Color textColor, IconData defaultIcon) = switch (type) {
      AlertType.success => (AppColors.success, Colors.white, Icons.check_circle),
      AlertType.warning => (AppColors.warning, Colors.white, Icons.warning),
      AlertType.error => (AppColors.error, Colors.white, Icons.error),
      AlertType.info => (AppColors.info, Colors.white, Icons.info),
    };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // ✅ CORRECTION : Icône d'alerte
            Icon(
              icon ?? defaultIcon,
              color: textColor,
              size: 20,
            ),
            const SizedBox(width: 12),

            // ✅ CORRECTION : Message flexible
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ✅ CORRECTION : Bouton de fermeture conditionnel
            if (onClose != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onClose,
                icon: Icon(
                  Icons.close,
                  color: textColor,
                  size: 18,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ✅ CORRECTION : Enum pour les types d'alerte
enum AlertType {
  success,
  warning,
  error,
  info,
}