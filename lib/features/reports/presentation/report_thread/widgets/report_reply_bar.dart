import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:material_ui/material_ui.dart';

class ReportReplyBar extends StatefulWidget {
  const ReportReplyBar({super.key});

  @override
  State<ReportReplyBar> createState() => _ReportReplyBarState();
}

class _ReportReplyBarState extends State<ReportReplyBar> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_text.text.trim().isEmpty) return;
    if (await context.read<ReportThreadCubit>().reply(_text.text)) {
      _text.clear();
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _text,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).chatHint,
                filled: true,
                fillColor: AppColors.surfaceCream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.onSurface,
              foregroundColor: AppColors.primary,
            ),
            onPressed: _send,
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    ),
  );
}
