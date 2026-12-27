VII — COMPLETE EXPERIENCE & DASHBOARD POLISH
============================================

PACKAGE CONTENTS
- index.html: VII public homepage, directory, challenge and role workspaces.
- style.css and the visual theme CSS files: responsive UI and four role colour systems.
- vii-final-experience.css: final layout, readable type, missing BMI journey card styles,
  homepage colour treatment, responsive spacing and motion refinements.
- app.js: existing Supabase application logic, preserved from the previous package.
- vii-reference-dashboard.js: browser-side BMI estimate interaction.

DESIGN
- Homepage: deep navy with cobalt, cyan and restrained violet accents.
- Client: electric blue and cyan.
- Trainer: violet and purple.
- Admin: emerald and teal.
- BMI & Transformation: amber and gold.
- No gym stock photography. Dashboard graphics are CSS/SVG UI elements.

IMPORTANT DATA NOTES
- Existing Supabase URL, publishable key, authentication and application logic are retained.
- No SQL migration is included. Do not reset or recreate the existing Supabase project.
- Existing metrics continue to be populated by the app's current Supabase queries.
  Empty or unavailable values should remain blank/dashes rather than invented figures.
- The BMI estimate runs in the browser and is not saved to Supabase in this package.
  BMI is a screening measure, not a diagnosis or personalised medical target.
- The illustrative chart artwork is labelled as illustrative; it is not represented as
  a historical record or live metric.

GITHUB UPDATE
1. Back up the current repository before replacing anything.
2. Extract the ZIP.
3. Upload the included files to the same repository root, replacing matching files.
4. Keep any other deployment files not included in this ZIP (for example vercel.json,
   .gitignore, package configuration or custom environment files).
5. Commit and wait for Vercel deployment. Then hard-refresh with Ctrl + Shift + R.
6. Test login separately with client, trainer and admin accounts.

SECURITY
- Keep the Supabase service_role key out of browser files and GitHub.
- Do not disable RLS to make a screen work.
- This package has not been deployed to the live site or end-to-end tested against
  the live Supabase project. Test all role permissions before inviting real users.
