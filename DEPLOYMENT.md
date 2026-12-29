# VII staging deployment

## GitHub
- Use the existing VII repository and a dedicated staging branch.
- Upload the contents of this project ZIP at repository root (do not upload the ZIP itself).
- Preserve the existing `config.js` and all image/CSS assets.

## Vercel
- Deploy the staging branch as a Preview deployment.
- Do not change the production branch until all acceptance checks pass.
- Test on mobile and desktop using separate member, trainer and admin accounts.

## Supabase
- The frontend in this source uses the `vii_next_*` schema. The user's later V3 foundation uses `vii3_*`; these are separate schema families.
- Run the separate package's read-only preflight first.
- Apply the additive migration only if every required `vii_next_*` foundation object is present and reviewed. The migration includes a fail-closed prerequisite check.
- Never run a reset, drop, truncate, or replacement of existing Auth, profile, role, RLS or Storage data.
- Never place a service-role key in browser code.

## Release gates
- Verify signup, email confirmation, login, password reset, session restore and logout.
- Verify client/trainer/admin role routing and admin verification decisions.
- Verify accepted connection permissions and private progress-photo access.
- Verify assessment consent, food-log ownership, diet-plan publication visibility and availability ownership.
- Verify leaderboard opt-in and anonymous display behavior.
- Verify privacy/terms links, responsive layouts, keyboard access and no horizontal overflow.
- Complete provider licensing and serving-conversion setup before representing nutrition data as verified.
