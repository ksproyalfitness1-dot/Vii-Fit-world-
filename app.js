(() => {
  'use strict';
  const cfg = window.VII_CONFIG || {};
  const ready = !!(window.supabase && cfg.SUPABASE_URL && cfg.SUPABASE_ANON_KEY && !cfg.SUPABASE_URL.includes('YOUR_') && !cfg.SUPABASE_ANON_KEY.includes('YOUR_'));
  const db = ready ? window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY) : null;
  const $ = (id) => document.getElementById(id);
  let mode = 'login', sessionUser = null, currentRole = 'client';
  const say = (msg) => { const el = $('toast'); el.textContent = msg; el.classList.add('show'); setTimeout(() => el.classList.remove('show'), 3000); };
  const message = (msg, bad=false) => { $('auth-message').textContent = msg; $('auth-message').style.color = bad ? '#ff9b9b' : 'var(--cyan)'; };
  function modal(open=true){ $('auth-modal').classList.toggle('hidden', !open); if(open) $('email').focus(); }
  function setMode(next){ mode=next; document.querySelectorAll('.tab').forEach(b=>b.classList.toggle('active',b.dataset.mode===mode)); $('full-name').parentElement.classList.toggle('hidden',mode==='login'); $('role-wrap').classList.toggle('hidden',mode==='login'); $('auth-title').textContent=mode==='login'?'Log in to your workspace':'Create your VII account'; $('auth-subtitle').textContent=mode==='login'?'Use your email and password to continue.':'Start with a permanent VII member identity.'; $('auth-submit').textContent=mode==='login'?'Log in securely':'Create account'; $('password').autocomplete=mode==='login'?'current-password':'new-password'; message(''); }
  function esc(s=''){return String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
  async function getRole(user){
    // V3 role is read from the protected role table; public signup never grants admin.
    const {data,error}=await db.from('vii3_user_roles').select('role').eq('user_id',user.id).maybeSingle();
    if(error){console.warn('Role lookup:',error.message);return 'client';}
    const r=String(data?.role||'client').toLowerCase(); return ['admin','trainer','client'].includes(r)?r:'client';
  }
  async function showWorkspace(user){
    sessionUser=user; currentRole=await getRole(user); $('auth-modal').classList.add('hidden'); document.querySelector('main').classList.add('hidden'); document.querySelector('.topbar').classList.add('hidden'); $('workspace').classList.remove('hidden');
    $('workspace-role').textContent=currentRole.toUpperCase(); $('user-name').textContent=user.user_metadata?.full_name||user.email?.split('@')[0]||'VII Member'; $('user-email').textContent=user.email||''; $('user-avatar').textContent=($('user-name').textContent[0]||'V').toUpperCase();
    document.querySelectorAll('.trainer-only').forEach(x=>x.classList.toggle('hidden',currentRole!=='trainer')); document.querySelectorAll('.admin-only').forEach(x=>x.classList.toggle('hidden',currentRole!=='admin'));
    $('workspace-eyebrow').textContent=currentRole==='admin'?'GLOBAL ADMINISTRATION':currentRole==='trainer'?'TRAINER PROFESSIONAL SPACE':'VII MEMBER SPACE';
    await showPanel('overview');
  }
  const panels={overview:['Your overview','Your VII journey starts here.'],identity:['My VII identity','Your permanent profile and account details.'],connections:['Connections','Build trusted client and trainer relationships.'],progress:['Progress & BMI','Your measurements and progress belong to you.'],challenge:['90-Day Challenge','Build consistency through daily action.'],application:['Trainer application','Submit your professional application for admin review.'],verification:['Verification queue','Review trainer applications as VII administration.']};
  async function showPanel(key){
    if(!panels[key])key='overview'; document.querySelectorAll('.side-link').forEach(b=>b.classList.toggle('active',b.dataset.panel===key)); $('panel-title').textContent=panels[key][0]; $('panel-description').textContent=panels[key][1];
    const box=$('panel-content');
    if(key==='overview'){
      box.innerHTML=`<article class="workspace-card"><div class="big">VII</div><h3>Your professional network</h3><p>One identity for trusted connections, progress and opportunity.</p></article><article class="workspace-card"><h3>Account status</h3><p>Signed in as <b>${esc(currentRole.toUpperCase())}</b>.</p><p class="muted">Your permissions are controlled by your VII account role.</p></article><article class="workspace-card"><h3>Privacy first</h3><p>Client progress and personal measurements must remain private unless the client grants the required consent.</p></article><article class="workspace-card"><h3>What's next</h3><p>Complete your profile and use the workspace tools as they become enabled for your account.</p></article>`;
    } else if(key==='identity'){
      box.innerHTML=`<article class="workspace-card"><h3>VII account identity</h3><p><b>${esc(sessionUser.user_metadata?.full_name||'VII Member')}</b></p><p>${esc(sessionUser.email||'')}</p><p>Account role: ${esc(currentRole)}</p><p class="muted">A public VII professional ID is assigned through the approved trainer-verification process.</p></article>`;
    } else if(key==='connections'){
      box.innerHTML=`<article class="workspace-card"><h3>Connections</h3><p>Trainer-client connections are created through the VII connection workflow. A trainer relationship is active only after the trainer accepts.</p></article>`;
    } else if(key==='progress'){
      box.innerHTML=`<article class="workspace-card"><h3>Progress &amp; BMI</h3><p>Personal measurements and progress records are private. Share progress with a connected trainer only after granting consent.</p></article>`;
    } else if(key==='challenge'){
      box.innerHTML=`<article class="workspace-card"><h3>90-Day Transformation</h3><p>Build consistency with daily workout, nutrition, water and sleep check-ins. Challenge tracking is being connected to the V3 challenge data layer.</p></article>`;
    } else if(key==='application'){
      box.innerHTML=`<article class="workspace-card"><h3>Trainer application</h3><p>Trainer verification is admin-reviewed. Do not upload public certificate links; certificates must remain private.</p><p class="muted">Application submission will be enabled after the V3 application form and its exact audited columns are connected.</p></article>`;
    } else if(key==='verification'){
      box.innerHTML=`<article class="workspace-card"><h3>Admin verification</h3><p>Trainer approval is a privileged action. Use the protected V3 review workflow; public sign-up cannot grant administrator access.</p><p class="muted">The review queue will be enabled after the application schema and review RPC are verified together.</p></article>`;
    }
  }
  async function loadDirectory(){
    const target=$('directory'); if(!db){target.innerHTML='<div class="empty-state">Add your existing Supabase URL and publishable key in <b>config.js</b> to connect the VII directory.</div>';return;}
    target.innerHTML='<div class="empty-state">Loading verified professionals…</div>';
    // Only public/verified records are queried. Never request certificate or private fields.
    const {data,error}=await db.from('vii3_trainer_profiles').select('vii_id,full_name,city,country,specialisations,public_bio,profile_photo,is_public,verification_status').eq('is_public',true).eq('verification_status','verified').limit(12);
    if(error){target.innerHTML='<div class="empty-state">The public directory is not available yet. Confirm the V3 public trainer view/table and column names before enabling it.</div>';console.warn('Directory query:',error.message);return;}
    if(!data?.length){target.innerHTML='<div class="empty-state">No verified public trainers are listed yet. Check back as the VII network grows.</div>';return;}
    target.innerHTML=data.map(t=>`<article class="trainer-card">${t.profile_photo?`<img src="${esc(t.profile_photo)}" alt="${esc(t.full_name||'Trainer')}" style="width:76px;height:76px;border-radius:18px;object-fit:cover">`:''}<div class="eyebrow">✓ VII VERIFIED</div><h3>${esc(t.full_name||'Verified professional')}</h3><p>${esc([t.city,t.country].filter(Boolean).join(', '))}</p><p>${esc(Array.isArray(t.specialisations)?t.specialisations.join(' · '):t.specialisations||'Fitness professional')}</p><small>${esc(t.vii_id||'VII Professional')}</small></article>`).join('');
  }
  $('open-login').onclick=()=>{setMode('login');modal();}; $('open-signup').onclick=()=>{setMode('signup');modal();}; $('hero-join').onclick=$('band-join').onclick=()=>{setMode('signup');modal();}; $('close-modal').onclick=()=>modal(false); $('auth-modal').addEventListener('click',e=>{if(e.target===$('auth-modal'))modal(false);}); document.querySelectorAll('.tab').forEach(b=>b.onclick=()=>setMode(b.dataset.mode)); $('directory-refresh').onclick=loadDirectory;
  $('auth-form').addEventListener('submit',async e=>{e.preventDefault(); if(!db){message('First configure config.js with your existing Supabase project URL and publishable key.',true);return;} const email=$('email').value.trim(),password=$('password').value; $('auth-submit').disabled=true; message('Connecting securely…');
    try{let result;if(mode==='login'){result=await db.auth.signInWithPassword({email,password});}else{const full_name=$('full-name').value.trim();if(!full_name){message('Please enter your full name.',true);return;} result=await db.auth.signUp({email,password,options:{data:{full_name}}});}
      if(result.error)throw result.error; if(mode==='signup'&&!result.data.session){message('Account created. Check your email to confirm, then log in.');return;} const user=result.data.user;if(!user)throw new Error('No user returned.'); if(mode==='signup'){const role=$('signup-role').value; if(role==='trainer'){message('Account created. Trainer application is a separate admin-reviewed step.');} } await showWorkspace(user);
    }catch(err){message(err.message||'Unable to complete sign-in.',true);}finally{$('auth-submit').disabled=false;}
  });
  $('logout').onclick=async()=>{if(db)await db.auth.signOut();sessionUser=null;$('workspace').classList.add('hidden');document.querySelector('main').classList.remove('hidden');document.querySelector('.topbar').classList.remove('hidden');say('You have signed out.');};
  document.querySelectorAll('.side-link').forEach(b=>b.onclick=()=>showPanel(b.dataset.panel)); $('year').textContent=new Date().getFullYear(); loadDirectory();
  if(db)db.auth.getSession().then(({data})=>{if(data.session?.user)showWorkspace(data.session.user);});
})();
