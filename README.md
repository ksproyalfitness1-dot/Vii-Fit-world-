<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>VII — Verified Fitness Identity</title>
  <style>
    :root {
      --bg: #0b0e14;
      --card: #141923;
      --card-hover: #1a212f;
      --border: #252f42;
      --text: #f3f6fc;
      --muted: #9aa6be;
      --accent: #22c55e;
      --accent-soft: rgba(34, 197, 94, 0.14);
      --blue: #3b82f6;
      --gold: #f59e0b;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
    body { background: var(--bg); color: var(--text); min-height: 100vh; padding-bottom: 60px; }
    header {
      border-bottom: 1px solid var(--border);
      background: rgba(11, 14, 20, 0.9);
      position: sticky; top: 0; z-index: 10; backdrop-filter: blur(10px);
    }
    .nav {
      max-width: 1080px; margin: 0 auto; padding: 14px 20px;
      display: flex; align-items: center; justify-content: space-between;
    }
    .brand { display: flex; align-items: center; gap: 10px; font-weight: 800; font-size: 20px; letter-spacing: 1px; cursor: pointer; }
    .brand-badge {
      background: var(--accent); color: #052e16; padding: 4px 9px; border-radius: 8px;
      font-size: 14px; font-weight: 900;
    }
    .tagline { font-size: 12px; color: var(--muted); font-weight: 500; letter-spacing: 0; }
    .container { max-width: 1080px; margin: 0 auto; padding: 28px 20px; }
    .hero { text-align: center; margin-bottom: 28px; }
    .hero h1 { font-size: 32px; margin-bottom: 8px; }
    .hero p { color: var(--muted); font-size: 15px; max-width: 580px; margin: 0 auto 20px; }
    .search-box {
      max-width: 620px; margin: 0 auto; display: flex; gap: 10px;
      background: var(--card); border: 1px solid var(--border); padding: 8px; border-radius: 14px;
    }
    .search-box input {
      flex: 1; background: transparent; border: none; color: var(--text);
      font-size: 15px; padding: 8px 12px; outline: none;
    }
    .btn {
      background: var(--accent); color: #052e16; border: none; font-weight: 700;
      padding: 10px 18px; border-radius: 10px; cursor: pointer; font-size: 14px; transition: 0.15s;
    }
    .btn:hover { filter: brightness(1.08); }
    .btn-outline {
      background: transparent; color: var(--text); border: 1px solid var(--border);
      padding: 8px 14px; border-radius: 10px; cursor: pointer; font-size: 13px;
    }
    .btn-outline:hover { background: var(--card-hover); }
    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 16px; margin-top: 24px; }
    .card {
      background: var(--card); border: 1px solid var(--border); border-radius: 16px;
      padding: 20px; transition: 0.15s; cursor: pointer;
    }
    .card:hover { border-color: var(--accent); background: var(--card-hover); transform: translateY(-2px); }
    .row { display: flex; align-items: center; justify-content: space-between; gap: 10px; }
    .avatar {
      width: 48px; height: 48px; border-radius: 12px; background: linear-gradient(135deg, #22c55e, #3b82f6);
      display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 18px; color: #fff;
    }
    .badge {
      display: inline-block; font-size: 11px; font-weight: 700; padding: 3px 8px;
      border-radius: 999px; background: var(--accent-soft); color: var(--accent);
    }
    .badge-gold { background: rgba(245, 158, 11, 0.15); color: var(--gold); }
    .badge-blue { background: rgba(59, 130, 246, 0.15); color: var(--blue); }
    .vii-id { font-family: monospace; font-size: 13px; color: var(--muted); }
    .stats {
      display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px;
      margin: 16px 0; padding: 12px; background: var(--bg); border-radius: 12px; text-align: center;
    }
    .stat-num { font-size: 17px; font-weight: 800; }
    .stat-lbl { font-size: 11px; color: var(--muted); margin-top: 2px; }
    .tags { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 10px; }
    .tag { font-size: 11px; color: var(--muted); border: 1px solid var(--border); padding: 3px 8px; border-radius: 6px; }
    .section-card {
      background: var(--card); border: 1px solid var(--border); border-radius: 16px; padding: 20px; margin-bottom: 16px;
    }
    .section-title { font-size: 16px; font-weight: 700; margin-bottom: 12px; }
    .pkg {
      display: flex; justify-content: space-between; align-items: center;
      padding: 14px; border: 1px solid var(--border); border-radius: 12px; margin-bottom: 10px;
    }
    .price { font-size: 18px; font-weight: 800; color: var(--accent); }
    .transform-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 12px; }
    .transform-box { background: var(--bg); border: 1px solid var(--border); border-radius: 12px; padding: 14px; }
    .review { border-top: 1px solid var(--border); padding: 12px 0; }
    .review:first-of-type { border-top: none; padding-top: 0; }
    .modal-backdrop {
      position: fixed; inset: 0; background: rgba(0, 0, 0, 0.72);
      display: none; align-items: center; justify-content: center; padding: 20px; z-index: 50;
    }
    .modal {
      background: var(--card); border: 1px solid var(--border); border-radius: 16px;
      padding: 24px; max-width: 440px; width: 100%;
    }
    .field { margin-bottom: 12px; }
    .field label { display: block; font-size: 12px; color: var(--muted); margin-bottom: 6px; }
    .field input, .field select {
      width: 100%; padding: 10px 12px; border-radius: 10px; border: 1px solid var(--border);
      background: var(--bg); color: var(--text); font-size: 14px;
    }
  </style>
