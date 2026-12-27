VII — PROFESSIONAL COPY & FOUR-DASHBOARD CONTENT UPGRADE
========================================================

This package improves the public website copy and the wording across the Client,
Trainer, Admin and BMI & Transformation workspaces. It is based on the previously
supplied VII four-dashboard reference build.

CONTENT DIRECTION
- Clear, professional global-network positioning.
- Trainer copy explains professional identity, career records, client management,
  sessions and independent verification.
- Client copy explains private member records, trainer discovery, enrolment,
  self-guided progress and the 90-day challenge.
- Admin copy explains evidence review, verification decisions, account oversight,
  moderation and platform governance.
- BMI copy explains measurement entry, adult BMI screening, goal planning and
  reassessment, without presenting BMI as a diagnosis.
- Improved spacing and hierarchy for the public "How VII works" cards so step
  numbers and role labels no longer run together.

PRESERVATION
- Original Supabase app.js is preserved byte-for-byte from the prior reference ZIP.
- Existing database tables, policies, auth roles, keys and stored records are not
  changed. No SQL migration is included or required for this copy update.
- Four dashboard colour themes remain: Client blue/cyan, Trainer violet, Admin
  emerald/teal, and BMI amber/gold.
- Existing visual assets, SVG chart artwork and role navigation are retained.
- Chart artwork is labelled as illustrative where live historical data is not
  currently connected.

FILES
index.html
style.css
app.js
visual-upgrade.css
vii-dashboard-visuals.css
vii-reference-theme.css
vii-reference-dashboard.js
vii-copy-polish.css
README-INSTALL.txt

INSTALL
1. Back up the current GitHub repository.
2. Extract this ZIP.
3. Upload all files to the existing repository root and replace matching files.
4. Keep deployment/configuration files not included in this ZIP (for example
   vercel.json, package.json and .gitignore).
5. Deploy through Vercel and test with one Client, one Trainer and the Admin account.

LIMITATIONS
- This is a copy/content and UI hierarchy improvement, not a new backend release.
- BMI calculation remains browser-side; assessment history is not saved to Supabase.
- Do not reset Supabase. No live deployment or live-account integration test has
  been performed from this environment.
