import 'package:material_ui/material_ui.dart';

/// A page title: one line, quiet and steady. It used to rise in and shine;
/// a calm brand keeps titles still, so it is plain text now.
class AppAnimatedTitle extends StatelessWidget {
  const AppAnimatedTitle(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textAlign: textAlign,
    style: style,
  );
}
