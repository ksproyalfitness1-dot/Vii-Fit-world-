VII STAGING — VISUAL UPGRADE PACK
=================================
This is a safe visual enhancement pack, not a replacement for your full VII repository.
It does not change Supabase, authentication, RLS, database tables, or production.

FILES
-----
vii-visual-upgrade.css  Premium dark navy/cyan visual system, compact trainer cards,
                        larger portrait treatment, stat tiles, responsive layout.
vii-visual-upgrade.js   Optional chart renderer. It only renders values supplied by
                        your existing authenticated data queries. It shows an empty
                        state when data is not supplied; it does not create fake data.

INSTALL ON VII STAGING ONLY
---------------------------
1. In the VII GitHub repository, switch to your staging branch (not main/production).
2. Upload both files to the repository root (or a /assets folder, then adjust paths).
3. In the staging index.html <head>, add:
   <link rel="stylesheet" href="/vii-visual-upgrade.css">
4. Before </body>, add:
   <script defer src="/vii-visual-upgrade.js"></script>
5. Commit to the staging branch and let its Vercel deployment run.

OPTIONAL MARKUP HOOKS
---------------------
Trainer image: add data-vii-trainer-photo to the existing <img>.
Trainer card: add data-vii-trainer-card to the existing card wrapper.
Stat tile: add data-vii-stat to the existing stat wrapper.
Chart container example:
<div data-vii-chart
     data-vii-title="Client weight trend"
     data-vii-subtitle="Last 30 days"
     data-vii-values='[{"label":"Week 1","value":82.4},{"label":"Week 2","value":81.8},{"label":"Week 3","value":81.2}]'></div>

IMPORTANT: The values above are only a markup example. Replace them with real values
from your existing Supabase query; do not publish sample/demo values as user metrics.
For production charts, pass data only after the signed-in user's access/RLS checks.

WHY THIS IS A PATCH, NOT A FULL REBUILD
---------------------------------------
The current repository source was not available as an uploaded ZIP in this chat, so
this pack intentionally avoids overwriting unknown existing files or breaking the
current login/dashboard code. To integrate the styles into exact VII components and
wire each chart to its actual table/query, the current staging source ZIP is required.
