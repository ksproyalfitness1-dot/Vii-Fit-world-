# VII staging acceptance checklist

Run this against the Vercel Preview with separate test accounts. Do not use real client health records or certificates during QA.

## 1. Database and deployment

- [ ] Additive SQL completes without errors in staging.
- [ ] Confirm all six new tables exist: `vii_next_client_assessments`, `vii_next_food_catalog`, `vii_next_food_logs`, `vii_next_diet_plan_versions`, `vii_next_availability_slots`, `vii_next_leaderboard_optins`.
- [ ] Confirm RLS is enabled on all six tables.
- [ ] Confirm `vii_next_consistency_leaderboard` exists.
- [ ] Confirm `vii_next_profiles.client_id` exists and is unique; confirm the existing client/trainer sequences were not reset.
- [ ] Confirm no existing user, trainer, application, sequence, bucket or auth-trigger data was removed.
- [ ] Confirm Vercel Preview uses the existing Supabase project and no service-role key is exposed in browser assets.

## 2. Client account

- [ ] Sign up and log in as a client; refresh the page and confirm session restore.
- [ ] Confirm client workspace opens (not trainer/admin workspace).
- [ ] Confirm a permanent VII-C member ID is displayed and remains unchanged after profile edits; a trainer account must not display a client ID.
- [ ] Update name, phone, location and profile photo; sign out/in and confirm photo persists.
- [ ] Save a baseline assessment with consent off; confirm it appears to the client only.
- [ ] Save a new assessment with trainer access consent on; confirm latest assessment is shown to an accepted trainer only.
- [ ] Save a new assessment with consent off; confirm trainer access is revoked for assessment/food details.
- [ ] Save BMI assessment and target details; confirm history and printable target sheet.
- [ ] Start 90-day challenge; add a workout/rest-day log; upload a private progress photo; confirm it persists.
- [ ] Add progress measurement and confirm chart/history.
- [ ] Add custom food log; confirm calories/macros and source label are shown as user estimates.
- [ ] Confirm client sees only published diet plans from an accepted trainer.
- [ ] Confirm client sees open availability slots only.
- [ ] Confirm client can submit a review only for an accepted trainer.

## 3. Trainer account

- [ ] Sign up as trainer; confirm trainer workspace opens.
- [ ] Upload profile photo before applying; confirm photo persists.
- [ ] Submit trainer application and upload a test certificate; confirm private upload succeeds.
- [ ] Update a pending/changes-requested application; confirm update succeeds.
- [ ] After a rejected application, submit a new application; confirm a new row is created.
- [ ] Confirm a trainer cannot directly change application status, role, VII ID, verification status or public visibility.
- [ ] Create career history, portfolio items and service offers; edit/delete/pause each available item.
- [ ] Create availability in the future; invalid timezone and end-before-start must be rejected.
- [ ] Close/reopen/delete an availability slot; confirm client view reflects status.
- [ ] Create workout plan/session for an accepted client; confirm it appears to that client.
- [ ] Create a diet plan as draft; confirm client cannot see it. Publish it; confirm client can see it.
- [ ] Confirm trainer can see connected client progress only after connection acceptance.
- [ ] Confirm baseline and food details are hidden unless the client's latest assessment grants consent.
- [ ] Review a connected client's BMI; confirm client cannot forge trainer review fields.
- [ ] Send/receive messages and view client feedback.

## 4. Admin account

- [ ] Log in as admin; confirm admin workspace opens.
- [ ] Review pending applications and open a test certificate.
- [ ] Request changes; confirm trainer can update application.
- [ ] Reject; confirm trainer can submit a new application.
- [ ] Approve; confirm Auth UUID mapping is used, VII ID is assigned once, profile becomes verified/public and photo carries over.
- [ ] Confirm admin can suspend/restore trainer status and control public visibility through admin actions.
- [ ] Confirm member and membership records load.

## 5. Cross-account privacy checks

- [ ] A client cannot read another client's profile, BMI, assessment, food logs, progress or photos.
- [ ] A trainer cannot read a client before the connection is accepted.
- [ ] A trainer cannot read baseline/food details when latest consent is off.
- [ ] A trainer cannot self-verify or change a protected VII ID.
- [ ] A client cannot approve their own trainer application or change their role to trainer/admin.
- [ ] A non-admin cannot change another user's role or trainer verification status.
- [ ] An unconnected client cannot message/review/create plans for a trainer.

## 6. Responsive and browser checks

- [ ] Test public homepage and directory at desktop, tablet and mobile widths.
- [ ] Confirm trainer photos are not cropped awkwardly and cards do not overflow horizontally.
- [ ] Test all navigation items, forms, dialogs, toast/error states and file inputs.
- [ ] Test Chrome and one additional browser/device.
- [ ] Confirm Privacy Policy and Terms pages open from footer links.

## Known boundaries

Payments, automated booking, nutrition-provider autocomplete/verified catalog data, message attachments and public review moderation are intentionally not included in this release.
