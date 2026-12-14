import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_staff_header.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/reports/cubit/reports_cubit.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/new_report_sheet.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/reports_search_list.dart';
import 'package:material_ui/material_ui.dart';

/// Reports, open ones first; + to write a new one.
class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ReportsCubit cubit = context.read<ReportsCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => NewReportSheet.show(context),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.reportNew),
      ),
      body: AppRoleBackground(
        child: Column(
          children: [
            // Customer service starts here, so there is nothing to go back to.
            if (context.canPop())
              AppBackHeader(title: l10n.reportsTitle)
            else
              AppStaffHeader(title: l10n.reportsTitle),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => cubit.load(silent: true),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    BlocBuilder<ReportsCubit, LoadState<List<Report>>>(
                      builder: (context, state) =>
                          AppLoadStateView<List<Report>>(
                            state: state,
                            loading: const SkeletonBox(height: 200),
                            onRetry: cubit.load,
                            isEmpty: (reports) => reports.isEmpty,
                            empty: AppEmptyView(
                              icon: AppIcons.support,
                              message: l10n.reportsEmpty,
                            ),
                            builder: (reports) => ReportsSearchList(
                              reports: reports,
                              onOpen: (report) async {
                                await context.pushNamed(
                                  RouteNames.reportThread,
                                  pathParameters: {'reportId': report.id},
                                  extra: report,
                                );
                                await cubit.load(silent: true);
                              },
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
