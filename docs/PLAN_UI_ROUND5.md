# Round 5: from a playful look to a professional delivery app

Goal: Hetta should look and feel like Talabat and Mersool, then beat them on
motion and finish. The goal is calm, confident and fast, with no cartoon feel.

## Why it feels childish today

- Saturated yellow (`#FFC107`) is used everywhere: backgrounds, cards and
  splash. It should be about 10% of the screen, not 60%.
- Decorative motion with no purpose: water bubbles, aurora, floating items,
  glossy badges.
- Big rounded cartoon illustrations and pizza cut-outs inside the cards.
- Too many font sizes and weights (w900 titles), with heavy shadows.
- No single motion language: every screen animates its own way.

## Phase 1: design system (the base for everything else)

| Token | Today | New |
|---|---|---|
| Brand color | yellow on every background | keep the yellow, used only for CTAs, the active tab and badges. Base is white or `#F7F7F8`, text `#16181D` |
| Grays | none | scale of 6 neutrals (50 to 900) for text, lines and surfaces |
| Semantic colors | red and green only | success, warning, error and info, each with a soft (8%) background |
| Font | Poppins + Cairo | one Arabic-first family (IBM Plex Sans Arabic or Tajawal) with tabular numbers for prices |
| Sizes | many | 4 sizes (12 / 14 / 17 / 22) + 1 display size (28), 2 weights (500 / 700) |
| Radius | mixed | 8 (chips), 12 (cards), 20 (sheets), full (pills) |
| Shadow | heavy | one soft tinted elevation, plus 1px hairline borders |
| Spacing | mixed | 4/8 grid: 4, 8, 12, 16, 24, 32 |

Output: `AppColors`, `AppTextStyles`, `AppRadii`, `AppShadows` and
`AppMotion`, plus a page to preview them in debug.

## Phase 2: icon and splash

- **App icon:** one clean mark (the H from the logo) on a single color.
  Adaptive icon (foreground and background), a monochrome version for Android
  13 themed icons, and every iOS size. No small text in the icon.
- **Native splash:** dark or white background with the mark only (no yellow
  flash), and Android 12 set up correctly.
- **Animated splash (Flutter):** the mark draws its stroke (about 600 ms),
  scales slightly with a soft glow, the name appears letter by letter, then
  a shared-element hand-off to the home header (the logo flies to its place).
  The total stays under 1.4 s and is never repeated on later opens. Data
  loads in parallel, so the splash never waits.

## Phase 3: loading that feels fast

- **Skeleton per layout:** each screen gets a skeleton that matches its
  final shape exactly (home, store, product, orders, tracking, chat,
  rider, admin). A single shimmer sweeps in the reading direction (right to
  left in Arabic), and cards fade from the skeleton to the real content.
- **Images:** low-quality blur placeholder, then a 200 ms fade-in.
- **Pull to refresh:** a custom indicator with the brand mark.
- **Optimistic actions:** add to cart, favorites and sending a chat message
  happen on screen at once and roll back on error.
- **Button states:** loading inside the button itself (width stays
  constant), and success becomes a checkmark.

## Phase 4: one motion language

- Durations: 150 ms (small), 250 ms (standard), 400 ms (large); one
  "emphasized" curve.
- Page transitions: shared axis (horizontal), fade-through between the
  bottom tabs, and container transform from a card to its details.
- Hero: product image from the card to the product page, store logo to the
  store page.
- Micro-interactions: animated number change in the cart badge and prices,
  the + button that turns into a stepper, a heart that pops, and haptic
  feedback on the important actions.
- Lottie only at the emotional peaks: order placed, rider on the way,
  delivered, empty states. One consistent line style.
- Respect "reduce motion" in the phone's settings.
- Remove the bubbles, aurora and floating ornaments from the customer side.

## Phase 5: the screens, by priority

1. **Home:** compact header (address and search), auto-playing offers
   carousel with a page indicator, category icons in a grid (not big
   cards), horizontal rows of stores (logo, rating, time, delivery fee),
   and a sticky search on scroll.
2. **Store / menu:** cover image that collapses into the app bar, sticky
   category tabs that follow the scroll, and clean product rows (text
   leading, image trailing) like the big apps.
3. **Product:** large image in a bottom sheet, options as clear groups, and
   a fixed "Add · price" button.
4. **Cart and checkout:** one clear summary, address and payment as tappable
   rows, a promo code row, and "Place order" in the thumb zone.
5. **Order tracking (the main difference):** a full-screen map with the
   rider marker moving smoothly along the route, a collapsible sheet with
   the step timeline, the rider's photo and rating, call and chat buttons,
   and a live ETA.
6. **Orders, profile, notifications, chat:** grouped settings lists, status
   chips, and modern chat bubbles with read state.
7. **Rider and admin:** keep the separate role looks (dark for the rider,
   navy for admin) but apply the same tokens, skeletons and motion.

## What sets us apart from Talabat and Mersool

- Live tracking with a smooth moving marker and the steps inside the same
  screen.
- Price-change and payment cards inside the chat (already built), with the
  new design.
- A splash that hands off into the home screen instead of a static image.
- Arabic-first in every detail: RTL shimmer direction, Arabic numerals
  optional, and tabular prices.

## Quality and acceptance

- Golden tests for the main screens in light mode, in Arabic and English,
  at 360 and 430 widths.
- The screen-size test (no overflow) stays green.
- 60 fps on a mid-range Android phone: no animation does layout work on
  every frame, and images are cached at their display size.
- Text contrast meets AA; touch targets are at least 48 px.
- `flutter analyze` and `flutter test` are clean at the end of every phase.

## Order of work and estimate

| Phase | Content | Size |
|---|---|---|
| 1 | Design system | medium |
| 2 | Icon and splash | small |
| 3 | Skeletons and loading | medium |
| 4 | Motion | medium |
| 5 | Screens (home, store, product, cart, tracking, then the rest) | large |
| 6 | Golden tests, performance pass and release build | small |

Each phase ends with a release APK built with
`--dart-define-from-file=env.json`.
