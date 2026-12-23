# DEADclock Architecture

## Overview

DEADclock uses a feature-first, modular Flutter architecture that separates application configuration, shared utilities, and UI/feature modules.

## Directory Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── app_colors.dart
│       └── app_typography.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   └── utils/
│       └── date_calculator.dart
├── features/
│   ├── clock/
│   │   ├── screens/
│   │   │   └── clock_screen.dart
│   │   ├── widgets/
│   │   │   └── countdown_display.dart
│   │   └── logic/
│   │       └── countdown_controller.dart
│   └── settings/
│       ├── screens/
│       │   └── settings_screen.dart
│       └── widgets/
│           ├── appearance_settings.dart
│           └── lifespan_settings.dart
└── shared/
    └── widgets/
        └── app_navigation.dart
```

## Layer Responsibilities

- `lib/main.dart`: Minimal entry point that boots `DeadClockApp`.
- `lib/app/`: Application-level configuration (`DeadClockApp`, top-level navigation shell) and centralized Material 3 theming (`AppTheme`, `AppColors`, `AppTypography`).
- `lib/core/`: Framework-agnostic constants (`AppConstants`) and pure calculation utilities (`DateCalculator`) kept separate from UI widgets.
- `lib/features/clock/`: Countdown feature module containing its state controller (`CountdownController`), screen (`ClockScreen`), and display widget (`CountdownDisplay`).
- `lib/features/settings/`: Settings feature module containing `SettingsScreen` and modular preference sections (`LifespanSettings`, `AppearanceSettings`).
- `lib/shared/`: Reusable UI components shared across features (`AppNavigation`).
- `assets/`: Static assets organized into `icons/` and `fonts/`.
- `test/`: Unit and widget tests (`date_calculator_test.dart`, `widget_test.dart`).
