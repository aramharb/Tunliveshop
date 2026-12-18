# Account safety: sign out everywhere, report a hacked account

Owner decision, 18 Dec 2026 ("build two"), after a review of account
recovery.

## Recovery stays with Google

FripiLive has no password of its own (Google sign-in only). A forgotten,
hacked or lost account comes back through Google's own checks (email,
phone, devices); the person then signs in again and finds their orders,
follows and shop. Face confirmation is left out: it needs a paid service
and face data is sensitive under INPDP rules.

## What was built

Profil > Amen el hesab (`AccountSecurityScreen`):

1. **Okhrej mel telephonet lo5rin** (sign out everywhere else): ends
   FripiLive on every other phone or browser and keeps this one
   (`AuthRepository.signOutOtherDevices`, Supabase `signOut(scope:
   others)` once real sign-in is wired). Other phones lose access when
   their current access token runs out (one hour at most with Supabase's
   default).
2. **Hesabi tsarq** (report a hacked account): optional note (500
   characters), then `report_hacked_account()`:
   - lives on air end at once, running auctions end unsold;
   - while frozen the account cannot edit its shop or products, plan or
     start lives, start auctions, buy, bid, make offers or send private
     messages;
   - its open orders (as buyer or seller) cannot be checked out,
     confirmed, shipped or cancelled by anyone, and the expiry job leaves
     them alone;
   - the app also signs out the other phones;
   - an `audit_log` entry is written for the report and for the release.

## The owner's check (SQL editor)

```sql
select * from account_freezes where status = 'frozen';
select * from audit_log where entity = 'account_freezes' order by id desc;
select release_account_freeze('<user id>', 'checked with them');
```

After a release, open orders whose confirm time passed while frozen expire
at the next expiry run.

## Files

- `lib/features/trust/domain/account_freeze.dart`, fake in
  `fake_trust_repository.dart`, screen in `account_security_screen.dart`.
- `supabase/migrations/20261221090000_account_security.sql`,
  `supabase/tests/account_security_test.sql`.
- Tests: `test/account_security_test.dart`,
  `test/widget/account_security_flow_test.dart`.
