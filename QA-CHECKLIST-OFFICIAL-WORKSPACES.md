# VII Official Workspace QA Checklist

## Static release checks
- [x] Existing `app.js` preserved byte-for-byte.
- [x] Existing `config.js` preserved byte-for-byte.
- [x] Existing `supabase-schema.sql` and additive SQL files preserved byte-for-byte.
- [x] Existing workspace menus and section dispatcher preserved.
- [x] New official workspace stylesheet is loaded after prior visual layers.
- [x] Generated global gym-tech hero asset is bundled locally.
- [x] No SQL migration added or required.
- [ ] Live Client login and all Client section data/actions tested against Supabase.
- [ ] Live Trainer login, verification state and all Trainer section data/actions tested.
- [ ] Live Admin login, review RPCs and governance actions tested.
- [ ] Profile photo upload and public trainer directory tested in deployment.
- [ ] Mobile layout checked on real devices and browser sizes.

## Manual role-by-role checks
1. Client: overview, profile/photo, membership, trainer directory, connections, BMI, challenge, progress, plans, messages, reviews.
2. Trainer: command centre, VII identity, profile, verification status, client relationships, sessions, plans, portfolio, services/packages, messages, reviews.
3. Admin: platform overview, application review, trainer publication/suspension, members, memberships and platform activity.

Do not treat unchecked live items as completed. This release makes no claim that the external Supabase environment has been exercised.
