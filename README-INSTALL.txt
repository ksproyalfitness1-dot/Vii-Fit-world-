VII — GitHub update package

This update is based on the latest VII-GitHub-Complete-Updated.zip already supplied. It preserves the existing charcoal / lime visual theme, Supabase project, role separation and existing pages.

FILES
- index.html — updated client profile, BMI target sheet and trainer review tab
- app.js — BMI assessment history, generated target plans, PDF/print action and trainer review workflow
- style.css — responsive target sheet and subtle motion using the existing theme
- SUPABASE_BMI_SETUP.sql — additive tables and RLS policies for assessment history and trainer-reviewed target sheets

INSTALL
1. Replace index.html, app.js and style.css in your existing GitHub repository with these files.
2. In the existing Supabase project, run SUPABASE_BMI_SETUP.sql once in SQL Editor. It is additive and does not reset existing data.
3. Commit and push to GitHub; allow your current hosting deployment to finish.
4. Test with a client account first. Save a BMI assessment; the client should see a target sheet and history. If the client has an accepted trainer enrolment, the plan is marked Awaiting Trainer Review.
5. Sign in with that verified trainer account and open Client BMI & Targets to approve or request changes.

IMPORTANT
- Client profile stays compact (name, phone, city, country); professional fields remain trainer-only.
- Trainer Application is not a client dashboard feature. It remains in the trainer workspace only.
- Existing Supabase project, auth, permanent VII IDs and existing records are not reset.
- BMI and target recommendations are adult screening/fitness guidance, not medical diagnosis or guaranteed outcomes. Underweight clients are not assigned an automatic weight target.
- Frontend uses the existing Supabase publishable key only. Never add a service-role key to GitHub.

VALIDATION
JavaScript syntax, HTML parsing, SQL static checks and ZIP integrity should be checked before deployment. Live Supabase permissions and browser behaviour must still be tested in your project.
