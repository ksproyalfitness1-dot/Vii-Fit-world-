VII V3 — COMPLETE FRONTEND SOURCE FILES (STAGING)
=================================================

FILES IN THIS FOLDER
- index.html       Complete page structure: public homepage, login/signup, workspaces
- styles.css      Responsive premium navy / blue / cyan visual system
- app.js          Supabase email/password auth, role routing, public trainer directory,
                  workspace navigation and safe UI rendering
- config.js       Already contains the VII Supabase URL and browser-safe publishable key
- config.example.js  Configuration template
- vercel.json     Static Vercel hosting configuration

UPLOAD — FOLLOW THESE STEPS ONLY
1. Download and extract this ZIP on your computer.
2. Open your GitHub repository: https://github.com/ksproyalfitness1-dot/Vii-Fit-world-
3. Create a new branch named: vii-v3-staging
4. In that branch, upload all 7 files from this folder to a NEW folder named vii-v3-staging.
5. Do not delete or overwrite the existing root files.
6. In Vercel, create a Preview deployment with Root Directory = vii-v3-staging.
7. Test the preview before considering any production replacement.

SUPABASE SAFETY
- Uses the existing VII Supabase project and browser-safe publishable key.
- Never add a service_role key to frontend files.
- Do not rerun the foundation or security migrations as part of this upload.
- Do not delete, rename, truncate or reset existing tables, users or storage buckets.
- Admin access is never granted by public signup.

IMPORTANT FEATURE STATUS — PLEASE READ
This is the full source-file set for the current V3 frontend shell, not a claim that
all VII platform workflows are finished or production-tested. It currently includes
public landing page, authentication, role-based workspace routing and the public
verified-trainer directory query. The following still require exact V3 schema/RPC
contracts and end-to-end testing before they can be called functional: connection
requests and acceptance, booking lifecycle, BMI save/history, consent-controlled
progress, 90-day challenge logging, trainer application submission, admin approval,
private storage uploads, and nutrition-provider integration.

The current database audit confirms the V3 tables and security policies exist, but
this frontend package does not yet implement all of those write workflows. Do not
invite real users or switch the live site to this preview until those are connected
and tested with non-sensitive test accounts.

If a directory query returns a column error, stop and match the select list to the
actual vii3_trainer_profiles columns. Do not disable RLS to bypass errors.
