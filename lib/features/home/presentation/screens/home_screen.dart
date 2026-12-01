import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_gradients.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/home/domain/entities/category.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/features/home/domain/entities/offer.dart';
import 'package:hetta/features/home/domain/entities/product.dart';
import 'package:hetta/features/home/presentation/cubit/home_cubit.dart';
import 'package:hetta/features/home/presentation/cubit/home_state.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:material_ui/material_ui.dart';

const String _heroRiderAsset =
    'assets/images/onboarding/onboarding_delivery.png';
const String _alexandriaPatternAsset =
    'assets/images/onboarding/Alexandria_patterns.webp';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.homeCubit});

  final HomeCubit? homeCubit;

  @override
  Widget build(BuildContext context) => homeCubit == null
      ? BlocProvider<HomeCubit>(
          create: (BuildContext context) => getIt<HomeCubit>(),
          child: const _HomeView(),
        )
      : BlocProvider<HomeCubit>.value(
          value: homeCubit!,
          child: const _HomeView(),
        );
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String languageCode = Localizations.localeOf(context).languageCode;
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeCubit>().loadHome(languageCode);
    });
  }

  Future<void> _refresh() => context.read<HomeCubit>().refresh(
    _languageCode ?? Localizations.localeOf(context).languageCode,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (HomeState previous, HomeState current) =>
          current is HomeLoaded &&
          current.refreshFailure != null &&
          (previous is! HomeLoaded ||
              previous.refreshFailure != current.refreshFailure),
      listener: (BuildContext context, HomeState state) {
        if (state case HomeLoaded(:final refreshFailure?)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(loginFailureMessage(l10n, refreshFailure)),
              ),
            );
        }
      },
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (BuildContext context, HomeState state) =>
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              ),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBodyBehindAppBar: true,
                body: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryVertical,
                  ),
                  child: SafeArea(
                    top: false,
                    child: RefreshIndicator(
                      color: AppColors.onPrimary,
                      backgroundColor: AppColors.surfaceCream,
                      onRefresh: _refresh,
                      child: _HomeScroll(state: state),
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }
}

class _HomeScroll extends StatelessWidget {
  const _HomeScroll({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HomeContent? content = switch (state) {
      HomeLoaded(:final content) => content,
      _ => null,
    };
    final bool loading = state is HomeInitial || state is HomeLoading;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _HomeHeader(content: content, loading: loading),
        ),
        SliverToBoxAdapter(child: _HeroSection()),
        SliverToBoxAdapter(child: _SearchBar()),
        if (state is HomeError)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _HomeErrorView(
              message: l10n.homeLoadError,
              retryLabel: l10n.homeRetry,
            ),
          )
        else if (loading) ...[
          const SliverToBoxAdapter(child: _CategorySkeleton()),
          const SliverToBoxAdapter(child: _OfferSkeleton()),
          const SliverToBoxAdapter(child: _ProductSkeleton()),
        ] else if (content != null) ...[
          if (content.categories.isNotEmpty)
            SliverToBoxAdapter(
              child: _CategoriesSection(categories: content.categories),
            ),
          if (content.offers.isNotEmpty)
            SliverToBoxAdapter(child: _OffersSection(offers: content.offers)),
          if (content.popularProducts.isNotEmpty)
            SliverToBoxAdapter(
              child: _PopularSection(products: content.popularProducts),
            ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.content, required this.loading});

