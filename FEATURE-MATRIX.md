# VII feature matrix

Status describes what the source package implements. It is not a claim that the live Supabase project has passed end-to-end QA.

| Area | Included in this release | Backend dependency / boundary |
|---|---|---|
| Public VII | Global identity homepage, verified trainer directory, 90-day entry point, About, Privacy Policy, Terms | Uses public/verified trainer RLS |
| Authentication | Email/password login, signup, password reset, session restore, logout | Existing Supabase Auth |
| Role routing | Client, applicant, approved trainer and admin workspaces | `vii3_user_roles`; trainer approval RPC |
| Client identity | Permanent client ID, contact, DOB, gender, location, height, weight, goal, activity, diet preference, allergies, timezone | Extended `vii3_profiles` columns |
| Trainer application | Application, qualification details, private certificate upload, status/notes | `vii3_trainer_applications`, private Storage bucket |
| Admin verification | Pending queue, approve/reject/request changes, signed private certificate view, audit entry | `vii3_review_trainer_application` RPC and Storage RLS |
| Trainer identity | VII ID, verified status, portrait upload, specialisations, experience, workplace, bio, modes, public visibility | Extended `vii3_trainer_profiles` |
| Career history | Timeline and milestone creation | `vii3_career_history` |
| Discovery | Name/specialisation, country/city, mode, experience, public service price, review score and next slot | Public trainer/service/review/slot policies; postal radius not included |
| Connections | Multiple trainer relationships, requests and trainer accept/decline | `vii3_connections` |
| Consent | Measurements/BMI, progress photos, workout logs and nutrition logs permissions | `vii3_progress_consents` and consent-aware RLS/Storage |
| BMI target sheet | BMI history, adult screening note, target weight/date/notes | `vii3_bmi_assessments` plus target columns |
| Progress | Measurements, steps, water, sleep, workout flag, notes, private progress photo | `vii3_progress_entries`, private progress photo bucket |
| Nutrition | Food tracker, meal categories, serving scaling, macro totals, history and explicit estimate/source label | Additive `vii_next_food_catalog` and `vii_next_food_logs`; licensed provider not connected |
| 90-day challenge | Start, daily check-in, rest-day logging, streak stats, consistency badges | Extended challenge tables and RPCs |
| Leaderboard | Opt-in monthly global consistency ranking; habit activity only, no body metrics | Additive `vii_next_leaderboard_optins` and `vii_next_consistency_leaderboard`; additional scopes/periods remain future work |
| Availability | Trainer availability slots with explicit timezone, date/time validation and online/in-person/hybrid mode | Additive `vii_next_availability_slots`; advanced DST overlap/radius ranking not included |
| Booking | Client books an available slot; trainer marks completed | `vii3_book_slot` RPC; requires accepted connection |
| Coaching plans | Trainer creates draft diet/workout/combined plans and adds meal/session items with macros | `vii3_diet_plans`, `vii3_diet_plan_items`, version snapshots |
| Portfolio | Private/public milestones and transformation items; public requires consent flag | `vii3_portfolio_items` |
| Reviews | Client review after completed booking, one review per booking, trainer reply history | `vii3_reviews`, `vii3_review_replies` |
| Messaging | Private messages within accepted connections | `vii3_messages` |
| Analytics | Actual connections, bookings, completed sessions, reviews, career and portfolio counts | No fabricated revenue/retention/conversion |
| Admin | Members, trainer verification, directory and audit history | Admin role and RLS |
| Payments | Deferred | No payment gateway in this release |

## Further work before claiming full feature parity

1. Connect a licensed/reliable global + Indian nutrition provider and validate serving conversions before enabling food search or auto-generated meal combinations.
2. Add postal code, locality, radius, home-visit and service-area data, plus server-side online timezone-overlap search.
3. Add a richer client-facing consent-aware coaching detail view and full trainer-client identity display without exposing private profile fields.
4. Add advanced reports, exports, review period filters verified by browser QA, and full mobile accessibility testing.
5. Run the live SQL/RLS/Storage/authentication test plan in `QA-CHECKLIST.md`.


## Added in the final staging extension

- Structured client fitness assessment with optional trainer-access consent.
- Food tracker with serving-scaled calories/macros, source status and custom-estimate labels.
- Versioned trainer diet-plan authoring and published-only client visibility.
- Trainer availability slots with explicit timezone and device-local client display.
- Client/trainer reports based on stored activity records.
- Opt-in consistency leaderboard that does not rank body size or weight.

## Remaining release gates

- Frontend adapter still targets `vii_next_*`; the later `vii3_*` schema needs an audited compatibility adapter before using a `vii3`-only database.
- Licensed nutrition provider, API credentials, attribution and validated serving conversions are not connected.
- Postal-radius/distance search and advanced DST overlap matching are not complete.
- Completed-booking-only review enforcement, advanced report exports and full cross-device/browser QA remain to be completed.
- Live Supabase RLS/Storage/Auth workflows have not been tested from this build environment.
