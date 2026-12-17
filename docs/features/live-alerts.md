# Scheduled lives and their three alerts

Owner request, 17 Dec 2026: any seller can plan a live ahead of time, and
people get three alerts for it.

| When | Who | Kind | Where it's built |
|---|---|---|---|
| The seller posts the planned live | the seller's followers | `live_scheduled` | `notify_live_scheduled` trigger (also for the next week of a weekly live) |
| One hour before it starts | followers + people who saved the live | `live_reminder` | `live_reminders()`, run every 5 minutes by pg_cron (`supabase/README.md`) |
| It goes live | followers + people who saved the live | `followed_live` | `notify_live_started` (savers added) |

Rules:
- The seller never gets their own alerts; people who turned off "lives" in
  their notification settings get none.
- A live planned less than an hour ahead gets the "posted" alert only (it
  already says it starts soon). A new start time gets a new reminder.
- Tapping a "posted" or "reminder" alert opens the seller's shop, where the
  planned live is listed with its bookmark.

Already there before: planning a live with a date and time, weekly lives,
the interested count for the seller, and the "live started" alert.

Where it shows: in the app's notifications list now (mock mode too, where
the reminder job runs when the list is read). Phone pushes for all three
need the Firebase keys (P1-15), sent by the `notify` Edge Function.

Code: `live_plan.dart` (`liveReminderLead`, `liveReminderDue`),
`fake_live_repository.dart` (`fakeLiveAudience`, `announceFakeLive`,
`sendFakeLiveReminders`), migration `20261219090000_live_alerts.sql`,
tests `test/live_alerts_test.dart`, `supabase/tests/live_alerts_test.sql`.
