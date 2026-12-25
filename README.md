<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>VII — Verified Fitness Identity</title>
  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <style>
    :root {
      --bg: #0b0e14; --card: #141923; --card-hover: #1a212f; --border: #252f42;
      --text: #f3f6fc; --muted: #9aa6be; --accent: #22c55e; --accent-soft: rgba(34,197,94,0.14);
      --blue: #3b82f6; --gold: #f59e0b;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
    body { background: var(--bg); color: var(--text); min-height: 100vh; padding-bottom: 60px; }
    header { border-bottom: 1px solid var(--border); background: rgba(11,14,20,0.92); position: sticky; top: 0; z-index: 10; backdrop-filter: blur(10px); }
    .nav { max-width: 1080px; margin: 0 auto; padding: 14px 20px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; }
    .brand { display: flex; align-items: center; gap: 10px; font-weight: 800; font-size: 20px; cursor: pointer; }
    .brand-badge { background: var(--accent); color: #052e16; padding: 4px 9px; border-radius: 8px; font-size: 14px; font-weight: 900; }
    .tagline { font-size: 12px; color: var(--muted); font-weight: 500; }
    .nav-actions { display: flex; gap: 8px; }
    .container { max-width: 1080px; margin: 0 auto; padding: 28px 20px; }
    .hero { text-align: center; margin-bottom: 24px; }
    .hero h1 { font-size: 32px; margin-bottom: 8px; }
    .hero p { color: var(--muted); font-size: 15px; max-width: 580px; margin: 0 auto 20px; }
    .search-box { max-width: 620px; margin: 0 auto; display: flex; gap: 10px; background: var(--card); border: 1px solid var(--border); padding: 8px; border-radius: 14px; }
    .search-box input { flex: 1; background: transparent; border: none; color: var(--text); font-size: 15px; padding: 8px 12px; outline: none; }
    .btn { background: var(--accent); color: #052e16; border: none; font-weight: 700; padding: 10px 18px; border-radius: 10px; cursor: pointer; font-size: 14px; }
    .btn:hover { filter: brightness(1.08); }
    .btn-outline { background: transparent; color: var(--text); border: 1px solid var(--border); padding: 8px 14px; border-radius: 10px; cursor: pointer; font-size: 13px; }
    .btn-outline:hover { background: var(--card-hover); }
    .btn-active { border-color: var(--accent); color: var(--accent); background: var(--accent-soft); }
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 16px; margin-top: 24px; }
    .card, .section-card { background: var(--card); border: 1px solid var(--border); border-radius: 16px; padding: 20px; margin-bottom: 16px; }
    .card { margin-bottom: 0; cursor: pointer; transition: 0.15s; }
    .card:hover { border-color: var(--accent); background: var(--card-hover); transform: translateY(-2px); }
    .row { display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; }
    .avatar { width: 48px; height: 48px; border-radius: 12px; background: linear-gradient(135deg, #22c55e, #3b82f6); display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 18px; color: #fff; }
    .badge { display: inline-block; font-size: 11px; font-weight: 700; padding: 3px 8px; border-radius: 999px; background: var(--accent-soft); color: var(--accent); }
    .vii-id { font-family: monospace; font-size: 13px; color: var(--muted); }
    .stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; margin: 16px 0; padding: 12px; background: var(--bg); border-radius: 12px; text-align: center; }
    .stat-num { font-size: 17px; font-weight: 800; }
    .stat-lbl { font-size: 11px; color: var(--muted); margin-top: 2px; }
    .status-pill { display: inline-block; font-size: 12px; padding: 4px 10px; border-radius: 999px; margin-bottom: 14px; background: var(--accent-soft); color: var(--accent); }
    .field { margin-bottom: 12px; }
    .field label { display: block; font-size: 12px; color: var(--muted); margin-bottom: 6px; }
    .field input, .field select, .field textarea { width: 100%; padding: 10px 12px; border-radius: 10px; border: 1px solid var(--border); background: var(--bg); color: var(--text); font-size: 14px; }
    .pkg { display: flex; justify-content: space-between; align-items: center; padding: 14px; border: 1px solid var(--border); border-radius: 12px; margin-bottom: 10px; }
  </style>
</head>
<body>
  <header>
    <div class="nav">
      <div class="brand" onclick="showTab('search')">
        <span class="brand-badge">VII</span>
        <span>VII</span>
        <span class="tagline">• Verified Fitness Identity</span>
      </div>
      <div class="nav-actions">
        <button class="btn-outline btn-active" id="tabSearch" onclick="showTab('search')">Find a Trainer</button>
        <button class="btn-outline" id="tabDashboard" onclick="showTab('dashboard')">Trainer Dashboard</button>
      </div>
    </div>
  </header>

  <main class="container" id="app"></main>

  <script>
    const SUPABASE_URL = "https://htfgqzngcwieaudnsbyn.supabase.co";
    const SUPABASE_ANON_KEY = "sb_publishable_eBdUkTZ5H6yuHtRBcec-vA_SITVIfaw";

    const db = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
    const app = document.getElementById("app");

    function showTab(tab) {
      document.getElementById("tabSearch").classList.toggle("btn-active", tab === "search");
      document.getElementById("tabDashboard").classList.toggle("btn-active", tab === "dashboard");
      if (tab === "search") renderSearch();
      else renderDashboard();
    }

    async function renderSearch(query = "") {
      app.innerHTML = `
        <div class="hero">
          <div class="status-pill">● Connected to Live Supabase Database</div>
          <h1>Check a Trainer Before You Join</h1>
          <p>Search verified personal trainers by <b>Name</b>, <b>Mobile Number</b>, or <b>VII ID</b>.</p>
          <div class="search-box">
            <input id="searchInput" type="text" value="${query}" placeholder="Try: VII-1001, Arjun, or 9876543210" onkeydown="if(event.key==='Enter') runSearch()" />
            <button class="btn" onclick="runSearch()">Search</button>
          </div>
        </div>
        <div class="grid" id="resultsGrid"><p style="color:var(--muted); grid-column:1/-1; text-align:center;">Loading trainers...</p></div>
      `;

      const { data, error } = await db.rpc("search_trainers", { search_term: query.trim() });
      const grid = document.getElementById("resultsGrid");

      if (error) {
        grid.innerHTML = `<p style="color:#f87171; grid-column:1/-1; text-align:center;">Error: ${error.message
