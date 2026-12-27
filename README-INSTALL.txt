VII — REFERENCE-MATCH DASHBOARD BUILD
====================================

This package rebuilds the private VII workspace visual direction from the supplied
4-dashboard reference image. It keeps the existing Supabase application logic and
existing database configuration, while introducing four separate visual themes:

* Client: electric blue / cyan
* Trainer: violet / purple
* Admin: emerald / teal
* BMI & Transformation: amber / gold

Included: compact sidebar navigation, dense dashboard cards, chart-style panels,
role-specific accent colours, responsive layouts, and a client BMI calculator.
The BMI calculator currently calculates in the browser only; it does not save
assessment history to Supabase. No SQL migration is included or required for the
visual redesign. Persistent BMI history should be added only after reviewing the
current live schema and confirming the desired fields and access rules.

IMPORTANT PRESERVATION NOTES
- Existing Supabase application logic is retained; trainer application navigation is restricted to trainer accounts.
- Existing style.css and visual-upgrade.css are retained.
- Existing vii-dashboard-visuals.css is retained and overridden by the new theme.
- No Supabase URL/key, tables, RLS policies, users, or stored records are reset.
- The chart paths are visual layout examples, not imported personal history.

GITHUB INSTALL
1. Back up the current repository before uploading.
2. Extract this ZIP.
3. Upload all files in the ZIP to the same repository root, replacing matching files.
4. Add vii-reference-theme.css and vii-reference-dashboard.js.
5. Keep any other repository/deployment files not included here (for example
   vercel.json, package.json, .gitignore, and project configuration).
6. Deploy and test using a client, trainer, and admin account.

This is a frontend rebuild package. It has not been deployed to your Vercel site
or tested against the live Supabase account from this environment.
