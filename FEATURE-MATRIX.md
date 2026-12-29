# VII feature matrix — current staging source

This matrix describes the shipped frontend and its required database support. A feature is not considered live-verified until it passes the staging acceptance checklist with real accounts.

| Area | Current workflow | Backend / boundary |
|---|---|---|
| Public platform | Home, directory, About, Privacy, Terms; six trainer cards requested on home | `vii_next_trainer_profiles`, career, portfolio and service tables; anon read only for verified/public content |
| Authentication | Signup, login, reset password, session restore, logout | Existing Supabase Auth and signup triggers retained |
| Role routing | Client, trainer and admin workspaces | `vii_next_profiles.role`; legacy trainer link repaired through `public.users.auth_user_id` |
| Trainer verification | Apply/update, upload private certificate, admin review and permanent VII ID | `vii_next_trainer_applications`; `vii_next_approve_trainer_application` maps legacy user UUID to Auth UUID |
| Trainer identity | Biography, qualifications, experience, specialisations, workplace, portrait, public visibility/status | `vii_next_trainer_profiles`; server-side guard prevents self-verification/ID changes |
| Trainer discovery | Search verified public trainers, career history, public portfolio and services | Public-read RLS on verified/public records |
| Connections | Client request; trainer accept/decline; participant profile cards after acceptance | `vii_next_connections`; request requires verified/public trainer |
| Client profile | Permanent VII-C member ID, personal details and public avatar upload | `vii_next_profiles.client_id`; existing `vii3_client_number_seq` and `vii-next-public` storage bucket |
| Client baseline | Goals, activity, diet preference, allergies, restrictions, schedule and optional trainer consent; append-only history | Additive `vii_next_client_assessments`; trainer access requires latest consent + accepted verified connection |
| BMI & target sheet | BMI screening, history, target reference and printable PDF | `vii_next_bmi_assessments`; trainer review RPC and protected review fields |
| 90-day challenge | Start journey, daily habit logs, weekly badges/story, private progress photo | `vii_next_challenge_entries`, `vii_next_challenge_logs`, private progress bucket |
| Progress | Weight/steps/calories/water/sleep/workout history and chart | `vii_next_progress`; accepted trainer visibility through RLS |
| Food tracker | Custom meal entries, serving-scaled calories/macros, source labels and history | Additive `vii_next_food_catalog` and `vii_next_food_logs`; catalog intentionally starts empty |
| Diet plans | Trainer drafts/publishes versioned plans for accepted clients; client sees published plans | Additive `vii_next_diet_plan_versions`; version number and published timestamp handled server-side |
| Availability | Trainer publishes, closes/reopens or deletes future time slots; clients discover open verified slots in local timezone | Additive `vii_next_availability_slots`; no automated booking in this build |
| Coaching plans | Trainer shares workout/nutrition guidance with accepted clients | Existing `vii_next_plans` |
| Sessions | Trainer records scheduled/completed/cancelled/missed sessions | Existing `vii_next_sessions` |
| Portfolio | Trainer creates/edits/deletes private or public highlights | Existing `vii_next_portfolio_items`; public only for verified/public trainers |
| Services | Trainer creates/edits/pauses/deletes service packages | Existing `vii_next_service_offerings`; payment collection deferred |
| Messaging | Text-only conversations between accepted participants | Existing `vii_next_messages`; attachments not enabled |
| Reviews | Client reviews an accepted trainer; trainer sees feedback | Existing `vii_next_reviews`; no public moderation/rating aggregate in this release |
| Reports | Activity-based client/trainer summaries and charts | Existing progress, challenge, food, session, plan and review records |
| Leaderboard | Optional monthly global consistency score; display name optional; no body metrics | Additive `vii_next_leaderboard_optins` and `vii_next_consistency_leaderboard` RPC |
| Membership | Admin records plan/status/expiry; client can view own membership | Existing `vii_next_memberships`; no payment gateway |
| Admin | Verification queue, trainer status/public controls, member list, memberships, activity | Existing admin RPCs/RLS plus additive trainer approval correction |

## Deferred by design

- Payment gateway and automated membership billing.
- Automated booking, calendar conflict resolution and advanced DST overlap matching.
- Licensed nutrition provider/API and verified food catalog population.
- Message attachments, public review moderation and review reply workflow.
- Full browser/device/accessibility regression and live Supabase acceptance testing.
