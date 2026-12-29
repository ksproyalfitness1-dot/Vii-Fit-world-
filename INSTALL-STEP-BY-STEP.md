# Install VII staging on GitHub and Vercel

## GitHub

1. Download and extract `VII-Global-Complete-Release.zip`.
2. Open the existing repository `ksproyalfitness1-dot/Vii-Fit-world-`.
3. Create a new branch named `vii-v3-complete-staging`.
4. Upload the contents of the extracted `VII-Global-Complete-Release` folder to the repository root on that branch. At the root, you should see `index.html`, `app.js`, `styles.css`, `config.js`, `assets/`, `docs/`, and `supabase/`.
5. Commit the upload. Do not merge the branch into production yet.

## Vercel

1. Open the existing VII Vercel project.
2. Confirm it is connected to the same GitHub repository.
3. Select the new staging branch as a Preview deployment, or allow Vercel to build the branch preview.
4. Open the Preview URL and test desktop and mobile layouts.
5. Keep the current production deployment unchanged until the QA checklist passes.

## Supabase

1. Open the existing VII Supabase project.
2. Run `docs/SUPABASE-V3-AUDIT.sql` (read-only).
3. Save the result and confirm the 13 V3 foundation tables/functions are present.
4. Do not run the reference foundation SQL again.
5. Review the optional additive migration `supabase/optional-sql/0002_vii3_extended_platform.sql` and compare it with the audit output. Run once only after confirming the foundation and object definitions match.
6. Verify RLS and Storage policies with separate test accounts. Do not disable RLS to bypass a failure.
7. Confirm the intended admin Auth UUID and assign its admin role privately in Supabase.

## Test accounts

Use separate accounts for:
- Member/client
- Trainer applicant (before approval)
- Approved trainer
- VII admin

Do not test all roles using one account; role routing and consent checks need separate identities.
