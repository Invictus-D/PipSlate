<div align="center">

<img src="./assets/images/pipslate_logo.png" alt="PipSlate Logo" width="112" height="112" style="border-radius: 24px;" />

# PipSlate

**Offline-First Trading Journal, Risk Engine & Performance Analytics App**

[![Flutter](https://img.shields.io/badge/Flutter-Dart%203.12+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![State](https://img.shields.io/badge/State-Riverpod%203-00A8E8)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Database-Drift%20(SQLite)-2563EB)](https://drift.simonbinder.eu)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](https://www.android.com)
[![License](https://img.shields.io/badge/Architecture-Offline--First-10B981)](#about)

</div>

---

## About

**PipSlate** is a fast, offline-first **Flutter** trading journal built for **Forex, CFD, and Crypto** traders who want institutional-grade trade tracking without cloud lock-in or bloated spreadsheets.

Log executions in seconds, track real-time account equity & daily risk limits, uncover behavioral leaks through psychology & discipline scoring, and review your edge with interactive equity curves, drawdown analytics, and P&L calendars — all stored locally on your device with optional CSV/XLSX/ZIP backup and Supabase cloud sync.

---

## Features

### Trade Logging & Execution
- **Fast Trade Entry (`Log Trade`)**: Support for **Forex, CFD, and Crypto** with quick symbol chips, **Buy/Long vs Sell/Short**, **Open vs Closed**, **Units vs Lots**, and a built-in **Price Keypad**.
- **Partial Exits & Scaling Legs**: Track multi-leg entries/exits with accurate FIFO fee allocation (`Brokerage`, `STT`, `GST`, `Other Charges`, `Slippage`).
- **Rich Trade Context**: Attach chart screenshots, custom color-coded **Tags**, **Linked Playbooks**, **Setup Rationale**, and **Notes**.

### Analytics & Insights
- **Equity Curve & Drawdown**: Interactive `fl_chart` equity curve, peak-to-trough drawdown chart, and R-Multiple distribution.
- **Core Performance KPIs**: Net P&L, Gross P&L, Charges, Win Rate, Profit Factor, Expectancy, Avg Win/Loss, and Largest Win/Loss.
- **Multi-Dimension Breakdowns**: Performance grouped by **Weekday, Hour, Setup, Symbol, Holding Time, Market, and Direction**.
- **Background Isolate Engine**: Offloads heavy calculations (`250+` trades) to a background Dart isolate for smooth 60/120fps scrolling.

### Calendar & Reviews
- **Interactive P&L Calendar**: Color-coded daily P&L heatmap with monthly summaries and trade counts.
- **Daily & Weekly Reviews**: Structured reflection prompts, market condition tracking, mood logging, and carry-forward action checklists.

### Psychology & Playbooks
- **Discipline Score & Trend**: Automatic discipline scoring correlated against Net P&L (`fl_chart` trend).
- **Cost of Mistakes**: Quantify how much emotional mistakes (`FOMO`, `Revenge`, `Overtrading`, etc.) cost your account.
- **Pre-Trade & Post-Trade Moods + Checklists**: Customizable pre-trade rule checklists and mood analytics.
- **Strategy Playbooks**: Document entry/exit rules, ideal market conditions, example charts, and compare strategies side-by-side.

### Multi-Account & Risk Management
- **Multi-Account Portfolios**: Manage multiple Forex, CFD, and Crypto accounts with deposits/withdrawals ledger and live equity tracking.
- **Daily Risk Guardrails**: Configurable max daily loss (`%` or fixed) and max trades/day with friction alerts.
- **Position Size Calculator**: Auto-fills balance & risk `%` from the active account to compute exact Units/Lots and `1R / 2R / 3R` targets.

### Data Portability, Cloud & Customization
- **Import / Export / Backups**: Smart CSV/XLSX import wizard with column mapping, Excel (`.xlsx`) & PDF performance reports, and full `.zip` backups.
- **Optional Cloud Sync**: Supabase auth & sync support when you want cross-device backup.
- **Liquid-Glass UI & Themes**: Dark, AMOLED Black, and Light themes with customizable accent colors, `650ms` clean splash, and zero-`BackdropFilter` performance.

---

## Tech Stack

- **Framework:** Flutter (Dart `>=3.12.0`), Material 3
- **State & Routing:** `flutter_riverpod` 3, `go_router`
- **Local Storage:** `drift` (SQLite) + `shared_preferences`
- **Charts:** `fl_chart`
- **Exports & Media:** `excel_plus`, `pdf`, `printing`, `archive`, `image_picker`, `file_picker`, `share_plus`

---

## Getting Started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```

See [ROADMAP.md](./ROADMAP.md) and [docs/SCHEMA.md](./docs/SCHEMA.md) for architecture and database schema details.

---

## Tags & Hashtags

`#PipSlate` `#TradingJournal` `#Flutter` `#Dart` `#OfflineFirst` `#ForexTrading` `#CryptoTrading` `#CFDTrading` `#RiskManagement` `#TradingPsychology` `#PriceAction` `#Playbooks` `#Riverpod` `#DriftSQLite` `#AndroidApp` `#FinTech`
