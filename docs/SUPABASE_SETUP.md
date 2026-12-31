# Supabase setup for PipSlate (Android / mobile)

PipSlate works offline by default. Connect your own Supabase project to sync your journal, accounts, trades, preferences and supported chart screenshots across devices. You do not need a computer or a paid server for setup; a mobile browser works.

> **Before starting:** Keep a local ZIP backup (including screenshots) using PipSlate's export screen. Do not clear app data, uninstall, or use **Delete Journal & Wipe Local Data** to fix a connection. This guide uses a **new Supabase project**.

## 1. Create your Supabase project

1. Open [Supabase Dashboard](https://supabase.com/dashboard) in your browser. Sign up or sign in (GitHub is fine).
2. Select or create an organization and choose **New project**.
3. Enter a project name (for example, `PipSlate`), generate a strong database password, select a suitable region and create the project. Save the password securely; it is not needed in the app.
4. Under **Data access**, if shown:
   - **Enable Data API:** ON. PipSlate uses the Data API.
   - **Automatically expose new tables / Default privileges for new entities:** leave OFF (the setup SQL grants the required authenticated access explicitly).
   - Keep any RLS protection enabled. The SQL below explicitly enables RLS on the journal tables.
5. Wait for the database to finish provisioning. You can use your browser's desktop-site mode if a dashboard menu is hard to find on mobile.

## 2. Run the complete setup SQL (one time)

1. Open [SUPABASE_SETUP.sql](SUPABASE_SETUP.sql) in this repository. Tap **Raw** or the file's copy button and copy the entire file, from its initial comment through the last semicolon.
2. In the Supabase project, open **SQL Editor → New query**.
3. Paste the full SQL and tap **Run**. It should finish with the result:

   ```text
   PipSlate setup complete
   ```

4. Open **Table Editor** (schema `public`) and confirm these tables exist: `journal_records`, `user_profiles`, `accounts`, `trades`, `account_transactions`, `playbooks`, and `attachments`.
5. Open **Storage → Buckets** and confirm there is a private bucket named `screenshots`.

The combined setup file is the original new-project script: it includes [SUPABASE_SCHEMA.sql](SUPABASE_SCHEMA.sql), [SYNC_V2.sql](SYNC_V2.sql), the required grants and the success check in one transaction. **Do not run the two separate files as well.** This script is not a migration for an existing project; some policies are created only once. If you already ran the setup successfully, skip this step. Do not drop tables or disable RLS to fix SQL errors.

## 3. Get the Project URL and public API key

Use the project's **Connect** dialog or **Settings → API Keys** to copy:

| Field | Example (not a real credential) |
| --- | --- |
| Project URL | `https://your-project-ref.supabase.co` |
| Publishable key (or legacy anon public key) | `sb_publishable_...` |

Copy the base Project URL only, without `/rest/v1`, `/auth/v1`, or other API paths. Do not use the dashboard URL or a database connection string. **Never** put the secret key, `service_role` key, database password or GitHub password into PipSlate or commit credentials to this repository.

## 4. Connect PipSlate and sign in

1. Open PipSlate → **More / Tools & Settings → Cloud Sync & Broker APIs → Account**.
2. Under **Connect Supabase Backend**, paste the **Supabase Project URL** and **Anon / Publishable Key**. Double-check both values before saving; current builds hide the connection form once configured.
3. Tap **Save & Connect**.
4. Tap **Create Account**, then enter the email and a new password you want to use for the journal. Tap **Sign Up**.
5. If email confirmation is enabled, open the confirmation email and tap its verification link.
6. Return to the app, choose **Sign In**, and enter the same email and password.

The GitHub login used for creating the Supabase project is not the journal login. The app uses your project's email/password authentication. If sign-up is disabled, open **Authentication → Sign In / Providers** and verify that email authentication and new user sign-ups are enabled. Alternatively, the project administrator can create a confirmed user under **Authentication → Users**; do not share its password.

If the email verification browser ends on `localhost:3000` or an unreachable redirect, check **Authentication → Users** in the project. If the user's email is confirmed, return to PipSlate and sign in. If it is not, request another confirmation or use the project's supported verification flow.

## 5. Upload the existing local journal

1. Go to **Cloud Sync & Broker APIs → Cloud Sync**.
2. Tap **Migrate Local Data & Sync Now** for your first sync; after that, use **Sync Now**.
3. Wait for **Cloud Sync Status** to show `SYNCED`. Check the last sync time and **SYNC ACTIVITY & ERROR LOG** for upload/download counts and errors.

### Check the database

In the Supabase dashboard, select **Table Editor → public → journal_records**. This is the current sync engine's primary journal table. The `record_key` identifies a record and `payload` holds its contents. The separate legacy `accounts`, `trades` and other tables can remain empty even when sync works. Preferences are stored in `user_profiles`.

Optional read-only check in the SQL Editor:

```sql
select split_part(record_key, '/', 1) as record_type, count(*) as total
from public.journal_records
group by 1
order by 1;

select count(*) as profiles from public.user_profiles;
```

The dashboard administrator can see the project's records; the app is restricted to the signed-in user's records by RLS. Do not post journal payloads or user IDs publicly.

## 6. Check screenshots and restore

1. Attach a chart screenshot to a trade, save it, and tap **Sync Now**.
2. Look for an image upload count (for example, `imgs ↑1`) in the sync log.
3. In Supabase, open **Storage → Buckets → screenshots**. Open the folder for your user's ID and verify the uploaded object is present. Keep the bucket private.
4. On a second device or disposable test installation of PipSlate, configure the **same** project URL and public key, sign in using the **same** journal account and tap the first-sync button (or **Sync Now**).
5. Verify the accounts, trades, trade details and the attached screenshot actually open on the second installation. An upload count alone is not a restore test.

Keep the original installation and ZIP backup until the restore has been verified. Do not switch an existing journal to a different Supabase user or project just to test; journal ownership is bound to the original connection.

## Troubleshooting

| Problem | What to check |
| --- | --- |
| Sign-up or sign-in returns 404 | Check the base Project URL; remove any API suffix such as `/rest/v1` or `/auth/v1`. Check that the project is running. If the configuration form is hidden, preserve local data and seek a safe configuration fix instead of clearing app data. |
| Email verification or login fails | Check the email confirmation status in Authentication → Users and make sure the correct project and email provider are being used. |
| Permission denied / table missing | Check that Data API is enabled, the complete setup SQL succeeded in the correct project, and authenticated grants and RLS policies are present. Do not disable RLS. |
| Accounts/trades tables empty | Inspect `public.journal_records` instead. Sync V2 stores the current journal records there. |
| No screenshot in Storage | Attach a supported image, save the trade, sync again, and check the image count, log errors and the private `screenshots` bucket. |
| Restore has no trades | Confirm both devices have the same Project URL and journal account. Check `journal_records` and sync logs before changing anything; keep the ZIP backup. |

### Official Supabase references

- [API keys and project security](https://supabase.com/docs/guides/database/secure-data)
- [Data API grants and RLS](https://supabase.com/docs/guides/api/securing-your-api)
