# Hetta — notes for Claude

Flutter food ordering and delivery app. Arabic first (RTL) with English.
Clean Architecture per feature, Cubit for state, get_it for DI and go_router
for navigation.

## UI work

For any screen, component or visual change, use the project skill
`.claude/skills/mobile-app-ui-design/`. Follow its design process, then
implement with `references/flutter-hetta.md` (the project's tokens, shared
widgets, RTL and l10n rules, the four states and motion).

## Conventions

- Import `package:material_ui/material_ui.dart`, not `flutter/material.dart`.
- Colors come from `AppColors`, text styles from `AppTextStyles`, icons from
  `AppIcons`.
- Strings go in `lib/core/l10n/app_ar.arb` (the template) and `app_en.arb`.
- Run `flutter analyze` and `flutter test` before calling work done.