  final HomeContent? content;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String city = content?.deliveryCity ?? l10n.homeLocationLabel;
    final bool unread = content?.hasUnreadNotifications ?? false;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 10,
        16,
        4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HettaLogo(
                width: 58,
                height: 48,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.appName,
                style: AppTextStyles.title.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: l10n.homeLocationLabel,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {},
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 170),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCream.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(AppIcons.location, size: 18),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(AppIcons.chevronDown, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                label: l10n.homeNotificationsLabel,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(AppIcons.notification, size: 26),
                      ),
                      if (unread)
                        PositionedDirectional(
                          top: 1,
                          end: 1,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      child: SizedBox(
        height: 258,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: -18,
              end: -18,
              bottom: 0,
              height: 64,
              child: Image.asset(
                _alexandriaPatternAsset,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.high,
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 24,
              width: 172,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeHeroLine1,
                    style: AppTextStyles.display.copyWith(fontSize: 26),
                  ),
                  Text(
                    l10n.homeHeroLine2,
                    style: AppTextStyles.display.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    height: 4,
                    width: 108,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              end: -10,
              bottom: 70,
              width: 216,
              height: 184,
              child: AppNetworkImage(
                source: _heroRiderAsset,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
      child: Semantics(
        button: true,
        label: l10n.homeSearchHint,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(28),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.surfaceCream,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(AppIcons.search, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.homeSearchHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onPrimary.withValues(alpha: 0.58),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double cardWidth = ((constraints.maxWidth - 36) / 4).clamp(
        64.0,
        104.0,
      );
      return SizedBox(
        height: 112,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (BuildContext context, int index) => SizedBox(
            width: cardWidth,
            child: _CategoryCard(category: categories[index]),
          ),
        ),
      );
    },
  );
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceCream,
    borderRadius: BorderRadius.circular(18),
    elevation: 1,
    child: InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: AppNetworkImage(
                source: category.imageUrl,
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _OffersSection extends StatefulWidget {
  const _OffersSection({required this.offers});

  final List<Offer> offers;

  @override
  State<_OffersSection> createState() => _OffersSectionState();
}

class _OffersSectionState extends State<_OffersSection> {
  late final PageController _controller = PageController(
    viewportFraction: 0.92,
  );
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 14),
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.offers.length,
            onPageChanged: (int page) => setState(() => _page = page),
            itemBuilder: (BuildContext context, int index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _OfferCard(offer: widget.offers[index]),
            ),
          ),
        ),
        if (widget.offers.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int index = 0; index < widget.offers.length; index++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: index == _page ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: index == _page
                        ? AppColors.onPrimary
                        : AppColors.primaryDeep,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 6),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(20),
      ),
      // Let the pizza break out of the card for the requested half-overflow
      // treatment while keeping the card background rounded.
      clipBehavior: Clip.none,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -48,
            top: -24,
            bottom: -24,
            child: AppNetworkImage(
              source: offer.imageUrl,
              width: 232,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 154, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headline.copyWith(fontSize: 20),
                ),
                Text(
                  offer.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(AppIcons.arrowForward, size: 16),
                  label: Text(l10n.homeShopNow),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onPrimary,
                    foregroundColor: AppColors.onSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.onSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularSection extends StatelessWidget {
  const _PopularSection({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.homePopularNow,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(AppIcons.arrowForward, size: 18),
                label: Text(l10n.homeSeeAll),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onPrimary,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 190,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double cardWidth = ((constraints.maxWidth - 36) / 3.5)
                  .clamp(112.0, 158.0);
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                scrollDirection: Axis.horizontal,
                itemCount: products.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) => SizedBox(
                  width: cardWidth,
                  child: _ProductCard(product: products[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    return Material(
      color: AppColors.surfaceCream,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppNetworkImage(
                    source: product.imageUrl,
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.formatCurrency(
                    product.priceInPiasters / 100,
                    languageCode,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: Semantics(
                button: true,
                label: l10n.homeAddToCartLabel,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(AppIcons.add, size: 17),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.message, required this.retryLabel});

  final String message;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.cloudOff, size: 48),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton(
            label: retryLabel,
            onPressed: () => context.read<HomeCubit>().loadHome(
              Localizations.localeOf(context).languageCode,
            ),
          ),
        ],
      ),
    ),
  );
}

class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, _) => const SizedBox(
        width: 76,
        child: SkeletonBox(borderRadius: BorderRadius.all(Radius.circular(18))),
      ),
    ),
  );
}

class _OfferSkeleton extends StatelessWidget {
  const _OfferSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 14, 18, 12),
    child: SkeletonBox(
      height: 164,
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  );
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 190,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, _) => const SizedBox(
        width: 132,
        child: SkeletonBox(borderRadius: BorderRadius.all(Radius.circular(18))),
      ),
    ),
  );
}
