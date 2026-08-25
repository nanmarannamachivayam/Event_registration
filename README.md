# student_event_app

A Flutter student event registration app connected to Supabase authentication.

## Run With Supabase

1. In Supabase, run [`supabase_schema.sql`](supabase_schema.sql) in the SQL Editor. It creates the `profiles` and `event_registrations` tables and their row-level security policies.
2. Copy the project URL and the publishable/anon public key from **Project Settings > API**.
3. Run the app from PowerShell, replacing both placeholders:

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key
```

The login and account creation forms use Supabase email/password authentication. Account profiles and event registrations are stored in Supabase and loaded for the signed-in user. The public key is suitable for a client app; never put a `service_role` key in Flutter code or a `--dart-define` value.

The event catalog and seat totals remain local demo data. Registration records are persisted in Supabase.
