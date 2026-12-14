import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:material_ui/material_ui.dart';

/// Interaction feedback for any tappable surface: a slight lift on hover
/// (mouse and web), a quick shrink while pressed. It only watches pointers,
/// so the child keeps its own tap handling (InkWell, buttons). One place,
/// so every card, tile and button feels the same.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.builder,
  });

  final Widget child;
  final bool enabled;

  /// Builds the child knowing whether the pointer hovers it, for surfaces
  /// that also deepen their shadow or border on hover.
  final Widget Function(BuildContext context, bool hovered, Widget child)?
  builder;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _hovered = false;
  bool _pressed = false;
  Offset _downAt = Offset.zero;

  double get _scale => !widget.enabled
      ? 1
      : _pressed
      ? 0.96
      : _hovered
      ? 1.025
      : 1;

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
    onEnter: (_) => _setHovered(true),
    onExit: (_) => _setHovered(false),
    child: Listener(
      onPointerDown: (event) {
        _downAt = event.position;
        _setPressed(true);
      },
      // A drag is a scroll, not a press: let go of the shrink.
      onPointerMove: (event) {
        if (_pressed && (event.position - _downAt).distance > kTouchSlop) {
          _setPressed(false);
        }
      },
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        // Hovered, the surface also lifts a little off the page.
        child: AnimatedSlide(
          offset: Offset(
            0,
            widget.enabled && _hovered && !_pressed ? -0.02 : 0,
          ),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: widget.builder == null
              ? widget.child
              : widget.builder!(
                  context,
                  widget.enabled && _hovered,
                  widget.child,
                ),
        ),
      ),
    ),
  );
}
