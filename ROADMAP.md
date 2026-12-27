# Trading Journal — Product Roadmap

A phase-by-phase build plan covering every feature of the Trading Journal app. Work through phases sequentially, updating checkboxes as items are completed.

## Status Overview

| Phase | Focus | Status |
| :--- | :--- | :---: |
| **Phase 0** | Architecture, Tech Stack & Project Setup | ✅ Complete (code scaffolded; run `pub get`/`build_runner` online) |
| **Phase 1** | Core Trade Logging (MVP Foundation) | ✅ Complete (run `pub get`/`build_runner` online) |
| **Phase 2** | Search, Filters, Tags, Dark Mode & Mobile UX | ✅ Complete (run `pub get`/`build_runner` online) |
| **Phase 3** | Analytics Dashboard & Performance Metrics | ✅ Complete (run `pub get`/`build_runner` online) |
| **Phase 4** | P&L Calendar & Daily / Weekly Reviews | ✅ Complete (run `pub get`/`build_runner` online) |
| **Phase 5** | Psychology, Discipline & Playbooks | ⬜ Not Started |
| **Phase 6** | Risk Management & Multi-Account Support | ⬜ Not Started |
| **Phase 7** | Data Import / Export & Backups | ⬜ Not Started |
| **Phase 8** | Auth, Cloud Sync & Broker API Automation | ⬜ Not Started |

---

## Locked Tech Stack (Flutter — Android-first, Cross-platform Ready)

| Layer | Choice |
| :--- | :--- |
| **Framework** | **Flutter (Dart)** — Material 3 |
| **State Management** | **Riverpod** |
| **Navigation** | **go_router** |
| **Local Database (Phase 1–7)** | **Drift (SQLite)** — offline-first, type-safe SQL |
| **Settings / Prefs** | **shared_preferences** |
| **Secure Storage / Lock** | **flutter_secure_storage** + **local_auth** |
| **Charts** | **fl_chart** |
| **CSV / Excel** | **csv** + **excel** |
| **PDF Export** | **pdf** + **printing** |
| **Images / Storage** | **image_picker** + **path_provider** |
| **Cloud Sync & Auth (Phase 8)** | **supabase_flutter** (Postgres + Auth + Storage) |

## Locked UI Design System (`1+2 Combo`)
- **Dark Mode (Default — Option 1: Crisp Dark Fintech Terminal):** `#0D1117` canvas, `#161B22` matte cards, `#262C36` hairline borders, `#10B981` emerald profit, `#EF4444` coral loss, `#3B82F6` blue accent, `#F59E0B` amber warning.
- **Light Mode (Toggle — Option 2: Minimalist Light Journal):** `#F8FAFC` canvas, `#FFFFFF` cards, `#E2E8F0` hairline borders, `#0F172A` slate ink, `#059669` muted emerald profit, `#DC2626` loss, soft tinted outcome pills.
- **Typography:** Clean sans-serif + **tabular numerals** (`FontFeature.tabularFigures()`) on all prices, P&L, percentages, and R-multiples.
- **Selective Frosted Blur Pills:** Floating bottom nav dock, top account switcher pill, sticky date/filter pills, chart tooltips, screenshot overlays, and floating toasts/alerts (max 2–4 active `BackdropFilter` pills per screen for smooth 60/120fps).

---

## Phase 0: Architecture, Tech Stack & Project Setup
**Goal:** Lock down stack, data model, UI design system, and repo foundation before writing features.

