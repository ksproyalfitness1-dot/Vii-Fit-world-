VII PREMIUM BRAND RELEASE

Upload/replace these four files in the root of your GitHub Pages repository:
- index.html
- style.css
- app.js
- vii-hero.png

This is a visual redesign of the existing VII app. Existing HTML IDs, Supabase
client calls and JavaScript event hooks were retained. No SQL migration is included
or required for this visual update. Keep the existing Supabase URL and publishable
key in app.js; never add a service_role key to browser files.

After deployment, test login separately for admin, trainer and client accounts.
This release has passed JavaScript syntax validation only; it has not been
end-to-end tested against the live Supabase project.
