import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_state.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_paper_field.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/widgets/courier_vehicle_selector.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// The application: how they deliver, who they are and their papers. The
/// license fields appear for a motorcycle or a car.
class CourierApplyForm extends StatelessWidget {
  const CourierApplyForm({
    super.key,
    required this.state,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.age,
    required this.onVehicle,
    required this.onStudent,
    required this.onPaper,
  });

  final CourierApplyState state;
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController address;
  final TextEditingController city;
  final TextEditingController age;
  final ValueChanged<CourierVehicle> onVehicle;
  final ValueChanged<bool> onStudent;
  final void Function(CourierPaper paper, XFile picked) onPaper;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool idle = state.uploading == null && !state.isSending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.courierVehicleTitle),
        CourierVehicleSelector(selected: state.vehicle, onSelected: onVehicle),
        AppSectionHeader(title: l10n.courierAboutTitle),
        AppTextField(
          label: l10n.courierNameLabel,
          hint: l10n.courierNameHint,
          controller: name,
          prefixIcon: AppIcons.person,
          textInputAction: TextInputAction.next,
        ),
        AppTextField(
          label: l10n.courierPhoneLabel,
          hint: '01xxxxxxxxx',
          controller: phone,
          prefixIcon: AppIcons.phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
        ),
        AppTextField(
          label: l10n.courierAddressLabel,
          hint: l10n.courierAddressHint,
          controller: address,
          prefixIcon: AppIcons.location,
          textInputAction: TextInputAction.next,
        ),
        AppTextField(
          label: l10n.courierCityLabel,
          hint: l10n.courierCityHint,
          controller: city,
          prefixIcon: AppIcons.city,
          textInputAction: TextInputAction.next,
        ),
        AppTextField(
          label: l10n.courierAgeLabel,
          hint: l10n.courierAgeHint,
          controller: age,
          prefixIcon: AppIcons.age,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
        ),
        // Its own Material: the page background would hide the ripple.
        Material(
          type: MaterialType.transparency,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(AppIcons.student),
            title: Text(l10n.courierStudent),
            value: state.isStudent,
            onChanged: onStudent,
          ),
        ),
        AppSectionHeader(title: l10n.courierPapersTitle),
        Text(
          l10n.courierPapersHint,
          style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
        ),
        const SizedBox(height: 12),
        for (final CourierPaper paper in state.neededPapers)
          CourierPaperField(
            paper: paper,
            added: state.papers.containsKey(paper),
            isUploading: state.uploading == paper,
            enabled: idle,
            onPicked: (picked) => onPaper(paper, picked),
          ),
      ],
    );
  }
}
