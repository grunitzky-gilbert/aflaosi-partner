<div align="center">

# Aflaosi Partners

**Field Agent, Merchant Onboarding & Commission Operations Hub**

[![Partner Portal](https://img.shields.io/badge/Portal-partner.aflaosi.com-0A66C2?style=flat-square)](https://partner.aflaosi.com)
[![Marketplace](https://img.shields.io/badge/Marketplace-aflaosi.com-1E293B?style=flat-square)](https://aflaosi.com)
[![Business Hub](https://img.shields.io/badge/Business-business.aflaosi.com-0F766E?style=flat-square)](https://business.aflaosi.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-Proprietary-lightgrey?style=flat-square)]()

*Developed and maintained by **GILBERT GRUNITZKY***

</div>

---

## Overview

**Aflaosi Partners** (`partner.aflaosi.com`) is the partner and field-agent platform for the Aflaosi marketplace ecosystem. It supports agents, field marketers, and network builders in onboarding merchants via referral links or codes, conducting physical inspections for high-value listings (such as rooms, vehicles, and land), tracking referral and inspection commissions, and managing payout records.

---

## Table of Contents

- [Core Workflows](#core-workflows)
- [Payout & Commission Structure](#payout--commission-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Quality Assurance & Testing](#quality-assurance--testing)
- [Build & Deployment](#build--deployment)
- [Support & Contact](#support--contact)

---

## Core Workflows

- **Merchant Onboarding & Referral Tracking:** Register shops, vendors, and high-value asset sellers under a partner referral link or code to build an assigned business portfolio.
- **Field Inspections & Verification:** Coordinate physical viewings and product/asset verification to support buyer trust across online and high-value listings.
- **Offline Closing Protocol Support:** Guide buyers and sellers through offline deal completion steps when inspected high-value listings close outside direct online checkout.
- **Earnings & Payout Wallet Visibility:** Monitor wallet balances, commission statuses, and payout history in a centralized partner dashboard.

---

## Payout & Commission Structure

- **Upfront Inspection Cut:** `45%` share of physical inspection booking fees for eligible high-value categories (such as rooms, vehicles, and land).
- **Direct Online Sales Commission:** `20%` share of Aflaosi's `6%` platform service fee on qualifying online marketplace orders.
- **Offline High-Value Closing Bonus:** Additional `30%` bonus of the `6%` platform service fee when an inspected high-value deal closes offline and follows the buyer/seller closing protocol.
- **Payout Account Rule:** Configured Mobile Money (MoMo) or bank payout details are locked once set—verify account numbers and names carefully before confirming.

---

## Prerequisites

Ensure your development environment has the required tooling and project credentials:

- **Flutter & Dart SDK** matching the version constraints in `pubspec.yaml`
- **Firebase CLI & FlutterFire CLI** configured for the target Aflaosi environment
- **Platform SDKs:** Xcode (for iOS) and Android Studio / Android SDK (for Android), plus web hosting setup for `partner.aflaosi.com`

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/grunitzky-gilbert/aflaosi-partner.git
   cd aflaosi-partner
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase & environment credentials**
   - Add `google-services.json` under `android/app/` and `GoogleService-Info.plist` under `ios/Runner/`.
   - Verify `lib/firebase_options.dart` and any required environment variables or API keys before running.

4. **Run the application**
   ```bash
   # Web development
   flutter run -d chrome

   # Connected mobile device or emulator
   flutter run
   ```

---

## Quality Assurance & Testing

Run static analysis and automated tests before opening a pull request or deploying:

```bash
flutter analyze
flutter test
```

---

## Build & Deployment

Generate production builds for your target distribution channels:

```bash
# Web (Production deployment for [https://partner.aflaosi.com](https://partner.aflaosi.com))
flutter build web --release

# Android (Google Play App Bundle & APK)
flutter build appbundle --release
flutter build apk --release

# iOS (App Store Archive)
flutter build ios --release
```

---

## Support & Contact

- **Partner Portal:** [https://partner.aflaosi.com](https://partner.aflaosi.com)
- **Merchant Portal:** [https://business.aflaosi.com](https://business.aflaosi.com)
- **Consumer Marketplace:** [https://aflaosi.com](https://aflaosi.com)
- **Support Email:** [support@aflaosi.com](mailto:support@aflaosi.com)
- **Organization:** GILBERT GRUNITZKY — *All rights reserved.*
