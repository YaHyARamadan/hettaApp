import 'package:flutter/services.dart';
import 'package:hetta/core/widgets/app_confirm_card.dart';
import 'package:material_ui/material_ui.dart';

/// A confirmation for actions that are hard to undo: it rises and scales in
/// over a dimmed page, with the icon in a softly pulsing ring, the question,
/// and two full-width buttons (the confirm one on top, in the thumb's way).
/// Set [destructive] for the red confirm button.
abstract final class AppConfirmDialog {
  /// Shows the dialog and returns true when the user confirmed it.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    IconData? icon,
    bool destructive = false,
  }) async {
    HapticFeedback.lightImpact();
    final bool? confirmed = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: const Color(0x8A0B0D12),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, _, _) => AppConfirmCard(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        icon: icon,
        destructive: destructive,
      ),
      transitionBuilder: (context, animation, _, child) {
        final CurvedAnimation curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1).animate(curve),
            child: child,
          ),
        );
      },
    );
    return confirmed ?? false;
  }
}
