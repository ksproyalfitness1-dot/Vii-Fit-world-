# VII Official Workspace System — Release Notes

## Purpose
This release is a product-level visual consistency and workspace presentation pass, not a colour-only update. It establishes one official interface system for Client, Trainer and Admin workspaces while retaining each role's existing navigation, sections, data queries and actions.

## What is included
- A unified workspace shell with clearer hierarchy, consistent spacing, glass surfaces, borders, shadows and responsive navigation.
- Role-aware accents: Client teal, Trainer violet, Admin emerald, with restrained red and champagne details shared across the product.
- Consistent styling for metric cards, charts, tables, forms, status tags, empty states, notices and action buttons.
- Trainer command-centre components brought into the same glass system without replacing their existing content or actions.
- Public homepage hero uses a locally bundled global gym-tech background; no women/people hero photo is used.
- Reduced-motion support and mobile layouts for workspace navigation, metrics and tables.

## Preserved
- `app.js`, `config.js`, Supabase schema and existing SQL files are unchanged by this visual pass.
- Existing Supabase URL/key configuration file is preserved as-is. Never publish a real secret key in a public repository; Supabase anon/publishable keys should be protected by RLS.
- Existing authentication, role routing, role menus, data reads/writes, storage calls, RPC calls and trainer/client/admin section handlers remain intact.
- Existing trainer profile photos and real profile data remain intact; the new styling changes only card framing and accents.
- No database migration is required for this release.

## Important verification boundary
Static checks can validate file integrity and JavaScript syntax, but live behaviour depends on the connected Supabase project, its current RLS policies, storage buckets, RPC functions and test accounts. Test all three roles in the deployed environment before announcing production readiness. No fabricated trainer metrics or sample identities have been added.

## Deployment
Upload the complete ZIP contents to the existing GitHub repository, preserving `config.js` and all current deployment settings. Do not run SQL for this visual release. After deployment, sign in with one test Client, Trainer and Admin account and verify their own role-specific sections and actions.
