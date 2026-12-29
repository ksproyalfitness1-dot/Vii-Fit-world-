# VII implementation and static test report

## Implemented in source

- Retained existing homepage, auth/session flow, client/trainer/admin workspaces, profile and verification flows, trainer discovery baseline, connections, BMI, challenge, progress, plans, messages, portfolio, offerings, reviews and admin views.
- Added client assessment and optional explicit trainer-access consent.
- Added food tracking with meal type, serving quantity, calorie/macro calculation, source-status display and user-estimate labeling.
- Added trainer diet-plan version authoring and published-only client visibility.
- Added trainer availability slots with timezone and end-after-start validation.
- Added activity-based client/trainer reports and optional consistency leaderboard.
- Added additive SQL objects, RLS policies, indexes and leaderboard RPC in the separate migration package.

## Static checks run

- `node --check app.js` — passed.
- HTML parser — passed.
- Duplicate static HTML IDs — none found.
- Root HTML local asset references — all resolved.
- New application table names checked against the new migration definitions.
- SQL source scanned for destructive table operations — no DROP TABLE, TRUNCATE or DELETE FROM statements in the new migration. Policy/trigger replacement uses DROP POLICY/TRIGGER IF EXISTS only.

## Not tested / not claimed

- No live Supabase SQL execution, Auth, RLS, Storage, role, booking or multi-account test was possible here.
- No full browser/device visual regression or accessibility audit was completed.
- Existing source app calls `vii_next_*`; recent VII work also uses `vii3_*`. The migration fails closed unless its `vii_next_*` prerequisites exist. A `vii3`-only live project needs an audited adapter before deployment.
- Nutrition provider licensing/API credentials and trusted serving conversions are not configured. No fake nutrition data is seeded.
- Postal-radius/distance ranking, advanced DST overlap ranking, completed-booking review enforcement and payment processing are not complete. Payments are deferred.

**Release status: enhanced staging handoff; not production-certified.**

## 2026-12-29 — Review submission and role-routing patch
- Added a trainer-to-client review workflow using the new additive `vii_next_trainer_client_reviews` table; client-to-trainer reviews remain in the existing `vii_next_reviews` table.
- Trainer review form is limited to accepted client connections; the database INSERT policy independently enforces trainer role and accepted connection ownership.
- Added connected-party basic profile read policy so trainers can see names for accepted clients without making all member profiles public.
- Added role-specific section allow-lists in the frontend so client, trainer, and admin workspaces cannot open another role's dashboard sections through the UI.
- Kept existing auth, existing tables, existing review records, existing trainer application flow, and existing data intact.
- Static checks: `node --check` for all JavaScript files and HTML parser check passed.
- Not yet verified against live Supabase or production browser sessions. Run `VII-REVIEW-AND-ROUTING-FIX.sql` in the existing Supabase project before testing trainer review submission.
