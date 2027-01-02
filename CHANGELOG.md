# Changelog

All notable changes to **PipSlate** are documented here.

## v1.0.0 — 2027-01-02

Initial public GitHub release of **PipSlate**, an offline-first Flutter trading journal, risk-management, and performance analytics app for **Forex, CFD, and Crypto** traders.

### APK Downloads
| File | Best For |
| :--- | :--- |
| `PipSlate-v1.0.0-arm64-v8a.apk` | Modern 64-bit Android phones *(recommended, smallest size)* |
| `PipSlate-v1.0.0-armeabi-v7a.apk` | Older 32-bit Android phones |
| `PipSlate-v1.0.0-universal.apk` | Works on all Android devices (if unsure which ABI you need) |
| `SHA256SUMS.txt` | Verify APK integrity with `sha256sum -c SHA256SUMS.txt` |

> **Security & Signing:** Signed with the permanent PipSlate release keystore (future updates install directly over `v1.0.0` without uninstalling).

---

### Full Feature List

#### Trade Logging & Management
- **Quick Trade Entry (`Log Trade`)** for **Forex, CFD, and Crypto** with symbol shortcuts, Buy/Long & Sell/Short, Open & Closed statuses, Units/Lots support, and a built-in price keypad.
- **Multi-leg Executions & Partial Exits** with weighted average entry/exit pricing and realized vs open quantity tracking.
- **Charges & Net P&L** tracking (`Brokerage`, `STT`, `GST`, `Other Charges`, `Slippage`).
- **Stop Loss & Take Profit** tracking with visual range bar and realized R-multiple calculation.
- **Chart Screenshots & Notes**: attach multiple screenshots (pinch-zoom viewer), rationale, notes, color-coded **Tags**, and linked **Playbooks**.
- **Search, Filters & Bulk Actions**: filter by date range, market, direction, outcome, status, setup, tags, and account; swipe-to-delete with Undo; bulk account move.

#### Analytics & Performance Insights
- **Interactive Charts** (`fl_chart`): equity curve, peak-to-trough drawdown chart, and R-multiple distribution.
- **Core KPIs**: Net P&L, Gross P&L, Charges, Win Rate, Profit Factor, Expectancy, Avg Win/Loss, and Largest Win/Loss.
- **Performance Breakdowns** by weekday, hour, setup, symbol, holding time, market, and direction.

#### Calendar & Reviews
- **Color-coded P&L Calendar** with monthly summaries and daily trade counts.
- **Daily & Weekly Reviews** with structured prompts, market conditions, mood tracking, and checklists.

#### Psychology & Playbooks
- **Discipline Score** trend tracked alongside Net P&L.
- **Cost of Mistakes** analytics (`FOMO`, `Revenge`, `Overtrading`, etc.).
- **Pre-trade & Post-trade Moods** plus customizable pre-trade checklists.
- **Playbooks** with entry/exit rules, ideal market conditions, example charts, and linked-trade stats.

#### Accounts & Risk Tools
- **Multi-Account Support** with deposit/withdrawal logs and live equity calculation.
- **Daily Risk Limits** (max daily loss `%` or fixed amount, max trades/day, and Loss Lockout guardrails).
- **Position Size Calculator** synced to active account balance & risk `%`, showing Units/Lots and `1R / 2R / 3R` targets.

#### Import, Export, Backup & Sync
- **CSV / XLSX Import** with column mapping, broker templates, and FIFO trade pairing.
- **Excel (`.xlsx`) & PDF Reports** export.
- **Full Local ZIP / JSON Backup & Safe Restore/Merge** including screenshots and schema version validation.
- **Optional Cloud Sync** via Supabase Auth, Postgres & Storage ([setup guide](docs/SUPABASE_SETUP.md)).
- **Optional Read-only Broker API** support for Binance Spot (HMAC read-only key stored in encrypted Keystore).

#### Onboarding & Design
- **Redesigned Conversational Setup Wizard** (Welcome + 4 quick steps: Identity, Risk Limits, Brokers & Setups, Ready summary with live accent preview).
- **Dark, AMOLED Black & Light Themes** with 5 accent presets (`PipSlate Lime`, `Emerald Green`, `Electric Blue`, `Royal Violet`, `Amber Gold`) and `tabular-nums` alignment.

---

### Changes & Fixes Included in v1.0.0

#### Onboarding & UI
- **Conversational Setup Wizard redesign** (`adb2475`): 5-screen flow matching the PipSlate design system, live risk/capital sheet, Loss Lockout toggle, custom setup tags, and accent swatch selector.
- **Smooth `CapsuleTabBar` swipe sync** (`c35fb6f`): fixed lagging tab pill indicator across `Cloud Sync & Broker APIs`, `Playbooks`, and `Data & Backup` by driving the pill directly from `TabController.animation`.
- **Trading Style chip fix** (`c35fb6f`): eliminated neon-green flash, double-selected overlap, horizontal layout jump, and added full accessibility semantics & `reduceMotion` support.
- **Profile avatar fix** (`38ffc67`): removed square `cacheHeight` constraint to prevent image stretching.
- **Account card cleanup** (`c35fb6f`): removed duplicate email text in the `Connected` / `Signed in` subtitle.

#### Stability, Security & Backup
- **Fixed ZIP backup/restore isolate crash** (`0e2a223`): moved all `Isolate.run` calls in `DataIoService` and `DataIoScreen` into `static`/top-level helpers to stop unsendable `DatabaseConnection`/`State` closure capture.
- **Hardened ZIP handling** (`0e2a223`): moved archive size validation and extraction inside the background isolate (zip-bomb protection) and added partial temp file cleanup on write errors.
- **Persistent Cloud Sync Activity & Error Log** (`c35fb6f`): saved sync logs to `SharedPreferences` (max 25 entries) with serialized write queue, startup load merge, and wipe-on-delete protection.
- **Android backup security** (`3aa9e41`): disabled OS `android:allowBackup="false"` and encrypted credentials via `flutter_secure_storage`.

#### Performance & CI
- **Isolated capsule tab animation** (`1549bd3`): moved `AnimatedBuilder` inside `CompactCapsuleSwitcher` to rebuild only the sliding pill per frame.
- **Narrowed Riverpod watches** (`1549bd3`): used `.select(...)` on `TradesScreen` and `_EditTradeLoader` (preserving `skipLoadingOnRefresh` semantics).
- **Memoized playbook stats** (`1549bd3`): extracted `_playbookLinkedStatsProvider` (`Provider.autoDispose.family`) with single-pass aggregation.
- **Hoisted hot-path RegExps** (`1549bd3`): moved 10 repeated `RegExp` patterns in `ImportEngine` and `AppFormatters` to `static final`.
- **Automated GitHub Release workflow** (`bbc5fbf`): runs `flutter analyze`, `flutter test`, builds signed APKs, generates `SHA256SUMS.txt`, and publishes releases automatically on `v*` tags.
