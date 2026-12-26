# VII — Global Verified Fitness Professional Network

This package extends the existing VII Supabase project. It does **not** reset or replace the existing database.

## Included portals

- **Admin:** review every trainer account/application, open privately uploaded certificates, approve/reject applications, issue permanent VII IDs, and monitor clients, enrolments and reviews.
- **Trainer:** private dashboard, professional profile, verification status, clients, PT sessions, workout/diet plans, enrolment requests and approved reviews.
- **Client:** account registration, verified trainer directory, direct enrolment requests, enrolment status and post-enrolment reviews.
- **Public:** VII landing page, verified trainer directory and 90-day challenge.

## Files

- `index.html` — website structure
- `style.css` — VII dark / neon-lime design
- `app.js` — Supabase login, role routing and portal workflows
- `vii-next-migration.sql` — additive database migration for trainer signups, certificate storage, admin verification, client enrolments and reviews

## Setup — do these steps in order

1. **Back up your existing Supabase project.** Do not run a database reset.
2. Open Supabase → SQL Editor. Paste and run the complete `vii-next-migration.sql` file. If SQL Editor reports an error, stop and share the exact error; do not delete existing tables.
3. In the Supabase dashboard, open Authentication → URL Configuration. Add your final GitHub Pages website URL to Site URL and Redirect URLs. For GitHub Pages it will usually look like `https://YOUR-USERNAME.github.io/YOUR-REPOSITORY/`; replace both placeholders with your actual values.
4. In your GitHub repository, upload `index.html`, `style.css`, and `app.js` to the repository root. Keep the filenames exactly as shown.
5. In GitHub → Settings → Pages, publish from the `main` branch and `/ (root)`.
6. Open the published site and test client signup, trainer signup, admin login, application review, enrolment and review workflows.

## Admin access

Use the existing Supabase Auth admin email/password. The website does not offer admin signup. Admin dashboard access is checked against `profiles.role = 'admin'` through Supabase and database-side admin functions. Do not change your role to trainer or client.

## Security notes

- The browser contains only the Supabase project URL and **publishable** key. Never add a `service_role` or secret key to GitHub.
- Trainer identity approval is separate from membership/payment status.
- New trainer accounts are marked as trainer applicants, not verified trainers. Only the admin approval function issues a permanent VII ID.
- Certificate files are stored in a private bucket and opened through short-lived signed links.
- Client enrolment acceptance is handled by a database function; it creates a client record for the trainer.
- Supabase Row Level Security remains the security boundary. Review policies before public launch.

## Not included yet

Payment gateway activation, automated email/WhatsApp reminders, full client-facing workout/diet history, advanced analytics charts, multi-language support and independent third-party certificate verification are future phases. This is a working development build and must be tested against your live schema and policies before public production use.
