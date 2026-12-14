import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/language_switch_button.dart';
import 'package:material_ui/material_ui.dart';

/// The page every auth screen sits on: the calm grey page with the brand
/// glow: safe area, tap anywhere to
/// close the keyboard, the language switch, and a scroll view so the form
/// stays reachable.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(28, 8, 28, 24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.page,
    body: AppGradientBackground(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: LanguageSwitchButton(),
              ),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}
