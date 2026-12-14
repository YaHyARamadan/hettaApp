import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/reports/presentation/evidence_report/cubit/evidence_report_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The case file of a money report: who, what, the payments and the whole
/// chat with times. Staff copy it into a police report or an email.
class EvidenceReportSheet extends StatelessWidget {
  const EvidenceReportSheet({super.key});

  static Future<void> show(BuildContext context, String reportId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider(
          create: (_) => getIt<EvidenceReportCubit>(param1: reportId)..load(),
          child: const EvidenceReportSheet(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: BlocBuilder<EvidenceReportCubit, LoadState<String>>(
            builder: (context, state) => AppLoadStateView<String>(
              state: state,
              loading: const SkeletonBox(height: 240),
              onRetry: context.read<EvidenceReportCubit>().load,
              builder: (text) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.evidenceReportTitle, style: AppTextStyles.title),
                  const SizedBox(height: 4),
                  Text(l10n.evidenceReportHint, style: AppTextStyles.caption),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: SelectableText(
                          text,
                          style: AppTextStyles.caption.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (context.mounted) {
                        AppSnackBar.success(context, l10n.evidenceReportCopied);
                      }
                    },
                    icon: const Icon(AppIcons.copy),
                    label: Text(l10n.evidenceReportCopy),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
