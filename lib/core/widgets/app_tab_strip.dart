import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A row of pill tabs that scrolls sideways, for switching what a page
/// shows without leaving it (categories, order filters, menu sections).
/// The chosen tab is the Hetta yellow with dark text; the others are quiet
/// outlines. Follows [controller] (or the DefaultTabController above), so
/// a swipe of the pages moves the chosen pill and brings it into view.
class AppTabStrip extends StatefulWidget {
  const AppTabStrip({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
  });

  final List<Widget> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  static const double height = 52;

  @override
  State<AppTabStrip> createState() => _AppTabStripState();
}

class _AppTabStripState extends State<AppTabStrip> {
  TabController? _controller;
  late List<GlobalKey> _keys = _newKeys();

  List<GlobalKey> _newKeys() => [for (final _ in widget.tabs) GlobalKey()];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen(widget.controller ?? DefaultTabController.maybeOf(context));
  }

  @override
  void didUpdateWidget(AppTabStrip old) {
    super.didUpdateWidget(old);
    if (old.tabs.length != widget.tabs.length) _keys = _newKeys();
    _listen(widget.controller ?? DefaultTabController.maybeOf(context));
  }

  void _listen(TabController? controller) {
    if (controller == _controller) return;
    _controller?.removeListener(_changed);
    _controller = controller?..addListener(_changed);
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final int index = _controller?.index ?? 0;
    final BuildContext? tab = index < _keys.length
        ? _keys[index].currentContext
        : null;
    if (tab != null) {
      Scrollable.ensureVisible(
        tab,
        alignment: 0.5,
        duration: AppMotion.medium,
        curve: AppMotion.emphasized,
      );
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_changed);
    super.dispose();
  }

  void _select(int index) {
    _controller?.animateTo(index);
    widget.onTap?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final int selected = _controller?.index ?? 0;
    return SizedBox(
      height: AppTabStrip.height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: widget.tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final bool chosen = index == selected;
          return Semantics(
            key: _keys[index],
            button: true,
            selected: chosen,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: AppRadii.pill,
                onTap: () => _select(index),
                child: AnimatedContainer(
                  duration: AppMotion.short,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: chosen ? AppColors.primary : AppColors.surface,
                    borderRadius: AppRadii.pill,
                    border: Border.all(
                      color: chosen ? AppColors.primary : AppColors.line,
                    ),
                  ),
                  child: DefaultTextStyle.merge(
                    style: AppTextStyles.body.copyWith(
                      fontWeight: chosen ? FontWeight.w700 : FontWeight.w600,
                      color: chosen ? AppColors.onPrimary : AppColors.ink700,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 18,
                        color: chosen ? AppColors.onPrimary : AppColors.ink500,
                      ),
                      child: widget.tabs[index],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
