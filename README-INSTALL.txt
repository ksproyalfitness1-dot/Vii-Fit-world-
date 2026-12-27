VII — MODERN TECHNOLOGY WEBSITE (GITHUB READY)

This package preserves the previously finalized VII Modern Technology theme:
- Black / charcoal background
- Restrained neon-lime highlights
- White typography and compact premium dashboard cards
- Existing public pages, role-based workspaces and Supabase integration

TODAY'S REQUESTED UPDATES
1. Added lightweight dashboard animations for Client, Trainer and Admin workspaces.
2. Added the signed-in trainer's name to the Trainer Dashboard welcome message. The name is read from the existing Supabase profile, trainer profile, or auth metadata, with an email-name fallback.

FILES
- index.html
- style.css
- app.js

GITHUB INSTALLATION
1. Download and extract this ZIP.
2. Open the existing GitHub repository connected to your VII website.
3. Replace the existing index.html, style.css and app.js with these files.
4. Commit the changes to the same deployment branch.
5. Wait for the hosting deployment, then hard-refresh the website (Ctrl + Shift + R).

SUPABASE
- Existing Supabase URL and publishable key are retained in app.js.
- No database reset or SQL migration is required for these two UI updates.
- Do not replace the publishable key with a service-role key.

VALIDATION
- JavaScript syntax: checked with Node.js.
- HTML parsing: checked.
- Live authentication, database permissions and production deployment must be tested in your existing environment.