</head>
<body>
  <header>
    <div class="nav">
      <div class="brand" onclick="renderDirectory()">
        <span class="brand-badge">VII</span>
        <span>VII</span>
        <span class="tagline">• Verified Fitness Identity</span>
      </div>
      <button class="btn-outline" onclick="renderDirectory()">Browse All Trainers</button>
    </div>
  </header>

  <main class="container" id="app"></main>

  <!-- Enroll Modal -->
  <div class="modal-backdrop" id="enrollModal">
    <div class="modal">
      <div class="row" style="margin-bottom: 14px;">
        <h3 id="modalTitle">Enroll with Trainer</h3>
        <button class="btn-outline" onclick="closeModal()">✕</button>
      </div>
      <div class="field">
        <label>Your Name</label>
        <input type="text" id="clientName" placeholder="e.g., Rohan Kumar" />
      </div>
      <div class="field">
        <label>Mobile Number</label>
        <input type="tel" id="clientPhone" placeholder="e.g., 9876501234" />
      </div>
      <div class="field">
        <label>Selected Package</label>
        <select id="clientPkg"></select>
      </div>
      <button class="btn" style="width: 100%; margin-top: 6px;" onclick="submitEnrollment()">Send Enrollment Request</button>
      <p id="modalMsg" style="margin-top: 10px; font-size: 13px; color: var(--accent); display: none;"></p>
    </div>
  </div>

  <script>
    // Sample data mirroring your Supabase PostgreSQL schema
    const trainers = [
      {
        vii_id: "VII-1001",
        full_name: "Arjun Rao",
        phone_number: "9876543210",
        city: "Bengaluru",
        current_gym: "IronHouse Fitness",
        experience_years: 6,
        bio: "Certified strength and fat-loss coach with 6+ years of floor experience.",
        specializations: ["Fat Loss", "Strength", "Mobility"],
        is_id_verified: true,
        is_founding_trainer: true,
        total_clients: 1,
        total_sessions: 1,
        avg_rating: 5.0,
        total_reviews: 1,
        certifications: [
          { title: "ACE Certified Personal Trainer", issuing_body: "ACE", issue_year: 2020 }
        ],
        packages: [
          { title: "12-Week Transformation", mode: "in_person", duration_days: 90, total_sessions: 36, price_inr: 18000 },
          { title: "Monthly Online Coaching", mode: "online", duration_days: 30, total_sessions: null, price_inr: 5500 }
        ],
        transformations: [
          { goal_title: "-9 kg in 12 weeks", duration_weeks: 12, note: "Strength maintained, waist -4 inches (Client Approved)" }
        ],
        reviews: [
          { client: "Rahul Verma", rating: 5, comment: "Lost 9 kg in 12 weeks with clean form and constant check-ins." }
        ]
      },
      {
        vii_id: "VII-1002",
        full_name: "Priya Nair",
        phone_number: "9845011223",
        city: "Bengaluru",
        current_gym: "CoreLab Studio",
        experience_years: 5,
        bio: "Women's strength, postpartum recovery, and sustainable nutrition specialist.",
        specializations: ["Women's Fitness", "Postpartum", "Nutrition"],
        is_id_verified: true,
        is_founding_trainer: true,
        total_clients: 28,
        total_sessions: 412,
        avg_rating: 4.9,
        total_reviews: 19,
        certifications: [
          { title: "K11 Diploma in Personal Training", issuing_body: "K11", issue_year: 2021 }
        ],
        packages: [
          { title: "8-Week Strong Start", mode: "hybrid", duration_days: 56, total_sessions: 24, price_inr: 14000 }
        ],
        transformations: [
          { goal_title: "-6.5 kg & pain-free back", duration_weeks: 10, note: "Consistent 3x/week sessions (Client Approved)" }
        ],
        reviews: [
          { client: "Meera S.", rating: 5, comment: "Best decision I made. My energy and posture completely changed." }
        ]
      }
    ];

    let activeTrainer = null;
    const app = document.getElementById("app");

    function renderDirectory(query = "") {
      const q = query.trim().toLowerCase();
      const filtered = trainers.filter(t =>
        t.full_name.toLowerCase().includes(q) ||
        t.vii_id.toLowerCase().includes(q) ||
        t.phone_number.includes(q) ||
        t.city.toLowerCase().includes(q)
      );

      app.innerHTML = `
        <div class="hero">
          <h1>Check a Trainer Before You Join</h1>
          <p>Search verified personal trainers by <b>Name</b>, <b>Mobile Number</b>, or <b>VII ID</b> to view real transformations, certifications, pricing, and verified reviews.</p>
          <div class="search-box">
            <input id="searchInput" type="text" value="${query}" placeholder="Try: VII-1001, Arjun, or 9876543210" onkeydown="if(event.key==='Enter') doSearch()" />
            <button class="btn" onclick="doSearch()">Search</button>
          </div>
        </div>
        <div class="grid">
          ${filtered.length ? filtered.map(t => `
            <div class="card" onclick="renderProfile('${t.vii_id}')">
              <div class="row">
                <div style="display:flex; gap:12px; align-items:center;">
                  <div class="avatar">${t.full_name.split(" ").map(x=>x[0]).join("")# Vii-Fit-world-
