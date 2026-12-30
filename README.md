# VII — The Global Verified Fitness Professional Network

This is the integrated VII web application source, extended from the supplied repository. It preserves the existing Supabase browser configuration, sign-in/session flow, role-based workspaces, public directory, trainer verification, client progress, BMI, 90-day challenge, messaging, portfolio, services and administration areas.

## What's included in this handoff

- Public VII homepage, directory, About, Privacy and Terms pages.
- Supabase Auth and existing client/trainer/admin role routing.
- Existing client and trainer workflows retained.
- New client fitness assessment with consent control.
- Food tracker with meal categories, serving scaling, macros, history and explicit estimate/source labels.
- Trainer diet-plan versioning and publish-to-client workflow.
- Trainer availability with explicit timezone and online/in-person/hybrid modes.
- Client/trainer activity reports using actual stored records.
- Optional consistency leaderboard that excludes weight and body metrics.
- Responsive navy/cyan dashboard styling, emoji fitness visuals and data-driven charts.

## 30 Dec 2026 client + trainer visual upgrade

- `vii-global-client-experience.css` applies the approved black / restrained neon-lime reference style to the client workspace only, with improved icons, cards, charts, tab states and responsive navigation.
- Client overview includes a recorded-weight/BMI baseline panel and an explicitly illustrative body outline.
- Public trainer cards have larger portrait frames and a View trainer profile action that expands public career, portfolio and published service details.
- Existing trainer and admin role themes and existing Supabase table calls are preserved.
- See `VII-CLIENT-TRAINER-VISUAL-UPGRADE-2026-12-30.md` and `IMPLEMENTATION-TEST-REPORT-UPGRADE.md` for scope and test boundaries.

## Setup

1. Keep `config.js` connected to the existing Supabase project. It must contain only the browser-safe publishable/anon key; never use a service-role key in frontend code.
2. Upload the contents of this project folder to the root of the staging branch, not the ZIP file itself.
3. Deploy a Vercel Preview and test client, trainer and admin accounts separately.
4. Review `FINAL-RELEASE-NOTES.md` and the separate Supabase package before applying any SQL.

## Critical schema compatibility note

The supplied frontend currently calls `vii_next_*` tables. The recent VII database work also includes `vii3_*` tables. Those schemas are not automatically compatible. The separate migration intentionally checks for the `vii_next_*` foundation and aborts if it is missing. If the live project is `vii3_*` only, do not apply the `vii_next_*` migration; an audited adapter/migration is still required.

## External integration and launch gates

No licensed nutrition provider has been connected, so the catalog is not prefilled with invented food values. Custom food values are labelled estimates. The licensed provider, API credentials, attribution and serving conversion rules must be configured before verified food search or automatic meal combinations can be enabled. Postal-radius/distance ranking, advanced DST overlap ranking, completed-booking-only review enforcement, payment processing and complete cross-device browser QA remain separate launch gates. Payments are deferred by design.

See `FINAL-RELEASE-NOTES.md` for the exact release boundary and deployment sequence.
