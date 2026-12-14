import 'package:flutter/services.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:material_ui/material_ui.dart';

/// A button that acts only after being held for [holdFor], so a stray tap
/// never takes an order. A darker band fills it while held; letting go
/// early empties it and shows [hint]. Screen readers activate it with a
/// plain double tap.
class AppHoldButton extends StatefulWidget {
  const AppHoldButton({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.hint,
    this.isLoading = false,
    this.holdFor = const Duration(milliseconds: 800),
  });

  final String label;
  final VoidCallback? onConfirmed;
  final String? hint;
  final bool isLoading;
  final Duration holdFor;

  @override
  State<AppHoldButton> createState() => _AppHoldButtonState();
}

class _AppHoldButtonState extends State<AppHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: widget.holdFor,
  )..addStatusListener(_onStatus);

  bool get _enabled => widget.onConfirmed != null && !widget.isLoading;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    HapticFeedback.mediumImpact();
    _hold.value = 0;
    widget.onConfirmed?.call();
  }

  void _start() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
    _hold.forward();
  }

  void _stop() {
    if (!_hold.isAnimating) return;
    _hold.reverse();
    final String? hint = widget.hint;
    if (hint != null) AppSnackBar.info(context, hint);
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: _enabled,
    label: widget.label,
    hint: widget.hint,
    onTap: _enabled ? widget.onConfirmed : null,
    excludeSemantics: true,
    child: GestureDetector(
      onTapDown: (_) => _start(),
      onTapUp: (_) => _stop(),
      onTapCancel: _stop,
      child: ClipRRect(
        borderRadius: AppRadii.cardAll,
        child: Container(
          height: 54,
          color: _enabled
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _hold,
                builder: (context, _) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: _hold.value,
                  child: ColoredBox(
                    color: AppColors.onPrimary.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Center(
                child: widget.isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            AppIcons.touch,
                            color: AppColors.onPrimary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.label,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.title.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