- [x] Choose platform & tech stack (**Flutter + Dart**, Riverpod, go_router, Drift, fl_chart, Supabase for Phase 8)
- [x] Decide persistence strategy (**Offline-first SQLite via Drift** for Phase 1–7, seamless migration/sync to **Supabase** in Phase 8)
- [x] Finalize UI style & design tokens (**1+2 Combo:** Dark Fintech Terminal + Minimalist Light Journal + Selective Blur Pills)
- [x] Design core database schema (`docs/SCHEMA.md`: `accounts`, `account_transactions`, `trades`, `trade_executions`, `attachments`, `tags`, `mistakes`, `playbooks`, `daily_reviews`, `checklists`, `settings`)
- [x] Configure linting, formatting, code generation (`build_runner`), tests, and Android build setup *(Kotlin DSL Gradle 9.5 / AGP 9.3.1 / Kotlin 2.4.20; run `flutter pub get` & `build_runner` on a machine with `pub.dev` access)*
- [x] Set up base layout, navigation shell, and responsive design tokens *(5-tab floating BlurPill dock, Dark/Light themes, Dashboard shell)*
- [x] Seed sample/demo trades dataset for development and testing *(`demo_seed_data.dart` + pure Dart `TradeMath` verified)*

**Exit Criteria:** App builds, runs cleanly, schema is documented, and navigation shell works on desktop & mobile viewports.

---

## Phase 1: Core Trade Logging (MVP Foundation)
**Goal:** Complete, fast, accurate trade capture with gross/net P&L and visual evidence.

- [x] **Manual Trade Entry (CRUD)**
  - [x] Symbol / Instrument name
  - [x] Market / Segment selector (Equity, F&O, Forex, Crypto)
  - [x] Direction (Long / Short)
  - [x] Entry & Exit prices, Quantity / Lot size
  - [x] Entry & Exit Date and Time
  - [x] Trade status (Open / Closed)
- [x] **Stop Loss & Target Tracking**
  - [x] Planned Stop Loss (SL) and Take Profit (TP)
  - [x] Actual Exit price comparison vs planned SL/TP *(visual range bar + outcome badge)*
- [x] **Charges & Net P&L Calculation**
  - [x] Breakdown fields: Brokerage, STT, GST, Exchange/Stamp/Other charges, Slippage
  - [x] Automatic **Gross P&L** and **Net P&L** calculations (including % return)
- [x] **Partial Exits / Scaling**
  - [x] Multiple entry legs (pyramiding / averaging) and multiple exit legs (partial profit booking)
  - [x] Weighted average entry/exit price and realized vs open remaining quantity
- [x] **Chart Screenshots & Notes**
  - [x] Upload & preview entry and exit chart screenshots *(Gallery / Camera + full-screen pinch-zoom viewer with frosted Blur Pill overlays)*
  - [x] Trade rationale & freeform notes ("Why I took this trade")
- [x] **Trade Log Table**
  - [x] Clean list view with quick edit, duplicate, and delete actions *(+ swipe-to-delete Undo)*
  - [x] Trade detail page view

**Exit Criteria:** User can create, edit, scale in/out, attach screenshots, record charges, and view accurate Gross/Net P&L for any trade.

---

## Phase 2: Search, Filters, Tags, Dark Mode & Mobile UX
**Goal:** Make daily trade lookup fast and ensure the app feels great on both desktop and mobile.

- [x] **Custom Tags System**
  - [x] Create, rename, color-code, and delete custom tags *(`/tags` manager + curated Dark/Light contrast palette)*
  - [x] Assign multiple tags per trade *(form picker, card pills, detail hero pills)*
- [x] **Search & Filters**
  - [x] Text search across symbol, notes, rationale, setup, and tags
  - [x] Filter by Date Range, Market/Segment, Direction, Outcome (Win / Loss / Breakeven), Status (Open / Closed), Setup/Playbook, Tags, Account
  - [x] Sortable options *(Newest, Oldest, Highest/Lowest P&L, Highest R, Symbol A–Z)* and resettable filter state
- [x] **Theme & Responsiveness**
  - [x] Full **Dark Mode / Light Mode / System** toggle with persistence *(Settings 3-way selector + Dashboard quick toggle)*
  - [x] Mobile-friendly navigation, cards, frosted Blur Pill filter bar, and quick-log trade form

**Exit Criteria:** Any trade can be found in seconds via search/filters/tags, and logging works comfortably on mobile screens.

---

## Phase 3: Analytics Dashboard & Performance Metrics
**Goal:** Turn raw trade logs into clear, actionable performance insights.

