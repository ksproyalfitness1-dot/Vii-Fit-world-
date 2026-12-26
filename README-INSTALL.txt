VII PLATFORM — RELEASE 1 (ADMIN ROLE ROUTING FIX)

This package preserves the existing VII site files and adds a safer role-routing
check. It does not claim to implement every future feature in the VII global
platform vision.

INSTALL
1. Back up the current GitHub repository files.
2. Replace index.html, style.css and app.js in the repository root with these files.
3. Commit the changes and wait for deployment.
4. Open the site, sign out, then sign in using the selected admin account.
5. Confirm that the workspace title says GLOBAL ADMIN.

DATABASE
- The SQL file is a reference copy of the previously saved migration.
- Do NOT run it again automatically.
- The admin profile repair was a separate SQL operation which you reported as completed.
- Browser code uses only the Supabase publishable key. Never place a service_role key in GitHub.

IMPORTANT LIMITATION
The JavaScript syntax is checked, but live Supabase login, RLS permissions, every
dashboard workflow, payment integration, and the full global feature roadmap have
not yet been end-to-end tested. This is a safe next release, not a claim that all
VII vision features are finished.
