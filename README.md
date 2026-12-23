# European Pay — Loyalty Wallet Redesign

Implemented the **Loyalty Wallet** screen of the European Pay customer app using **Flutter**, **Dart**, **GetX (MVC)**, and **Figma**.

## Figma Design & Prototype

- **Figma File (View Access):** https://www.figma.com/design/tH0lwB7tEZzcGBplObBfuK
- **Pages included:**
  - `Screens & Prototype`: 12 mobile screens (390×844) matching the trimmed Flutter app 1-to-1 with real logo and white status/header bars — redesigned Loyalty Wallet, Locked & Unlocked Withdraw flows, 6-digit empty-box PIN sheet, full-width Processing sheet, borderless Error/Success results, Invite Friends with Referral Tracker, Membership, Points History, Rules & Terms sheet, and Loading / Empty states — with clickable prototype links starting at `01 Loyalty Wallet`.


## Product Improvements Document

- Markdown version: `docs/product_improvements.md`


## Architecture (Lean MVC + GetX)

```text
assets/
└── logo.png                      # Official European Pay brand logo

lib/
├── main.dart                     # App entrypoint, white status bar & GetMaterialApp
└── app/
    ├── bindings/
    │   └── loyalty_binding.dart  # Registers controllers via GetX Bindings
    ├── data/                     # Model layer
    │   ├── mock_loyalty_data.dart
    │   └── models/
    │       └── loyalty_models.dart
    ├── controllers/              # Controller layer (business logic & Rx state)
    │   ├── loyalty_controller.dart
    │   └── withdraw_controller.dart
    ├── theme/
    │   └── app_theme.dart        # Colors, text styles, Material 3 theme & overlay style
    ├── views/                    # View layer (screens & modal sheets)
    │   ├── loyalty_wallet_view.dart
    │   ├── membership_view.dart
    │   ├── points_history_view.dart
    │   └── sheets/
    │       ├── invite_friends_sheet.dart
    │       └── withdraw_sheet.dart
    └── widgets/                  # Reusable UI components
        ├── common_widgets.dart
        └── loyalty_sections.dart
```

| Layer | Folder / Files | Responsibility |
| --- | --- | --- |
| **Model** | `app/data/` | Immutable data models (`LoyaltyWallet`, `LoyaltyTransaction`, `ReferralRecord`, `BankAccount`), currency formatting (`MoneyFormat`), and static mock data (`MockLoyaltyData`) |
| **Controller** | `app/controllers/` | Reactive GetX state (`Rx`), balance/referral/tier updates, search & filter state, withdrawal form validation, and PIN verification |
| **View** | `app/views/`, `app/widgets/` | Stateless/reactive UI built with fine-grained `Obx` widgets, reusable cards/badges/buttons, and modal sheets with zero business logic |
| **Wiring & Theme** | `app/bindings/`, `app/theme/` | Dependency injection (`LoyaltyBinding`), European Pay palette, typography, and white status-bar `SystemUiOverlayStyle` |

**Flow:** `View (user tap)` → `Controller (logic & validation)` → `Model / Rx state update` → `Obx (targeted UI rebuild)`

## Dependencies & Requirements

- **Flutter / Dart SDK:** Dart `^3.9.2` (Flutter 3.35+ recommended)
- **Android compatibility:** `minSdk = 26` (Android 8.0 Oreo or newer), configured in `android/app/build.gradle.kts`
- **Packages:**
  - `get: ^4.7.3` — reactive state management (`Rx`, `Obx`), dependency injection (`Bindings`), and navigation (`GetMaterialApp`, `Get.to`, `Get.snackbar`)

No third-party font download, backend SDK, or network image dependency is required, ensuring reliable offline rendering and a lightweight APK.



## Setup & Run Instructions

```bash
flutter pub get
flutter run
```

## Build & Install the Android APK

```bash
flutter build apk --release
```

Output file:

```text
build/app/outputs/flutter-apk/app-release.apk
```


## Demo Credentials & Interactive Testing

- **6-digit Payout PIN (demo):** `123456`
- **Minimum Withdrawal:** `100 EUP` (`€1.00`)
- **Simulate Unlock:** Tap the top-right **Demo Controls (`tune`)** icon → *Simulate €50 Merchant Spend*, or tap *Simulate €50 Spend (Demo)* inside the Withdrawal Locked sheet.
- **Simulate Payout Failure:** Inside the unlocked Withdraw form, toggle *Simulate payout error (demo test)* on, continue, and enter PIN `123456`.
- **Simulate Referral Credit:** Open *Invite Friends* → *Simulate Friend Signup (+500 EUP)*.


## Assumptions & Limitations

- All balances, merchant transactions, bank accounts, referrals, and payout transfers use **local in-memory mock data** (no backend, live API, real SEPA rails, or authentication).
- The live European Pay Membership screen does not currently display plan pricing or exact cashback percentages; `Standard: Free (1%)` and `Premium: €4.99/mo or €49.90/yr (3%, waived €50 spend)` are **illustrative mock values** aligned with publicly described European Pay tiers.
- All user identity data in the demo (`Claire Moreau`, `claire.moreau@eupay`, masked IBANs) is generic mock data.