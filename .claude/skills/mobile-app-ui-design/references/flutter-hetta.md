# Flutter Implementation Guide — Hetta

This file translates the design rules in `SKILL.md` into Flutter code for the
**hetta** project. When designing or building any screen in this repo, apply
the design process from `SKILL.md`, then implement it with the rules below.
Ignore the React / Tailwind / Lucide / Recharts notes in `SKILL.md`; they do
not apply here.

Hetta is a food ordering and delivery app, so the "E-commerce / Food" section
of `industry-conventions.md` is the main industry reference. That means
appetizing imagery, a quick path to checkout, and trust signals such as
ratings and delivery estimates.

---

## 1. Project ground rules

- **Import `package:material_ui/material_ui.dart`**, never
  `package:flutter/material.dart`. This matches every existing file.
- **Arabic first, RTL.** Arabic is the template and fallback locale.
  - Use `EdgeInsetsDirectional`, `AlignmentDirectional`,
    `BorderRadiusDirectional` and `start` / `end` instead of `left` / `right`.
  - Use icons that mirror correctly in RTL, such as `arrow_forward_rounded`,
    and check how arrows look in Arabic.
  - Test every screen in both `ar` and `en`.
- **No hard-coded strings.** Add every label to `lib/core/l10n/app_ar.arb`
  (the template) and `app_en.arb`, then read it with
  `AppLocalizations.of(context)`.
- **Clean Architecture per feature.** UI goes in
  `lib/features/<feature>/presentation/` (`screens/`, `widgets/`, `cubit/`).
  Shared widgets go in `lib/core/widgets/`.
- **State comes from Cubits.** Every screen that loads data must render all
  four states: loading, error, empty and success (see section 8).

## 2. Color — 60/30/10 with the brand palette

All colors live in `lib/core/theme/app_colors.dart`. Never write raw
`Color(0x...)` in a widget.

