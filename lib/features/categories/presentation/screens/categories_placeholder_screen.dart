import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesPlaceholderScreen extends StatelessWidget {
  const CategoriesPlaceholderScreen({super.key});

  static const List<(String, IconData)> _categories = [
    ('Food', Icons.fastfood_rounded),
    ('Groceries', Icons.shopping_basket_rounded),
    ('Drinks', Icons.local_drink_rounded),
    ('Essentials', Icons.local_grocery_store_rounded),
    ('Pizza', Icons.local_pizza_rounded),
    ('Chicken', Icons.restaurant_rounded),
    ('Sweets', Icons.cake_rounded),
    ('Fruits', Icons.apple_rounded),
    ('Snacks', Icons.lunch_dining_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(location: l10n.homeLocationLabel),
              const SizedBox(height: 12),
              Text(
                'Categories',
                style: AppTextStyles.display.copyWith(fontSize: 27),
              ),
              Text(
                'Find what you need',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              const _FilterPills(),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.94,
                ),
                itemBuilder: (BuildContext context, int index) {
                  final (String label, IconData icon) = _categories[index];
                  return _CategoryTile(label: label, icon: icon);
                },
              ),
              const SizedBox(height: 14),
              const _CategoryOfferCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.location});
  final String location;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const HettaLogo(width: 62, height: 48, excludeFromSemantics: true),
      const Spacer(),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surfaceCream.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.location, size: 16),
            const SizedBox(width: 3),
            Text(
              location == 'Choose delivery location' ? 'Alexandria' : location,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Icon(AppIcons.chevronDown, size: 16),
          ],
        ),
      ),
      const SizedBox(width: 8),
      const Icon(Icons.notifications_none_rounded, size: 25),
    ],
  );
}

class _FilterPills extends StatelessWidget {
  const _FilterPills();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        _Pill(label: 'All', selected: true),
        _Pill(label: 'Food'),
        _Pill(label: 'Groceries'),
        _Pill(label: 'Drinks'),
        _Pill(label: 'Essentials'),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.selected = false});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsetsDirectional.only(end: 6),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: selected ? AppColors.onPrimary : AppColors.surfaceCream,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      label,
      style: AppTextStyles.caption.copyWith(
        color: selected ? AppColors.onSecondary : AppColors.onPrimary,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceCream,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 40, color: AppColors.accent),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _CategoryOfferCard extends StatelessWidget {
  const _CategoryOfferCard();

  @override
  Widget build(BuildContext context) => Container(
    height: 104,
    decoration: BoxDecoration(
      color: AppColors.primaryDeep,
      borderRadius: BorderRadius.circular(18),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 150, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Special Offers',
                style: AppTextStyles.title.copyWith(
                  color: AppColors.onSecondary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Up to 50% OFF',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          end: -28,
          top: -10,
          bottom: -18,
          child: Image.asset(
            'assets/images/home/offer_pizza.png',
            width: 180,
            fit: BoxFit.contain,
          ),
        ),
      ],
    ),
  );
}
