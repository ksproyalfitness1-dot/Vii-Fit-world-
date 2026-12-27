VII — GLOBAL VERIFIED FITNESS PROFESSIONAL NETWORK
Official modern website package

DESIGN
- Modern global technology-platform visual identity.
- Midnight graphite / navy surfaces, refined white typography, signal lime and electric cyan.
- Glass-style panels, responsive layouts and consistent homepage, client, trainer and admin workspaces.
- Motion system: page transitions, scroll reveal, animated numeric metrics, floating identity-card details, hover feedback and progress transitions.
- Respects the operating system's reduced-motion accessibility preference.

PACKAGE FILES
- index.html — complete website structure and homepage.
- style.css — responsive official VII theme and animation system.
- app.js — Supabase-connected authentication, role dashboards, trainer directory, verification workflows, client enrolments, trainer sessions/programmes, reviews, challenge tracking and BMI assessment.
- SUPABASE_BMI_SETUP.sql — optional private BMI storage setup for the existing Supabase project.

IMPORTANT: EXISTING SUPABASE PROJECT
The website is configured for the existing VII Supabase project using its publishable frontend key. No service-role key is included. Do not create a new Supabase project, reset the database, delete existing tables, or replace existing RLS policies.

INSTALLATION
1. Download and extract this ZIP.
2. Back up your current GitHub repository before replacing files.
3. Replace index.html, style.css and app.js in the repository with the files from this package.
4. Keep your existing Vercel/GitHub deployment configuration files (for example vercel.json) if present; they are not replaced by this package.
5. The BMI SQL is only needed if the table public.vii_client_bmi_profiles does not already exist. If the table and its owner-only RLS policies are already installed, do not run it again unnecessarily. Never reset the database.
6. Commit and push the files. Test sign-in, client, trainer and admin roles in the deployed website.

ROLE SEPARATION
- Trainer application is shown only in the trainer workspace; client dashboard navigation does not expose it.
- Trainer verification and administration remain separate from ordinary account registration.
- Admin access remains controlled by the existing Supabase role and policies.

BMI NOTE
BMI is a screening measure, not a diagnosis or a personalised medical prescription. This implementation calculates an adult BMI reference only for users aged 18+. It does not create a clinically validated target weight or medical treatment plan. Trainer review and professional judgement remain important.

TESTING STATUS
The package is checked for JavaScript syntax and ZIP integrity in the build environment. Live Supabase authentication, database permissions, browser rendering and Vercel deployment must still be tested in the user's environment after installation.
