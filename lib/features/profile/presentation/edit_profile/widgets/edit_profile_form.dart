import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hetta/features/auth/presentation/change_password/change_password_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_cubit.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_state.dart';
import 'package:hetta/features/profile/presentation/edit_profile/widgets/profile_avatar_picker.dart';
import 'package:hetta/features/profile/presentation/edit_profile/widgets/profile_field_tile.dart';
import 'package:hetta/features/profile/presentation/edit_profile/widgets/profile_info_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The photo, the editable name and phone, the email and the shortcuts.
class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key, required this.state});

  final EditProfileReady state;

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  // The controllers start from the saved values; after that the cubit holds
  // what the user typed.
  late final TextEditingController _name = TextEditingController(
    text: widget.state.fullName,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.state.phone,
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _nameError(AppLocalizations l10n, ValidationError? error) =>
      error == null ? null : l10n.nameRequired;

  String? _phoneError(AppLocalizations l10n, ValidationError? error) =>
      error == null ? null : l10n.phoneInvalid;

  /// Opens the gallery and uploads the chosen picture as the profile photo.
  Future<void> _pickPhoto() async {
    final EditProfileCubit cubit = context.read<EditProfileCubit>();
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null) return;
    final String extension = picked.name.toLowerCase().endsWith('.png')
        ? 'png'
        : 'jpg';
    await cubit.changePhoto(await picked.readAsBytes(), extension: extension);
  }

  Future<void> _changePassword() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (await ChangePasswordSheet.show(context) && mounted) {
      AppSnackBar.success(context, l10n.passwordChanged);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EditProfileCubit cubit = context.read<EditProfileCubit>();
    final EditProfileReady state = widget.state;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        ProfileAvatarPicker(
          avatarUrl: state.profile.avatarUrl,
          isUploading: state.isUploadingPhoto,
          onChangePhoto: _pickPhoto,
        ),
        const SizedBox(height: 16),
        AppSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ProfileFieldTile(
                icon: AppIcons.person,
                label: l10n.profileFullName,
                controller: _name,
                errorText: _nameError(l10n, state.nameError),
                onChanged: cubit.changeName,
                textInputAction: TextInputAction.next,
              ),
              ProfileInfoTile(
                icon: AppIcons.mail,
                label: l10n.profileEmail,
                value: state.profile.email,
              ),
              ProfileFieldTile(
                icon: AppIcons.phone,
                label: l10n.profilePhone,
                controller: _phone,
                hint: l10n.profilePhoneHint,
                errorText: _phoneError(l10n, state.phoneError),
                onChanged: cubit.changePhone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
              ),
              ProfileInfoTile(
                icon: AppIcons.location,
                label: l10n.profileDeliveryAddress,
                value: l10n.profileMyAddresses,
                onTap: () => context.pushNamed(RouteNames.addresses),
                showDivider: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppSurfaceCard(
          padding: EdgeInsets.zero,
          child: ProfileInfoTile(
            icon: AppIcons.shield,
            value: l10n.profileChangePassword,
            onTap: _changePassword,
            showDivider: false,
          ),
        ),
      ],
    );
  }
}
