import 'package:material_ui/material_ui.dart';

/// Two answers side by side: a quiet "no" and a filled "yes".
class ChatAnswerRow extends StatelessWidget {
  const ChatAnswerRow({
    super.key,
    required this.yes,
    required this.no,
    required this.onAnswer,
  });

  final String yes;
  final String no;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: OutlinedButton(
          onPressed: () => onAnswer(false),
          child: Text(no),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: FilledButton(onPressed: () => onAnswer(true), child: Text(yes)),
      ),
    ],
  );
}
