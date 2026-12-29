VII — COMPLETE STAGING RELEASE

1) Extract this ZIP.
2) The main app files are at the top level: index.html, app.js, styles.css, config.js, assets/.
3) Create a NEW branch in the existing VII GitHub repository. Do not replace the production branch yet.
4) Upload the contents of this folder to the repository root on that new branch.
5) Let Vercel deploy a Preview URL.
6) Read docs/DEPLOYMENT.md and docs/QA-CHECKLIST.md.
7) Run docs/SUPABASE-V3-AUDIT.sql first. Do NOT run the reference 0001 foundation SQL again.
8) Review supabase/optional-sql/0002_vii3_extended_platform.sql against the audit output before running it.
9) Test client, trainer applicant, approved trainer and admin accounts on the preview.

IMPORTANT: This is a staging implementation. Live Supabase workflows, RLS, storage and the optional migration have not been executed/verified from this environment. Keep RLS enabled. Never put a service_role key in frontend code.
