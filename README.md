<div align="center">

<img src="./assets/images/pipslate_logo.png" alt="PipSlate Logo" width="112" height="112" style="border-radius: 24px;" />

# PipSlate

**Trading Journal, Risk Management & Performance Analytics App**

[![Flutter](https://img.shields.io/badge/Flutter-Dart%203.12+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![State](https://img.shields.io/badge/State-Riverpod%203-00A8E8)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Database-Drift%20(SQLite)-2563EB)](https://drift.simonbinder.eu)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](https://www.android.com)
[![Release](https://img.shields.io/github/v/release/Invictus-D/PipSlate?color=C4FA04&label=Download%20APK)](https://github.com/Invictus-D/PipSlate/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

</div>

---

## Download (Android)

Download the latest APK directly from **[GitHub Releases](https://github.com/Invictus-D/PipSlate/releases/latest)**:

1. Download `PipSlate-vX.Y.Z-arm64-v8a.apk`.
2. *(Optional)* Verify the file checksum against `SHA256SUMS.txt`.
3. Open the APK on your Android phone and allow installing from your browser/file manager.

---

## About

**PipSlate** is a fast, clean **Flutter** trading journal app for **Forex, CFD, and Crypto** traders.

Log your trades in seconds, track live account equity & daily risk limits, spot mistakes with psychology & discipline tracking, and review your performance through equity curves, drawdown charts, and an interactive P&L calendar — with CSV/XLSX/ZIP export and optional cloud sync.

---

## Features

### Trade Logging
- **Quick Trade Entry (`Log Trade`)**: Supports **Forex, CFD, and Crypto** with symbol shortcuts, **Buy/Long vs Sell/Short**, **Open vs Closed**, **Units vs Lots**, and a built-in **Price Keypad**.
- **Partial Exits & Charges**: Track multi-leg entries/exits with fee tracking (`Brokerage`, `STT`, `GST`, `Other Charges`, `Slippage`).
- **Trade Notes & Media**: Attach chart screenshots, color-coded **Tags**, **Linked Playbooks**, **Setup Rationale**, and **Notes**.

### Analytics & Insights
- **Equity Curve & Drawdown**: Interactive `fl_chart` equity curve, peak-to-trough drawdown chart, and R-Multiple distribution.
- **Core Stats**: Net P&L, Gross P&L, Charges, Win Rate, Profit Factor, Expectancy, Avg Win/Loss, and Largest Win/Loss.
- **Breakdowns**: Filter and view performance by **Weekday, Hour, Setup, Symbol, Holding Time, Market, and Direction**.

### Calendar & Reviews
- **P&L Calendar**: Color-coded daily P&L calendar with monthly summaries and trade counts.
- **Daily & Weekly Reviews**: Structured review prompts, market condition tags, mood tracking, and action checklists.

### Psychology & Playbooks
- **Discipline Score**: Track your discipline trend alongside Net P&L.
- **Cost of Mistakes**: See how much emotional mistakes (`FOMO`, `Revenge`, `Overtrading`, etc.) impact your P&L.
- **Moods & Checklists**: Pre-trade and post-trade mood tracking with customizable pre-trade checklists.
- **Playbooks**: Save entry/exit rules, ideal market conditions, example charts, and compare strategies side-by-side.

### Accounts & Risk Tools
- **Multi-Account Support**: Manage multiple Forex, CFD, and Crypto accounts with deposit/withdrawal logs and live equity.
- **Daily Risk Limits**: Set max daily loss (`%` or fixed) and max trades per day.
- **Position Size Calculator**: Auto-fills balance & risk `%` from your active account to calculate Units/Lots and `1R / 2R / 3R` targets.

### Backup, Sync & Themes
- **Import / Export**: CSV/XLSX import with column mapping, Excel (`.xlsx`) & PDF reports, and full `.zip` backups.
- **Cloud Sync**: Optional Supabase sign-in and sync. [Step-by-step Supabase setup](docs/SUPABASE_SETUP.md).
- **Themes**: Dark, AMOLED Black, and Light modes with custom accent colors.

---

## Tech Stack

- **Framework:** Flutter (Dart `>=3.12.0`), Material 3
- **State & Routing:** `flutter_riverpod` 3, `go_router`
- **Database:** `drift` (SQLite) + `shared_preferences`
- **Charts:** `fl_chart`
- **Export & Media:** `excel_plus`, `pdf`, `printing`, `archive`, `image_picker`, `file_picker`, `share_plus`

---

## Getting Started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

---

## Supabase Cloud Backup (Optional)

Set up your own cloud backend without a computer:

- [Mobile-friendly setup tutorial](docs/SUPABASE_SETUP.md) — project, authentication, sync, screenshots and restore.
- [Complete SQL setup](docs/SUPABASE_SETUP.sql) — copy into Supabase SQL Editor once on a new project.

---

## License

This project is licensed under the **[MIT License](LICENSE)** — Copyright (c) 2027 Invictus-D.

---

## Tags & Hashtags

`#PipSlate` `#TradingJournal` `#Flutter` `#Dart` `#ForexTrading` `#CryptoTrading` `#CFDTrading` `#RiskManagement` `#TradingPsychology` `#PriceAction` `#Playbooks` `#AndroidApp`
