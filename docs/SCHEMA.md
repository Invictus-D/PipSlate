# Database Schema — Trading Journal

Offline-first **SQLite** database managed by **Drift** (Phase 1–7), designed for seamless future sync to **Supabase Postgres** (Phase 8).

## Design Conventions
- **Primary keys:** Client-generated UUID v4 (`TEXT`) to prevent ID collisions during multi-device sync.
- **Timestamps:** ISO-8601 UTC (`INTEGER` epoch millis in Drift `dateTime()` or `TEXT` — stored as Drift `DateTimeColumn`).
- **Soft deletes:** Nullable `deleted_at` on syncable tables so deletions propagate cleanly in Phase 8.
- **Audit fields:** `created_at`, `updated_at` on every table.
- **Money & prices:** `REAL` (`DOUBLE PRECISION`) in SQLite/Postgres; formatted via `tabular-nums` in UI. Currency stored per account (default `INR`).

## Entity Relationship Diagram

```mermaid
erDiagram
    ACCOUNTS ||--o{ TRADES : contains
    ACCOUNTS ||--o{ ACCOUNT_TRANSACTIONS : tracks
    PLAYBOOKS ||--o{ TRADES : guides
    PLAYBOOKS ||--o{ PLAYBOOK_EXAMPLES : illustrates
    TRADES ||--o{ TRADE_EXECUTIONS : scales_via
    TRADES ||--o{ ATTACHMENTS : attaches
    TRADES ||--o{ TRADE_TAGS : tagged_with
    TAGS ||--o{ TRADE_TAGS : applied_to
    TRADES ||--o{ TRADE_MISTAKES : has
    MISTAKES ||--o{ TRADE_MISTAKES : recorded_on
    TRADES ||--o{ TRADE_CHECKLIST_ITEMS : verifies
    CHECKLIST_TEMPLATES ||--o{ CHECKLIST_TEMPLATE_ITEMS : contains
    DAILY_REVIEWS ||--o{ ACCOUNTS : scoped_to
```

## Tables

### 1. `accounts`
Separate portfolios/brokers (`F&O Main`, `Equity Swing`, `Paper Trading`, etc.).
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `name` | TEXT NOT NULL | Display name |
| `broker` | TEXT | e.g., Zerodha, Upstox, Groww, Angel One, Binance |
| `market_type` | TEXT NOT NULL | `equity`, `fno`, `forex`, `crypto`, `mixed` |
| `currency` | TEXT NOT NULL | Default `INR` |
| `starting_balance` | REAL NOT NULL | Initial capital |
| `daily_loss_limit` | REAL | Max loss amount per day (optional) |
| `daily_loss_limit_pct` | REAL | Max loss % per day (optional) |
| `max_trades_per_day` | INTEGER | Optional discipline guard |
| `default_risk_pct` | REAL NOT NULL | Default `1.0` |
| `is_archived` | BOOLEAN NOT NULL | Default `false` |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | Sync metadata |