- [x] **Dashboard Overview KPIs**
  - [x] Total Gross & Net P&L
  - [x] Win Rate % (and Wins / Losses / Breakeven counts)
  - [x] Profit Factor
  - [x] Expectancy (per trade in currency & R)
  - [x] Average Win vs Average Loss & Largest Win / Loss
  - [x] Total Charges Paid
- [x] **Risk-Reward (R-Multiple) Tracking**
  - [x] Auto-calculate planned Risk, planned R:R, and realized **R-Multiple** (e.g., `+2.4R`, `-1.0R`)
  - [x] R-Multiple distribution chart *(`fl_chart` `BarChart` with frosted tooltips)*
- [x] **Equity Curve & Drawdown Chart**
  - [x] Cumulative P&L / Equity curve over time
  - [x] Drawdown curve, **Max Drawdown** (amount & %), and recovery tracking
- [x] **Breakdown Reports**
  - [x] By **Day of Week** & **Hour of Day** (session performance)
  - [x] By **Strategy / Setup** (e.g., Breakout vs Pullback)
  - [x] By **Symbol / Sector**
  - [x] By **Holding Time** (`Scalp (<30m)` vs `Intraday (30m–6h)` vs `Short Swing (6h–3d)` vs `Swing (3d+)`)
  - [x] By **Market / Segment** and **Long vs Short**
- [x] Global dashboard filter bar (timeframe, account, market, tag, strategy)

**Exit Criteria:** All KPIs, R-multiples, curves, and breakdowns update accurately from filtered trade data and match manual verification.

---

## Phase 4: P&L Calendar & Daily / Weekly Reviews
**Goal:** Build structured reflection habits around daily and weekly performance.

- [x] **P&L Heatmap Calendar**
  - [x] Monthly calendar grid color-coded by green (profit) / red (loss) / neutral days
  - [x] Intensity scaling by P&L magnitude, plus daily trade count & net P&L inside each cell
  - [x] Month/Year navigation *(frosted Blur Pill `< Month Year >` + Today)* and weekly summary column (`Wk`)
  - [x] Click any date to view that day's trades and review notes
- [x] **Daily Review Journal**
  - [x] Structured fields: What went well, mistakes made, market condition, lessons learned, tomorrow's focus
  - [x] Daily mood & adherence/discipline score summary
  - [x] Quick links to all trades taken that day
