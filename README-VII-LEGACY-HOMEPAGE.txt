VII — GLOBAL TRAINER LEGACY HOMEPAGE UPDATE

WHAT CHANGED
- Rebuilt only the public homepage around the message: “Trainers Can Build Their Legacy.”
- Added a compact cinematic hero, glass-effect navigation and panels, gym-inspired iconography, global professional pillars, a verified trainer preview, career/portfolio highlights, the 90-Day Journey banner and founder footer.
- The homepage trainer preview continues to use the existing public, approved trainer-directory loader. No sample trainer names, fabricated VII IDs, ratings or global member counts have been added.
- Added a Terms of Service public page and connected its footer link and route.
- Kept the existing Privacy Policy page and repaired/retained its public navigation handler.
- Added a local optimized hero image and responsive styling with reduced-motion support.

WHAT DID NOT CHANGE
- No Supabase schema, SQL, tables, policies, records, storage buckets or auth settings were changed.
- Existing config.js, Supabase connection settings and locations.js are carried forward unchanged.
- Existing login/signup modal and role selection are preserved.
- Existing trainer, client and admin workspaces and their data operations are preserved.
- No payment gateway or new backend service was introduced.

INSTALL
1. Download and extract this ZIP.
2. Replace the files in your GitHub repository with the included project files (or upload the extracted contents while preserving the folder structure).
3. Commit and push to the same Vercel-connected GitHub repository.
4. Do not run any SQL for this homepage update.
5. Confirm config.js still contains your existing project configuration before deployment; this package preserves the source copy.

QA NOTES
- app.js passes Node syntax validation.
- HTML IDs are unique; homepage, directory, journey, about, privacy, terms and workspace roots are present.
- Terms and privacy routes are wired to the existing public-page navigation.
- The hero image is stored locally as vii-legacy-hero.webp.
- A full live Supabase/browser deployment test was not performed in this build environment.