### 2. `account_transactions`
Deposits and withdrawals for accurate equity curve & drawdown calculations (Phase 6).
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `account_id` | TEXT FK -> `accounts.id` | |
| `type` | TEXT NOT NULL | `deposit`, `withdrawal` |
| `amount` | REAL NOT NULL | Positive value |
| `note` | TEXT | |
| `occurred_at` | DATETIME NOT NULL | |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 3. `playbooks`
Trading setups/strategies with entry/exit rules (Phase 5).
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `name` | TEXT NOT NULL | e.g., Opening Range Breakout |
| `description` | TEXT | Summary |
| `entry_rules` | TEXT | Markdown / bullet list |
| `exit_rules` | TEXT | Markdown / bullet list |
| `ideal_conditions` | TEXT | Trend, volatility, session |
| `color_hex` | TEXT | UI badge accent |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 4. `playbook_examples`
Reference chart screenshots attached to a playbook.
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `playbook_id` | TEXT FK -> `playbooks.id` | |
| `file_path` | TEXT NOT NULL | Local path (synced URL in Phase 8) |
| `caption` | TEXT | |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 5. `trades`
Core trade record with summary P&L, charges, SL/TP, R-multiple, psychology, and adherence score.
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `account_id` | TEXT FK -> `accounts.id` | |
| `playbook_id` | TEXT FK -> `playbooks.id` NULL | Optional linked setup |
| `symbol` | TEXT NOT NULL | e.g., `NIFTY 24500 CE`, `RELIANCE` |
| `market` | TEXT NOT NULL | `equity`, `fno`, `forex`, `crypto` |
| `sector` | TEXT | Optional sector/index group |
| `direction` | TEXT NOT NULL | `long`, `short` |
| `status` | TEXT NOT NULL | `open`, `closed` |
| `entry_price` | REAL NOT NULL | Weighted avg entry |
| `exit_price` | REAL | Weighted avg exit (null if open) |
| `quantity` | REAL NOT NULL | Total units/qty |
| `lot_size` | REAL | Optional lot size metadata (F&O) |
| `stop_loss` | REAL | Planned SL |
| `take_profit` | REAL | Planned TP |
| `entry_at` | DATETIME NOT NULL | First entry timestamp |
| `exit_at` | DATETIME | Final exit timestamp |
| `brokerage` | REAL NOT NULL | Default `0` |
| `stt` | REAL NOT NULL | Default `0` |
| `gst` | REAL NOT NULL | Default `0` |
| `other_charges` | REAL NOT NULL | Stamp/exchange/SEBI fees, default `0` |
| `slippage` | REAL NOT NULL | Default `0` |
| `gross_pnl` | REAL NOT NULL | Cached gross P&L (recomputed from legs) |
| `net_pnl` | REAL NOT NULL | `gross_pnl - total_charges` |
| `r_multiple` | REAL | Realized R based on planned SL risk |
| `pre_mood` | TEXT | e.g., `confident`, `calm`, `fomo`, `anxious` |
| `post_mood` | TEXT | e.g., `satisfied`, `frustrated`, `revenge` |
| `discipline_score` | INTEGER | `0..100` |
| `rationale` | TEXT | Entry thesis ("Why I took this trade") |
| `notes` | TEXT | Post-trade reflection |
| `external_ref` | TEXT | Broker order/import dedupe key (Phase 7/8) |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 6. `trade_executions`
Supports scaling in (pyramiding/averaging) and partial exits.
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `trade_id` | TEXT FK -> `trades.id` | |
| `leg_type` | TEXT NOT NULL | `entry`, `exit` |
| `price` | REAL NOT NULL | Fill price |
| `quantity` | REAL NOT NULL | Fill quantity |
| `charges` | REAL NOT NULL | Optional per-leg fees |
| `executed_at` | DATETIME NOT NULL | |
| `note` | TEXT | |
| `external_fill_id` | TEXT | Dedupe ID for CSV / API imports |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 7. `attachments`
Entry/exit chart screenshots & documents attached to trades.
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `trade_id` | TEXT FK -> `trades.id` | |
| `kind` | TEXT NOT NULL | `entry_chart`, `exit_chart`, `other` |
| `file_path` | TEXT NOT NULL | Local path / future storage URL |
| `caption` | TEXT | |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 8. `tags` & `trade_tags`
Custom user tags with color coding.
- **`tags`**: `id`, `name` (UNIQUE), `color_hex`, `created_at`, `updated_at`, `deleted_at`
- **`trade_tags`**: composite PK (`trade_id`, `tag_id`)

### 9. `mistakes` & `trade_mistakes`
Mistake categories and cost-of-mistakes tracking (Phase 5).
- **`mistakes`**: `id`, `name` (UNIQUE), `description`, `color_hex`, `is_default`, `created_at`, `updated_at`, `deleted_at`
- **`trade_mistakes`**: composite PK (`trade_id`, `mistake_id`), `estimated_cost` (`REAL`, optional override)

### 10. `checklist_templates`, `checklist_template_items`, `trade_checklist_items`
Pre-trade rule checklists (Phase 5).
- **`checklist_templates`**: `id`, `name`, `playbook_id` (nullable), `is_default`, audit fields
- **`checklist_template_items`**: `id`, `template_id`, `label`, `sort_order`, `is_required`
- **`trade_checklist_items`**: `id`, `trade_id`, `label`, `is_checked`, `sort_order`

### 11. `daily_reviews`
Daily / weekly review journal entries (Phase 4).
| Column | Type | Notes |
| :--- | :--- | :--- |
| `id` | TEXT PK | UUID |
| `account_id` | TEXT FK -> `accounts.id` NULL | Null = All Accounts review |
| `review_type` | TEXT NOT NULL | `daily`, `weekly` |
| `review_date` | TEXT NOT NULL | `YYYY-MM-DD` (week start for weekly) |
| `market_condition` | TEXT | Trending, Range-bound, Choppy, High VIX |
| `went_well` | TEXT | |
| `mistakes_summary` | TEXT | |
| `lessons` | TEXT | |
| `next_focus` | TEXT | Action items for next day/week |
| `mood` | TEXT | |
| `discipline_score` | INTEGER | `0..100` |
| `created_at`, `updated_at`, `deleted_at` | DATETIME | |

### 12. `settings`
Simple key-value store synced alongside `shared_preferences`.
| Column | Type | Notes |
| :--- | :--- | :--- |
| `key` | TEXT PK | e.g., `theme_mode`, `active_account_id`, `seeded_demo_v1` |
| `value` | TEXT NOT NULL | JSON or plain string |
| `updated_at` | DATETIME NOT NULL | |
