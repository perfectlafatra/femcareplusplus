//femcare_plus\lib\widgets\modal_dialog.dart
import 'package:flutter/material.dart';
import 'custom_button.dart';

class ModalDialog extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback onConfirm;

  const ModalDialog({super.key, required this.title, required this.content, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        CustomButton(text: 'Annuler', onPressed: () => Navigator.pop(context)),
        CustomButton(text: 'Confirmer', onPressed: onConfirm),
      ],
    );
  }
}