| Role in 60/30/10 | Token | Use |
|---|---|---|
| 60% neutral base | `AppColors.background`, `AppColors.surface` (white), `AppColors.surfaceCream` | Screen and card backgrounds |
| 30% complementary | `AppColors.secondary` / `AppColors.onSurface` (#111111) | Text, dark elements, the black pill button |
| 10% accent | `AppColors.primary` (#FFC107 brand yellow) | Key CTAs, active nav item, badges, highlights |
| Soft accent | `AppColors.primarySoft`, `AppColors.primaryDeep` | Skeletons, chips, pressed states |
| Meaningful only | `AppColors.error` | Errors and destructive actions only |

- **Text hierarchy by opacity.** Use `AppColors.onSurface` for headings, then
  `.withValues(alpha: 0.8)` for body and `.withValues(alpha: 0.6)` for
  secondary text. The project already uses `withValues`, so don't use the
  deprecated `withOpacity`.
- **Subtle accent surfaces.** Use `AppColors.primary.withValues(alpha: 0.05)`
  for secondary buttons and highlighted cards. The same value works as a 1px
  border.
- **Where yellow can fill the screen.** The onboarding and auth screens use the
  yellow gradient `AppGradients.primaryVertical` as a full background. That is
  a deliberate brand moment, so keep it there. On product screens (home, menu,
  cart, orders), go back to the 60/30/10 rule with white as the base and
  yellow as the accent.
- New colors go into `AppColors` first, never inline.

## 3. Typography

Use the styles in `lib/core/theme/app_text_styles.dart`. They are Poppins with
Cairo as the fallback for Arabic glyphs.

| Style | Size / weight | Use |
|---|---|---|
| `AppTextStyles.display` | 32 / w700 | Hero numbers and big headings (rare) |
| `AppTextStyles.headline` | 24 / w700 | Screen title |
| `AppTextStyles.title` | 18 / w600 | Section titles, card titles, buttons |
| `AppTextStyles.body` | 14 / w400 | Body text |
| `AppTextStyles.caption` | 12 / w400 | Meta information: time, distance, rating count |

- Use **at most 4 of these sizes on one screen**, with weights w400 and
  w600/w700 only.
- The styles carry no colors on purpose. Always add one with
  `.copyWith(color: ...)` from `AppColors`.
- **Prices and counters** need tabular figures so the digits don't jump:
  `style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])`.
  Show the **value** larger than its label. For example, the price is
  `title` and "EGP" or "Total" is `caption`.
- Wordmark and branding use `AppTextStyles.wordmark` and the `HettaLogo`
  widget only.

## 4. Spacing — 8-point grid

- Every padding, gap and margin must be one of
  **4, 8, 12, 16, 24, 32, 40, 48, 64**. Write gaps as
  `const SizedBox(height: 16)` and padding as `EdgeInsetsDirectional...`.
- Defaults that fit this project:
  - Horizontal screen padding: **24** (onboarding and auth) or **16**
    (dense product lists).
  - Card internal padding: **16** for compact cards and **24** for feature
    cards.
  - Related items: **8–12**. Next group: **2×** that, so **24–32**.
  - Between screen sections: **32** on mobile. The 80–96 values in `SKILL.md`
    are for larger or web layouts.
- Some existing values are off-grid, such as the input padding `15` and
  `20`. Don't spread off-grid values to new code.
- If spacing constants are needed, propose
  `lib/core/theme/app_spacing.dart` with
  `abstract final class AppSpacing { static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32; }`
  before using it widely.

## 5. Shape and shadows

- Corner radii: inputs **14** (existing theme), cards **16**, sheets and
  large cards **24**. Full-width CTAs use the pill shape `StadiumBorder()`.
- Shadows must be soft and tinted:
  ```dart
  BoxShadow(
    color: AppColors.shadow,          // 15% black, only on white surfaces
    blurRadius: 24,
    offset: const Offset(0, 8),
  )
  ```
  On yellow or cream backgrounds, tint the shadow instead with
  `AppColors.primaryDeep.withValues(alpha: 0.25)`. Never put a pure black or
  gray shadow on a colored background.
- Glassmorphism (`BackdropFilter` + `ImageFilter.blur`) is allowed only for
  overlays on photos, such as a price chip on a food image. Use it sparingly.

## 6. Reuse existing components before building new ones

| Need | Use |
|---|---|
| Primary CTA | `AppButton` (black pill, 56px tall, yellow spinner, optional trailing icon) |
| Text input | `AppTextField` (label, hint, prefix icon, validator, obscure) |
| Any image (network or asset) | `AppNetworkImage` (cached, with placeholder) |
| Loading placeholder | `SkeletonBox` (pulsing `primarySoft` block) |
| Bottom navigation | `AppBottomNavBar` through `MainShell` |
| Logo | `HettaLogo` |
| Icons | `AppIcons.*` (Material *rounded* set) |

- Before adding an icon to a screen, add it to `AppIcons` first. Keep the
  rounded family.
- A new component that more than one feature will use belongs in
  `lib/core/widgets/` with a `///` doc comment, like the existing ones.
- The project has no chart library. Ask before adding one, for example
  `fl_chart`.

## 7. Thumb zone and touch

- Put the primary action at the bottom inside `SafeArea`. Pin it with
  `Scaffold.bottomNavigationBar` or a bottom `Padding` + `AppButton`. Don't
  put it at the top of a long scroll.
- Every tap target must be at least **48×48** dp (Material's minimum, which
  is above the 44pt in `SKILL.md`). Use `IconButton` or
  `InkWell` + `ConstrainedBox(minWidth: 48, minHeight: 48)`.
- Give common choices as tappable chips (`ChoiceChip`, `FilterChip`) with an
  icon or emoji. Free text is only the "Other" fallback.

## 8. States — loading, empty, error, success

Every Cubit-driven screen renders all four. Use `BlocBuilder`, or `switch` on
a sealed state.

- **Loading:** `SkeletonBox` placeholders shaped like the real content. Don't
  use a lone spinner for content screens.
- **Empty:** an illustration or icon, one line saying why it's empty, and a
  CTA that tells the user what to do next. For example, an empty cart shows
  "Browse the menu". A blank screen is never acceptable.
- **Error:** `AppIcons.cloudOff`, a short message from l10n, and a retry
  button that calls the cubit again. Follow the existing
  `login_failure_message.dart` mapping pattern from failure to message.
- **Success / peak moments** are covered in section 9.

## 9. Motion and emotion (Peak-End)

The peak moments in Hetta are **adding to cart**, **placing an order** and
**order delivered**. The ending is the order summary or tracking screen.

- Use implicit animations first: `AnimatedContainer`, `AnimatedScale`,
  `AnimatedOpacity`, `AnimatedSwitcher`, `TweenAnimationBuilder`.
- Use `Hero` for the transition from a food image to its product detail.
- Add-to-cart feedback: a quick `AnimatedScale` bounce on the cart badge plus
  `HapticFeedback.lightImpact()`.
- Order placed: a celebratory success screen with a scale-in check, a short
  message, a delivery estimate and a "Track order" CTA. This is the ending
  users remember.
- Durations: 150–250 ms for micro-interactions and 300–400 ms for screen-level
  changes. Use `Curves.easeOutCubic` or `Curves.easeOutBack` for a small
  bounce.
- Respect reduced motion: skip non-essential animation when
  `MediaQuery.of(context).disableAnimations` is true.

## 10. Food-app patterns for Hetta

- **Home:** offers carousel, categories as color-coded cards (soft
  `surfaceCream` or `primarySoft` background with an isolated food image),
  then products. Expose content directly instead of hiding it behind extra
  taps.
- **Search:** never open blank. Show recent searches, popular dishes and
  categories.
- **Product card:** image, name (`title`), price (tabular `title`), rating and
  delivery time (`caption`), and a quick-add button inside the card.
- **Order tracking:** a confident status headline, a visual timeline (not a
  list of dates), the courier's name and photo, and call or chat actions.
- **Trust signals:** ratings, review counts and delivery estimates sit close
  to the CTA.

## 11. Checklist before calling a screen done

- [ ] Imports `material_ui`, colors from `AppColors`, text from `AppTextStyles`
- [ ] All strings in both ARB files; checked in Arabic (RTL) and English
- [ ] Spacing values on the 4/8 grid; directional insets
- [ ] At most 4 text sizes and 2 weights on the screen
- [ ] Primary CTA in the thumb zone; tap targets ≥ 48dp
- [ ] Loading (skeleton), empty (with CTA), error (with retry) and success states
- [ ] Peak moment has feedback (animation and/or haptic)
- [ ] Reused `core/widgets` where possible; new icons added to `AppIcons`
- [ ] `flutter analyze` is clean; a widget test exists for new screens (see
      `test/features/*` for the pattern)
