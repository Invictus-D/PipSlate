# Trading Journal — Product Roadmap

A phase-by-phase build plan covering every feature of the Trading Journal app. Work through phases sequentially, updating checkboxes as items are completed.

## Status Overview

| Phase | Focus | Status |
| :--- | :--- | :---: |
| **Phase 0** | Architecture, Tech Stack & Project Setup | ⬜ Not Started |
| **Phase 1** | Core Trade Logging (MVP Foundation) | ⬜ Not Started |
| **Phase 2** | Search, Filters, Tags, Dark Mode & Mobile UX | ⬜ Not Started |
| **Phase 3** | Analytics Dashboard & Performance Metrics | ⬜ Not Started |
| **Phase 4** | P&L Calendar & Daily / Weekly Reviews | ⬜ Not Started |
| **Phase 5** | Psychology, Discipline & Playbooks | ⬜ Not Started |
| **Phase 6** | Risk Management & Multi-Account Support | ⬜ Not Started |
| **Phase 7** | Data Import / Export & Backups | ⬜ Not Started |
| **Phase 8** | Auth, Cloud Sync & Broker API Automation | ⬜ Not Started |

---

## Phase 0: Architecture, Tech Stack & Project Setup
**Goal:** Lock down stack, data model, UI design system, and repo foundation before writing features.

- [ ] Choose platform & tech stack (e.g., Web App / PWA with frontend framework, database, charting library, and file storage for screenshots)
- [ ] Decide persistence strategy (local-first vs cloud backend, migration path to Phase 8 auth/sync)
- [ ] Design core database schema (`accounts`, `trades`, `trade_executions`, `attachments`, `tags`, `mistakes`, `playbooks`, `daily_reviews`, `checklists`, `settings`)
- [ ] Configure linting, formatting, TypeScript/type checks, test runner, and build scripts
- [ ] Set up base layout, navigation shell, and responsive design tokens (light & dark theme foundation)
- [ ] Seed sample/demo trades dataset for development and testing

**Exit Criteria:** App builds, runs cleanly, schema is documented, and navigation shell works on desktop & mobile viewports.

---

## Phase 1: Core Trade Logging (MVP Foundation)
**Goal:** Complete, fast, accurate trade capture with gross/net P&L and visual evidence.

- [ ] **Manual Trade Entry (CRUD)**
  - [ ] Symbol / Instrument name
  - [ ] Market / Segment selector (Equity, F&O, Forex, Crypto)
  - [ ] Direction (Long / Short)
  - [ ] Entry & Exit prices, Quantity / Lot size
  - [ ] Entry & Exit Date and Time
  - [ ] Trade status (Open / Closed)
- [ ] **Stop Loss & Target Tracking**
  - [ ] Planned Stop Loss (SL) and Take Profit (TP)
  - [ ] Actual Exit price comparison vs planned SL/TP
- [ ] **Charges & Net P&L Calculation**
  - [ ] Breakdown fields: Brokerage, STT, GST, Exchange/Stamp/Other charges, Slippage
  - [ ] Automatic **Gross P&L** and **Net P&L** calculations (including % return)
- [ ] **Partial Exits / Scaling**
  - [ ] Multiple entry legs (pyramiding / averaging) and multiple exit legs (partial profit booking)
  - [ ] Weighted average entry/exit price and realized vs unrealized P&L
- [ ] **Chart Screenshots & Notes**
  - [ ] Upload & preview entry and exit chart screenshots (drag-and-drop / paste support)
  - [ ] Trade rationale & freeform notes ("Why I took this trade")
- [ ] **Trade Log Table**
  - [ ] Clean list/table view with quick edit, duplicate, and delete actions
  - [ ] Trade detail drawer/page view

**Exit Criteria:** User can create, edit, scale in/out, attach screenshots, record charges, and view accurate Gross/Net P&L for any trade.

---

## Phase 2: Search, Filters, Tags, Dark Mode & Mobile UX
**Goal:** Make daily trade lookup fast and ensure the app feels great on both desktop and mobile.

- [ ] **Custom Tags System**
  - [ ] Create, rename, color-code, and delete custom tags
  - [ ] Assign multiple tags per trade
- [ ] **Search & Filters**
  - [ ] Text search across symbol and notes
  - [ ] Filter by Date Range, Market/Segment, Direction, Outcome (Win / Loss / Breakeven), Status (Open / Closed), Setup/Playbook, Tags, Account
  - [ ] Sortable columns and saved/resettable filter state
- [ ] **Theme & Responsiveness**
  - [ ] Full **Dark Mode / Light Mode** toggle (with system preference support & persistence)
  - [ ] Mobile-friendly navigation, cards, and quick-log trade form

**Exit Criteria:** Any trade can be found in seconds via search/filters/tags, and logging works comfortably on mobile screens.

---

## Phase 3: Analytics Dashboard & Performance Metrics
**Goal:** Turn raw trade logs into clear, actionable performance insights.

- [ ] **Dashboard Overview KPIs**
  - [ ] Total Gross & Net P&L
  - [ ] Win Rate % (and Wins / Losses / Breakeven counts)
  - [ ] Profit Factor
  - [ ] Expectancy (per trade in currency & R)
  - [ ] Average Win vs Average Loss & Largest Win / Loss
  - [ ] Total Charges Paid
- [ ] **Risk-Reward (R-Multiple) Tracking**
  - [ ] Auto-calculate planned Risk, planned R:R, and realized **R-Multiple** (e.g., `+2.4R`, `-1.0R`)
  - [ ] R-Multiple distribution chart
- [ ] **Equity Curve & Drawdown Chart**
  - [ ] Cumulative P&L / Equity curve over time
  - [ ] Drawdown curve, **Max Drawdown** (amount & %), and recovery tracking
- [ ] **Breakdown Reports**
  - [ ] By **Day of Week** & **Hour of Day** (session performance)
  - [ ] By **Strategy / Setup** (e.g., Breakout vs Pullback)
  - [ ] By **Symbol / Sector**
  - [ ] By **Holding Time** (Scalp vs Intraday vs Swing)
  - [ ] By **Market / Segment** and **Long vs Short**
- [ ] Global dashboard filter bar (date range, account, market, tag, strategy)

**Exit Criteria:** All KPIs, R-multiples, curves, and breakdowns update accurately from filtered trade data and match manual verification.

---

## Phase 4: P&L Calendar & Daily / Weekly Reviews
**Goal:** Build structured reflection habits around daily and weekly performance.

- [ ] **P&L Heatmap Calendar**
  - [ ] Monthly calendar grid color-coded by green (profit) / red (loss) / neutral days
  - [ ] Intensity scaling by P&L magnitude, plus daily trade count & net P&L inside each cell
  - [ ] Month/Year navigation and weekly summary column
  - [ ] Click any date to view that day's trades and review notes
- [ ] **Daily Review Journal**
  - [ ] Structured fields: What went well, mistakes made, market condition, lessons learned, tomorrow's focus
  - [ ] Daily mood & adherence summary
  - [ ] Quick links to all trades taken that day
- [ ] **Weekly Review Journal**
  - [ ] Weekly auto-summary stats (P&L, win rate, top setup, costliest mistake)
  - [ ] Reflection prompts and action items for next week
  - [ ] Carry-forward checklist of focus areas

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
