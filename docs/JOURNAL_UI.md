# Journal UI v1

Implementation branch `codex/quick-trade-entry` · comparison base `5af7b74`. Use the latest branch check for the exact build-free test revision. The screen numbers below match Journal-Screens.pdf. Sample values from the preview do not belong in the app.

## Where each view lives

| Views | Entry | Regression checks |
| --- | --- | --- |
| 01 | /home | Profile, account scope, settings, balance, today, risk alerts, chart scrubbing, time and advanced filters, activity, Add Trade, yesterday and recent results |
| 02, 07, 22 | /trades and /calendar | Keep both branch stacks under Journal. Check search, sort, filters, duplicate, delete and undo, month changes and review links |
| 03 | /analytics | Compare daily bars, full equity history, drawdown, distributions and all breakdown tabs. Bars show up to 30 active days in the selected scope. Tap for exact amounts |
| 04, 06, 24 | /trades/new and /trades/:id/edit | Native input and keypad share values. Verify forex, CFD and crypto precision, prefill, lots, fees, exchange rates, stop, target, partial fills, tags, checklist, mistakes, mood, notes, edits, discard and save |
| 05, 23 | /trades/:id | Real fills, charges, partial exit, edit and delete. Check camera denial, gallery, missing files, zoom, captions and removal |
| 08, 09 | /calendar/day/:dateKey and /calendar/week/:weekStartKey | Verify cross-day exits, local date, save, reopen and week carry-forward |
| 10–15 | /more, /accounts, /calculator, /tags, /psychology, /playbooks | Check theme and blur persistence, transfers, archive, risk limits, size prefill, tag search, discipline, templates, playbooks and comparisons |
| 16–18 | /data-io | Import mapping, preview, duplicates, export scope, native share, ZIP and JSON restore using disposable data |
| 19–21 | /cloud | Profile, offline mode, sign-in, sign-out, sync conflicts, broker credentials, selected account, manual import and file fallback |

## Verification

Run code generation, Flutter analysis and the full test suite. The dock tests check width, bounded height, selected icons and taps at phone, tablet and landscape sizes. The shell tests use fixture accounts and offline credentials. They exercise navigation and rendering, not remote transactions.

Keep the three labels Overview, Journal and Insights. Limit the dock to 88% of safe width and 420 dp, with 12 dp below it. Use a solid fallback for high contrast, reduced motion and disabled blur. Do not add blur to scrolling rows or put a plus inside the dock. Retain light and system appearance.

Before a device release, compare screenshots against the approved preview. Test gesture and three-button navigation, font scaling, keyboard and back, long account names, restart and midnight. Profile identical scroll and input sequences with blur on and off at 100, 1k, 10k and 50k trades. Record display rate, UI and raster p50/p95, slow frames and memory. No physical-device captures or timing results are included here.
