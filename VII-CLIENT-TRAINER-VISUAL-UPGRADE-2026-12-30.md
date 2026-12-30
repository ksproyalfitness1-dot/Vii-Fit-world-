# VII Client + Trainer Visual Upgrade — 30 Dec 2026

## Included in this source package

- Added `vii-global-client-experience.css`, loaded after the existing stylesheet stack.
- Client workspace now has a screenshot-led dark/black + restrained neon-lime visual layer, scoped only to the client role. Existing trainer and admin workspace themes are not recoloured.
- Client navigation has improved icon sizing, active states, compact labels, desktop sidebar scrolling and mobile horizontal navigation without removing existing client tabs.
- Existing client dashboard metrics and chart components receive the new visual treatment.
- Added a body-composition overview panel using the client's existing latest recorded weight and BMI values. The human silhouette is explicitly illustrative, not a scan, diagnosis or fabricated muscle activation map.
- Public trainer cards now expose a clear **View trainer profile** action that expands the existing public professional record. The record uses already-loaded public career, portfolio and service-offering data. It retains the connect action.
- Trainer portraits are larger and framed prominently; cards remain responsive.
- No new Supabase tables, columns, RPCs, RLS policies or storage buckets were introduced by this visual upgrade.

## Existing functionality retained

The existing client and trainer menu definitions, role routing, profile editor, BMI/transformation, challenge, progress, plans, messages, reviews, food tracker, diet plan, reports, leaderboard, assessment, availability, trainer identity, application, client relationships, sessions, portfolio, offerings, reviews, diet plans, availability and reports remain in `app.js`.

## Important boundaries / not falsely marked complete

- Public review aggregation and public trainer rating display have not been added because the live review table definition and public read policy have not yet been verified against the connected Supabase project.
- Detailed exercise-to-muscle mapping is not invented. The body silhouette is illustrative until a verified exercise/muscle-group data model is confirmed.
- Live Supabase, RLS, Storage, account-role, desktop/mobile browser and Vercel production tests still require the user's staging environment and test accounts.
- No SQL migration is required for these CSS/markup changes. Do not run old migrations blindly; the app uses `vii_next_*` while the database may also contain `vii3_*` objects.

## Verification performed on this package

- `node --check app.js` — passed.
- HTML duplicate-ID scan — see the implementation test report.
- Local asset reference scan — see the implementation test report.
- Browser visual and authenticated integration testing — pending; not claimed as passed.

## Deployment safety

Deploy this package to a Vercel Preview/staging branch first. Keep the current production deployment and Supabase project. Promote only after the client, trainer and admin regression checklist passes.
