# VII — Integrated staging release notes

## Architecture

- Existing Supabase project configuration is preserved.
- The current frontend uses `vii_next_*` as its active application layer.
- The `vii3_*` and legacy tables are not deleted. The SQL package adds safe compatibility imports for trainer profiles/applications where user mappings can be resolved.
- Trainer applications retain the legacy `public.users.id` foreign key; approval maps it to the corresponding Auth UUID for the new trainer profile.

## Included

- Public global trainer directory and home preview with abstract global-network visuals (no generic gym stock imagery).
- Client, trainer and admin role workspaces.
- Trainer application, private certificate upload and admin approval.
- Verified trainer ID/profile, career history, portfolio and services.
- Client-trainer connection requests and accepted-connection workflows.
- Permanent VII-C member identity, client profile/photo, BMI target sheet, baseline assessment and explicit consent.
- 90-day challenge, progress history and private progress-photo uploads.
- Food logs, trainer diet-plan versions, availability, reports and opt-in leaderboard.
- Workout plans, sessions, text messaging, reviews and membership records.

## Safety and data handling

- No table reset, data truncation, sequence reset, Auth-trigger removal or RLS disabling.
- `public.users.phone_number` is made nullable so optional phone numbers do not collide on its unique index; existing phone values are retained.
- Private certificate/progress buckets remain private.
- Profile avatars continue to use the existing public avatar bucket.
- Trainer self-promotion and client-side application approval are blocked by server-side guards.
- A trainer sees baseline/food details only when the latest client assessment grants consent and the connection is accepted.

## Boundaries

- Payments remain deferred.
- Availability is discoverable but not bookable in this release.
- Nutrition catalog is empty until a verified provider/data source is configured; manual entries are marked estimates.
- Messaging is text-only; public review moderation is not included.
- The release is not production-certified until live client/trainer/admin acceptance tests pass.