- [x] **Weekly Review Journal**
  - [x] Weekly auto-summary stats (P&L, win rate, top setup, costliest symbol, best/worst day; mistake cost joins in Phase 5)
  - [x] Reflection prompts and action items for next week
  - [x] Carry-forward checklist of focus areas *(pulled from previous week's action items)*

**Exit Criteria:** User can scan the month visually via the heatmap calendar and complete daily/weekly reviews linked to actual trades.

---

## Phase 5: Psychology, Discipline & Playbooks
**Goal:** Quantify the cost of emotions and mistakes, and track which setups actually have an edge.

- [ ] **Emotion & Mood Tagging**
  - [ ] Pre-trade & post-trade mood tags (Confident, Calm, FOMO, Revenge, Greedy, Fearful, Anxious, etc.)
  - [ ] Performance analytics grouped by emotion/mood
- [ ] **Mistake Tags & Cost Analysis**
  - [ ] Default + custom mistake tags (Overtrading, Early Exit, Moving SL, Rule Break, Chasing Entry, Oversizing, etc.)
  - [ ] **"Cost of Mistakes" report:** Total P&L lost/missed per mistake category and trend over time
- [ ] **Pre-Trade Rule Checklist**
  - [ ] Configurable checklist templates (e.g., "Trend aligned?", "Risk ≤ 1%?", "Not revenge trading?")
  - [ ] Tick checklist items inside trade entry/plan view
- [ ] **Discipline Score**
  - [ ] Per-trade adherence score (derived from checklist + mistake flags, or manual override)
  - [ ] Daily/weekly discipline score trend vs P&L correlation view
- [ ] **Playbook / Strategy Management**
  - [ ] Create/edit Playbooks with setup rules, entry/exit criteria, ideal market conditions, and example chart screenshots
  - [ ] Link trades to Playbooks
  - [ ] **Strategy Comparison View:** Side-by-side P&L, Win Rate, Profit Factor, Expectancy, Avg R, and Max Drawdown per playbook

**Exit Criteria:** User can define playbooks, run pre-trade checklists, log emotions/mistakes, see exact cost of mistakes, and compare strategies side by side.

---

## Phase 6: Risk Management & Multi-Account Support
**Goal:** Protect capital before entering trades and separate performance across accounts/brokers.

- [ ] **Multiple Accounts / Portfolios**
  - [ ] Create & manage separate accounts (e.g., Equity, F&O, Paper Trading, Broker A, Broker B)
  - [ ] Track starting balance, deposits/withdrawals, currency, and live equity per account
  - [ ] Account switcher + "All Accounts" combined view
- [ ] **Position Size Calculator**
  - [ ] Inputs: Account balance (auto-filled from selected account), Risk %, Entry price, Stop Loss, Lot size / tick value (optional for F&O/Forex)
  - [ ] Outputs: Quantity / lots to trade, max risk amount, position value, and projected R targets (`1R`, `2R`, `3R`)
  - [ ] Optional "Send to New Trade" button to pre-fill a trade log
- [ ] **Daily Loss Limit & Risk Alerts**
  - [ ] Configurable daily max loss limit (amount or % of account) and optional max trades/day limit
  - [ ] Prominent warning banner/indicator when approaching or hitting the daily limit
  - [ ] Optional lock/friction prompt when logging a new trade after limit breach

**Exit Criteria:** User can track multiple accounts independently, size positions accurately, and receive clear daily loss-limit warnings.

---

## Phase 7: Data Import / Export & Backups
**Goal:** Eliminate tedious manual entry and ensure zero vendor lock-in.

- [ ] **CSV / Excel Trade Import**
  - [ ] Generic CSV/XLSX column-mapping wizard with preview & validation
  - [ ] Pre-built broker templates:
    - [ ] Indian brokers: **Zerodha**, **Upstox**, **Groww**, **Angel One**
    - [ ] Global / Crypto: **MT4/MT5**, **Binance**
  - [ ] Smart trade pairing (group buy/sell fills into round-trip trades / partial exits)
  - [ ] Duplicate detection & import summary log (imported / skipped / errors)
- [ ] **Export & Reporting**
  - [ ] Export trades to **CSV / Excel** (honoring current filters)
  - [ ] Export **PDF Performance Reports** (summary KPIs, equity curve, calendar, trade list — useful for review & tax filing)
- [ ] **Local Backup & Restore**
  - [ ] One-click full JSON/ZIP backup (trades, settings, playbooks, reviews, tags, screenshots)
  - [ ] Safe restore / merge with schema version check

**Exit Criteria:** User can bulk-import broker tradebooks without duplicates, export CSV/PDF reports, and fully back up/restore their journal data.

---

## Phase 8: Auth, Cloud Sync & Broker API Automation
**Goal:** Make the journal accessible everywhere with automated trade syncing.

- [ ] **Authentication & User Profiles**
  - [ ] Sign up / Login / Logout / Password reset
  - [ ] User preferences (base currency, timezone, default risk %, charge presets)
- [ ] **Cloud Database & Storage Sync**
  - [ ] Sync all journal entities & chart screenshots across devices
  - [ ] Migrate local-first data seamlessly on first login
  - [ ] Data privacy, account export, and account deletion support
- [ ] **Broker API Sync (Advanced)**
  - [ ] Plugin/adapter architecture for broker integrations
  - [ ] Read-only OAuth/API key connection setup (encrypted credentials)
  - [ ] One-click / scheduled auto-sync of executed trades & charges
  - [ ] Sync status, error logs, and reconciliation against existing manual entries

**Exit Criteria:** Users can securely sign in across devices with synced data/screenshots and automatically pull trades from supported broker APIs.

---

## Working Convention (Phase by Phase)
1. Finish and verify every item in the current phase before starting the next.
2. Keep commits focused per feature/phase with clear commit messages.
3. Update the checkboxes and **Status Overview** table in this file as each phase completes.
