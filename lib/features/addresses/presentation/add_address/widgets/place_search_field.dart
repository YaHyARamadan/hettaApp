import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';
import 'package:hetta/features/addresses/presentation/add_address/widgets/place_suggestion_list.dart';
import 'package:material_ui/material_ui.dart';

/// The search box and, under it, the places it found.
class PlaceSearchField extends StatefulWidget {
  const PlaceSearchField({super.key});

  @override
  State<PlaceSearchField> createState() => _PlaceSearchFieldState();
}

class _PlaceSearchFieldState extends State<PlaceSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        Material(
          color: AppColors.surfaceCream,
          elevation: 3,
          borderRadius: BorderRadius.circular(28),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: (text) => context.read<AddAddressCubit>().searchChanged(
              text,
              languageCode,
            ),
            style: AppTextStyles.body.copyWith(color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: l10n.addAddressSearchHint,
              prefixIcon: const Icon(AppIcons.search),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        BlocBuilder<AddAddressCubit, AddAddressState>(
          buildWhen: (a, b) => a.suggestions != b.suggestions,
          builder: (context, state) => state.suggestions.isEmpty
              ? const SizedBox.shrink()
              : PlaceSuggestionList(
                  places: state.suggestions,
                  onChosen: (place) {
                    _controller.clear();
                    FocusScope.of(context).unfocus();
                    context.read<AddAddressCubit>().suggestionChosen(place);
                  },
                ),
        ),
      ],
    );
  }
}
