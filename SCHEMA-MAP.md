# VII V3 schema map

## Existing foundation tables (already created; do not recreate)

- `vii3_profiles` — permanent member identity and account profile.
- `vii3_user_roles` — client/trainer/admin routing and privileges.
- `vii3_trainer_applications` — trainer application, credentials and review status.
- `vii3_trainer_profiles` — professional identity, verification and public visibility.
- `vii3_connections` — multiple trainer/client relationships and state history.
- `vii3_progress_consents` — client-controlled category permissions.
- `vii3_progress_entries` — measurements and daily progress.
- `vii3_bmi_assessments` — BMI assessment history.
- `vii3_availability_slots` — trainer schedule slots.
- `vii3_bookings` — confirmed/cancelled/completed sessions.
- `vii3_nutrition_foods` — provider food cache.
- `vii3_food_logs` — immutable food/serving/macros snapshot per log.
- `vii3_admin_audit_logs` — administrative audit events.

## Additions in `0002_vii3_extended_platform.sql`

- Additional client profile fields: DOB, optional gender, height, weight, activity, diet preference, allergies and timezone.
- Additional BMI target fields: target weight, target date and notes.
- Additional trainer identity fields: public name, profile photo, timezone and public-email preference.
- `vii3_career_history` — career timeline and professional milestones.
- `vii3_portfolio_items` — private/public portfolio and transformation items with consent confirmation.
- `vii3_service_offerings` — online/in-person/both service, price, currency, package and location.
- `vii3_diet_plans` — trainer-authored draft/published diet/workout/combined plans.
- `vii3_diet_plan_items` — meal/session items, serving and macro details.
- `vii3_diet_plan_versions` — immutable JSON snapshots of prior plan versions.
- `vii3_reviews` — one review per completed booking.
- `vii3_review_replies` — trainer reply history.
- `vii3_challenge_entries` and `vii3_challenge_daily_logs` — self-guided 90-day challenge and daily check-ins.
- `vii3_challenge_badges` — consistency badges.
- `vii3_messages` — private messaging within accepted connections.
- Additional `photo_storage_path` on progress entries and private progress photo Storage bucket.

## Existing RPCs used

- `vii3_is_admin()`
- `vii3_has_active_connection(uuid,uuid)`
- `vii3_has_progress_consent(uuid,uuid,text)`
- `vii3_review_trainer_application(uuid,text,text)`
- `vii3_book_slot(uuid,text)`

## New RPCs

- `vii3_get_my_challenge_stats()` — current/best streak and logged days.
- `vii3_get_leaderboard(text,text)` — opt-in consistency leaderboard for weekly/monthly/all-time and global/country/city scopes.

## Security notes

- The extended migration leaves RLS enabled on all new tables.
- Career and portfolio public reads are gated by a verified and public trainer profile; public portfolio items also require consent confirmation.
- Trainer plan access is restricted to accepted connections; clients see published plans only.
- Reviews are insertable only by the client on their own completed booking, and unique booking ID prevents duplicates.
- Private certificate and progress-photo storage is not public. Progress-photo signed reads require explicit active photo consent.
- Challenge daily logs combine workout and meal-note fields; trainer access requires both workout and nutrition consent to avoid exposing meal notes under workout-only consent.
- Trainer-owned updates cannot change their own VII ID or verification status. Admin review remains the trusted verification path.
