import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/reports/presentation/reports/cubit/reports_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// A subject, an optional order number and what happened. It reaches every
/// customer service account at once.
class NewReportSheet extends StatefulWidget {
  const NewReportSheet({super.key, this.orderId});

  /// Filled in when the customer came from an order or the checkout.
  final String? orderId;

  static Future<void> show(BuildContext context, {String? orderId}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<ReportsCubit>(),
          child: NewReportSheet(orderId: orderId),
        ),
      );

  @override
  State<NewReportSheet> createState() => _NewReportSheetState();
}

class _NewReportSheetState extends State<NewReportSheet> {
  final TextEditingController _subject = TextEditingController();
  late final TextEditingController _order = TextEditingController(
    text: widget.orderId ?? '',
  );
  final TextEditingController _body = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _subject.dispose();
    _order.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    final String order = _order.text.replaceAll(RegExp('[^0-9]'), '');
    final Failure? failure = await context.read<ReportsCubit>().open(
      subject: _subject.text,
      body: _body.text,
      orderId: order.isEmpty ? null : order,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure == null) {
      Navigator.of(context).pop();
      AppSnackBar.success(context, l10n.reportSent);
    } else {
      AppSnackBar.error(
        context,
        failure is ValidationFailure
            ? l10n.reportInvalid
            : failureMessage(l10n, failure),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.reportNew, style: AppTextStyles.title),
            Text(l10n.supportProblemHint, style: AppTextStyles.caption),
            const SizedBox(height: 8),
            AppTextField(
              label: l10n.reportSubject,
              hint: l10n.reportSubjectHint,
              controller: _subject,
            ),
            AppTextField(
              label: l10n.reportOrder,
              hint: '12345',
              controller: _order,
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _body,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              decoration: InputDecoration(hintText: l10n.reportBodyHint),
            ),
            const SizedBox(height: 8),
            AppButton(
              label: l10n.reportSend,
              isLoading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
