/* VII — role-based platform frontend. Supabase publishable key only. */
const SUPABASE_URL = "https://htfgqzngcwieaudnsbyn.supabase.co";
const SUPABASE_KEY = "sb_publishable_eBdUkTZ5H6yuHtRBcec-vA_SITVIfaw";
const db = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
});
const $ = id => document.getElementById(id);
let currentUser=null, profile=null, trainerProfile=null, ownApplication=null, clientCache=[], authMode="login", activeTab="overview", toastTimer=null, pendingEnrolmentTarget=null;
const today=new Date().toISOString().slice(0,10);
const role=()=>profile?.role||"unknown";
const isAdmin=()=>role()==="admin";
const isTrainer=()=>role()==="trainer" || profile?.account_type==="trainer" || !!trainerProfile || !!ownApplication;
const isVerifiedTrainer=()=>role()==="trainer" && trainerProfile?.verification_status==="verified";
const safeText=v=>String(v??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const parseList=v=>(v||"").split(",").map(x=>x.trim()).filter(Boolean);
const errText=e=>e?.message||"Something went wrong. Check Supabase permissions and try again.";
function toast(msg,error=false){const el=$("toast");el.textContent=msg;el.style.background=error?"#ffd0d0":"#d3ff7c";el.style.color="#10150a";el.classList.add("show");clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.classList.remove("show"),3600);}
function notice(id,msg,error=false){const el=$(id);if(!el)return;el.textContent=msg;el.classList.remove("hidden","error");if(error)el.classList.add("error");}
function setView(name){document.querySelectorAll(".view").forEach(v=>v.classList.remove("active"));$("view-"+name)?.classList.add("active");document.querySelectorAll(".nav-link").forEach(b=>b.classList.toggle("active",b.dataset.view===name));$("mainNav").classList.remove("open");window.scrollTo({top:0,behavior:"smooth"});if(name==="directory")loadDirectory();if(name==="workspace")openWorkspace();}
function openAuth(mode="login",type="client"){$("authModal").classList.remove("hidden");setAuthMode(mode);if($("authAccountType"))$("authAccountType").value=type;}
function closeAuth(){$("authModal").classList.add("hidden");}
function setAuthMode(mode){authMode=mode;document.querySelectorAll(".auth-tab").forEach(b=>b.classList.toggle("active",b.dataset.authmode===mode));$("authTitle").innerHTML=mode==="login"?'SIGN IN TO <em>VII.</em>':'JOIN THE <em>VII NETWORK.</em>';$ ("authSubtitle").textContent=mode==="login"?"Sign in to your private VII account.":"Create a client or trainer account. Admin accounts are created only by VII administration.";$("authNameWrap").classList.toggle("hidden",mode!=="signup");$("authTypeWrap").classList.toggle("hidden",mode!=="signup");$("authPassword").autocomplete=mode==="login"?"current-password":"new-password";$("authSubmit").textContent=mode==="login"?"Log in ↗":"Create account ↗";$("forgotPassword").classList.toggle("hidden",mode!=="login");$("authMessage").classList.add("hidden");}
function switchTab(tab){
  if(tab==="admin"&&!isAdmin()){toast("Admin permission required.",true);return;}
  if(["clients","sessions","programmes","enrolments","reviews"].includes(tab)&&!isVerifiedTrainer()){toast("Trainer access is required.",true);return;}
  if(["my-enrolments","client-reviews"].includes(tab)&&isTrainer()){toast("Open the trainer workspace instead.",true);return;}
  activeTab=tab;document.querySelectorAll(".side-link").forEach(b=>b.classList.toggle("active",b.dataset.tab===tab));document.querySelectorAll(".tab-content").forEach(v=>v.classList.toggle("active",v.id==="tab-"+tab));
  const jobs={clients:loadClients,sessions:loadSessions,reviews:loadReviews,admin:loadAdminDashboard,enrolments:loadTrainerEnrolments,"my-enrolments":loadMyEnrolments,"journey":loadClientJourney,"client-reviews":loadClientReviewPanel};jobs[tab]?.();
}
async function refreshSession(){
  const {data:{session},error}=await db.auth.getSession();if(error)throw error;currentUser=session?.user||null;
  $("loginOpen").classList.toggle("hidden",!!currentUser);$("signupOpen").classList.toggle("hidden",!!currentUser);$("userChip").classList.toggle("hidden",!currentUser);$("userChip").textContent=currentUser?.email||"";
  document.querySelectorAll(".admin-only,.trainer-only,.client-only").forEach(x=>x.classList.add("hidden"));
  if(!currentUser){profile=null;trainerProfile=null;ownApplication=null;return;}
  const [p,t,a]=await Promise.all([
    db.from("profiles").select("*").eq("id",currentUser.id).maybeSingle(),
    db.from("trainer_profiles").select("*").eq("user_id",currentUser.id).maybeSingle(),
    db.from("trainer_applications").select("*").eq("user_id",currentUser.id).order("submitted_at",{ascending:false}).limit(1).maybeSingle()
  ]);
  if(p.error)console.warn("Profile read:",p.error.message);if(t.error)console.warn("Trainer profile read:",t.error.message);if(a.error)console.warn("Application read:",a.error.message);
  profile=p.data||null;trainerProfile=t.data||null;ownApplication=a.data||null;
  // If the profile row is temporarily unreadable, ask the existing database
  // admin-check function. Never silently classify an unknown account as a client.
  if(!profile || !profile.role){
    const adminCheck=await db.rpc("is_vii_admin");
    if(!adminCheck.error && adminCheck.data===true){
      profile={...(profile||{}),id:currentUser.id,email:currentUser.email,role:"admin"};
    }
  }
  if(isAdmin())document.querySelectorAll(".admin-only").forEach(x=>x.classList.remove("hidden"));
  else if(isTrainer())document.querySelectorAll(".trainer-only").forEach(x=>x.classList.remove("hidden"));
  else document.querySelectorAll(".client-only").forEach(x=>x.classList.remove("hidden"));
}
async function openWorkspace(){if(!currentUser){openAuth("login");return;}await refreshSession();
  const admin=isAdmin(),trainer=isTrainer(),client=!admin&&!trainer&&role()==="client";
  if(!admin&&!trainer&&!client){
    toast("Your VII account profile is missing or its role is not recognised. Please contact VII administration.",true);
    return;
  }
  $("view-workspace").dataset.role=admin?"admin":trainer?"trainer":"client";
  $("trainerHero").classList.toggle("hidden",!trainer);
  $("trainerCareerPanel").classList.toggle("hidden",!trainer);
  $("clientHero").classList.toggle("hidden",!client);
  document.querySelectorAll(".trainer-metric,.trainer-quick").forEach(x=>x.classList.toggle("hidden",!trainer));
  document.querySelectorAll(".client-quick").forEach(x=>x.classList.toggle("hidden",!client));
  $("metricLabelOne").textContent=trainer?"PERMANENT VII ID":client?"MEMBER ID":"ADMIN ID";
  $("metricLabelTwo").textContent="ACCOUNT ROLE";
  $("metricLabelThree").textContent=trainer?"TOTAL CLIENTS":client?"TRAINER ENROLMENTS":"PLATFORM CLIENTS";
  $("metricLabelFour").textContent=trainer?"TOTAL PT SESSIONS":client?"CHALLENGE ACTIVITY":"PLATFORM ACTIVITY";
  $("workspaceTitle").innerHTML=admin?'GLOBAL <em>ADMIN.</em>':trainer?'TRAINER <em>PERFORMANCE.</em>':'MY <em>TRANSFORMATION.</em>';
  $("workspaceSubtitle").textContent=currentUser.email;
  if(trainer){
    const trainerName=profile?.full_name||trainerProfile?.full_name||currentUser.user_metadata?.full_name||currentUser.email?.split("@")[0]||"Trainer";
    $("trainerDashboardName").textContent=trainerName;
  }
  $("metricViiId").textContent=trainerProfile?.vii_id||trainerProfile?.vii_trainer_id||(ownApplication?"Pending verification":"—");
  $("metricRole").textContent=admin?"ADMIN":trainer?(isVerifiedTrainer()?"VERIFIED TRAINER":"PENDING TRAINER"):"CLIENT";
  $("trainerHeroId").textContent=trainerProfile?.vii_id||trainerProfile?.vii_trainer_id||"VII ID PENDING";
  $("trainerHeroStatus").textContent=(trainerProfile?.verification_status||ownApplication?.application_status||"NOT VERIFIED").toUpperCase();
  $("careerClients").textContent=trainerProfile?.total_clients??"—";
  $("careerSessions").textContent=trainerProfile?.total_sessions??"—";
  $("careerRating").textContent=trainerProfile?.avg_rating??"—";
  $("careerReviews").textContent=trainerProfile?.total_reviews??"—";
  $("accountStatus").textContent=admin?"You have platform administrator access.":trainer?`Trainer application: ${ownApplication?.application_status||trainerProfile?.verification_status||"not submitted"}. Identity verification is controlled by VII administration.`:"Your client account is active. Discover verified trainers and request enrolment.";
  $("statusPill").textContent=admin?"ADMIN":trainer?(trainerProfile?.verification_status||ownApplication?.application_status||"PENDING"):"CLIENT";
  $("profileName").value=profile?.full_name||trainerProfile?.full_name||"";$("profilePhone").value=profile?.phone||"";$("profileCountry").value=profile?.country||trainerProfile?.country||"";$("profileCity").value=profile?.city||trainerProfile?.city||"";
  $("profileBio").value=trainerProfile?.public_bio||trainerProfile?.bio||trainerProfile?.biography||"";$("profileSpecialisations").value=(trainerProfile?.public_specialisations||trainerProfile?.specialisations||trainerProfile?.specializations||[]).join(", ");$("profilePhoto").value=trainerProfile?.profile_photo||profile?.avatar_url||"";$("profileGym").value=trainerProfile?.current_gym||"";$("profileExperience").value=trainerProfile?.experience_years??"";$("profileSlug").value=trainerProfile?.public_profile_slug||"";$("profilePublic").checked=!!trainerProfile?.is_public;
  $("appName").value=profile?.full_name||"";$("appPhone").value=profile?.phone||"";$("appEmail").value=currentUser.email||"";$("appCountry").value=profile?.country||"";$("appCity").value=profile?.city||"";
  const trainerTabs=["profile","application","clients","sessions","programmes","enrolments","reviews"];
  document.querySelectorAll('.side-link[data-tab="profile"],.side-link[data-tab="application"]').forEach(x=>x.classList.toggle("hidden",admin));
  document.querySelectorAll('.side-link[data-tab="clients"],.side-link[data-tab="sessions"],.side-link[data-tab="programmes"]').forEach(x=>x.classList.toggle("hidden",!isVerifiedTrainer()||admin));
  document.querySelectorAll('.side-link[data-tab="my-enrolments"],.side-link[data-tab="journey"],.side-link[data-tab="client-reviews"]').forEach(x=>x.classList.toggle("hidden",trainer||admin));
  $("clientModeCard").classList.toggle("hidden",!client);
  document.querySelectorAll('.side-link[data-tab="enrolments"],.side-link[data-tab="reviews"]').forEach(x=>x.classList.toggle("hidden",!isVerifiedTrainer()||admin));
  if(admin){document.querySelectorAll(".admin-only").forEach(x=>x.classList.remove("hidden"));}
  await loadOverviewCounts();
  if(admin)switchTab("admin");else if(trainer){switchTab("overview");if(ownApplication){$("appExperience").value=ownApplication.experience_years||"";$("appQualification").value=ownApplication.qualification||"";$("appCertifications").value=ownApplication.certification_details||"";$("appBiography").value=ownApplication.biography||"";$("appSpecialisations").value=(ownApplication.specialisations||[]).join(", ");notice("applicationResult",`Your application status: ${ownApplication.application_status||"pending"}.`);}}else{switchTab("overview");await loadClientTransformationSummary();await loadClientJourney();}
}
async function loadClientTransformationSummary(){
  if(!currentUser || role()!=="client")return;
  $("clientChallengeDay").textContent="—";
  $("clientChallengeCaption").textContent="DAYS TRACKED";
  $("clientChallengeProgress").style.width="0%";
  $("clientHeroMessage").textContent="Your fitness journey starts with one commitment. Start your 90-day challenge to save real progress records.";
  const {data:challenge,error}=await db.from("vii_challenge_entries").select("id,start_date,status").eq("user_id",currentUser.id).order("created_at",{ascending:false}).limit(1).maybeSingle();
  if(error){console.warn("Client challenge summary:",error.message);return;}
  if(!challenge)return;
  const {count,error:logError}=await db.from("vii_challenge_daily_logs").select("id",{count:"exact",head:true}).eq("challenge_id",challenge.id).eq("user_id",currentUser.id);
  if(logError){console.warn("Client challenge logs:",logError.message);return;}
  const start=new Date(challenge.start_date||today);
  const elapsed=Math.max(1,Math.min(90,Math.floor((new Date(today)-start)/86400000)+1));
  const logged=count||0;
  $("clientChallengeDay").textContent=String(logged);
  $("clientChallengeCaption").textContent="ENTRIES LOGGED";
  $("clientChallengeProgress").style.width=`${Math.min(100,logged/90*100)}%`;
  $("clientHeroMessage").textContent=`Your challenge began ${challenge.start_date||"recently"}. You have logged ${logged} day${logged===1?"":"s"} of progress. Keep building your record.`;
  $("metricViiId").textContent="MEMBER";
  $("metricClients").textContent="—";
  $("metricSessions").textContent=String(logged);
  $("metricEnrolments").textContent="—";
}
async function loadOverviewCounts(){if(!currentUser)return;if(isAdmin()){const {data,error}=await db.rpc("vii_admin_dashboard_summary");if(!error&&data){$("metricClients").textContent=data.clients??"—";$("metricSessions").textContent="—";$("metricViiId").textContent="ADMIN";}return;}if(!isTrainer()){$("metricClients").textContent="—";$ ("metricSessions").textContent="—";return;}
  const [c,s,e]=await Promise.all([db.from("clients").select("id",{count:"exact",head:true}).eq("trainer_id",currentUser.id),db.from("pt_sessions").select("id",{count:"exact",head:true}).eq("trainer_id",currentUser.id),db.from("vii_client_enrolment_requests").select("id",{count:"exact",head:true}).eq("trainer_user_id",currentUser.id).eq("status","pending")]);
  $("metricClients").textContent=c.count??"—";$("metricSessions").textContent=s.count??"—";if($("metricEnrolments"))$("metricEnrolments").textContent=e.count??"—";
}
async function loadDirectory(){
  $("directoryStatus").textContent="Loading verified trainers…";const q=$("trainerSearch").value.trim(),country=$("countrySearch").value.trim(),city=$("citySearch").value.trim();
  let req=db.from("vii_public_trainers_v2").select("id,user_id,vii_id,vii_trainer_id,full_name,profile_photo,country,city,experience_years,specialisations,specializations,verification_status,is_public,public_bio,bio,public_specialisations,public_profile_slug,total_clients,avg_rating,total_reviews").limit(80);
  if(q)req=req.or(`full_name.ilike.%${q}%,vii_id.ilike.%${q}%,vii_trainer_id.ilike.%${q}%`);if(country)req=req.ilike("country",`%${country}%`);if(city)req=req.ilike("city",`%${city}%`);
  const {data,error}=await req;if(error){$("directoryStatus").textContent="Directory could not load: "+errText(error);$("trainerGrid").innerHTML='<div class="panel">Check public trainer directory RLS policies and trainer_profiles columns.</div>';return;}
  $("directoryStatus").textContent=`${data.length} verified public trainer(s)`;
  $("trainerGrid").innerHTML=data.length?data.map(t=>`<article class="trainer-card"><img class="trainer-avatar" src="${safeText(t.profile_photo||"https://placehold.co/120x120/172017/c5ff38?text=VII")}" alt=""><div class="trainer-id">${safeText(t.vii_id||t.vii_trainer_id||"VII ID")}</div><h3>${safeText(t.full_name||"VII Trainer")}</h3><p>${safeText([t.city,t.country].filter(Boolean).join(", "))}</p><p>${safeText(t.public_bio||t.bio||"Verified fitness professional")}</p><p>${safeText((t.public_specialisations||t.specialisations||t.specializations||[]).join(" · "))}</p>${Number(t.avg_rating)>0?`<div class="trainer-rating"><b>★ ${safeText(Number(t.avg_rating).toFixed(1))}</b><span>${safeText(t.total_reviews||0)} reviews</span></div>`:""}<span class="status-pill">✓ VERIFIED</span><button class="btn btn-primary btn-full" data-enrol="${safeText(t.user_id)}" data-profile="${safeText(t.id)}">Request enrolment ↗</button></article>`).join(""):'<div class="panel">No public verified trainers are listed yet.</div>';
}
async function requestEnrolment(trainerUserId,trainerProfileId){if(!currentUser){pendingEnrolmentTarget={trainerUserId,trainerProfileId};openAuth("login");return;}if(isTrainer()||isAdmin()){toast("Only client accounts can enrol with trainers.",true);return;}const name=profile?.full_name||currentUser.user_metadata?.full_name||currentUser.email;const {error}=await db.from("vii_client_enrolment_requests").insert({client_user_id:currentUser.id,trainer_user_id:trainerUserId,trainer_profile_id:trainerProfileId,client_name:name,client_email:currentUser.email,message:"I would like to enrol with this trainer.",status:"pending"});if(error){toast(errText(error),true);return;}toast("Enrolment request sent to the trainer.");}
async function submitApplication(){if(!currentUser){openAuth("login","trainer");return;}const payload={user_id:currentUser.id,full_name:$("appName").value.trim(),phone:$("appPhone").value.trim(),email:$("appEmail").value.trim(),country:$("appCountry").value.trim(),city:$("appCity").value.trim(),experience_years:Number($("appExperience").value||0),qualification:$("appQualification").value.trim(),certification_details:$("appCertifications").value.trim(),biography:$("appBiography").value.trim(),specialisations:parseList($("appSpecialisations").value),application_status:"pending"};if(!payload.full_name||!payload.email){notice("applicationResult","Enter your name and email.",true);return;}if(ownApplication&&["pending","approved"].includes(ownApplication.application_status)){notice("applicationResult",`Your application is already ${ownApplication.application_status}. Contact VII administration if you need to update it.`,true);return;}
  const file=$("appCertificate").files?.[0];if(file){if(file.size>10*1024*1024){notice("applicationResult","Certificate file must be 10 MB or smaller.",true);return;}const ext=(file.name.split(".").pop()||"pdf").toLowerCase();const path=`${currentUser.id}/${Date.now()}-${crypto.randomUUID()}.${ext}`;const up=await db.storage.from("vii-certificates").upload(path,file,{upsert:false,contentType:file.type||"application/octet-stream"});if(up.error){notice("applicationResult","Certificate upload failed: "+errText(up.error),true);return;}payload.certificate_path=path;}
  const {error}=await db.from("trainer_applications").insert(payload);if(error){notice("applicationResult",errText(error),true);return;}notice("applicationResult","Application submitted. Your status is PENDING VERIFICATION. Only VII administration can approve your identity.");toast("Trainer application submitted.");await refreshSession();
}
async function saveProfile(){if(!currentUser)return;const update={full_name:$("profileName").value.trim(),phone:$("profilePhone").value.trim(),country:$("profileCountry").value.trim(),city:$("profileCity").value.trim(),avatar_url:$("profilePhoto").value.trim()||null};const {error:pErr}=await db.from("profiles").update(update).eq("id",currentUser.id);if(pErr){toast("Profile update failed: "+errText(pErr),true);return;}if(trainerProfile){if($("profilePublic").checked&&!isVerifiedTrainer()){toast("Your profile can become public only after VII verification.",true);return;}const fields={full_name:update.full_name,country:update.country,city:update.city,profile_photo:update.avatar_url,bio:$("profileBio").value.trim(),biography:$("profileBio").value.trim(),public_bio:$("profileBio").value.trim(),current_gym:$("profileGym").value.trim(),experience_years:Number($("profileExperience").value||0),specialisations:parseList($("profileSpecialisations").value),public_specialisations:parseList($("profileSpecialisations").value),public_profile_slug:$("profileSlug").value.trim()||null,is_public:$("profilePublic").checked&&isVerifiedTrainer()};const {error}=await db.from("trainer_profiles").update(fields).eq("user_id",currentUser.id);if(error){toast("Basic profile saved; trainer profile update failed: "+errText(error),true);return;}}await refreshSession();toast("Profile saved.");}
async function loadClients(){
  if(!currentUser||!isTrainer())return;
  const {data,error}=await db.from("clients").select("id,user_id,full_name,email,phone,start_date,client_status,created_at").eq("trainer_id",currentUser.id).order("created_at",{ascending:false});
  if(error){$("clientList").textContent=errText(error);return;}
  clientCache=data||[];const clientIds=clientCache.map(c=>c.id),userIds=clientCache.map(c=>c.user_id).filter(Boolean);let dietCounts={},challengeCounts={};
  if(clientIds.length){const d=await db.from("diet_plans").select("client_id").in("client_id",clientIds).eq("is_active",true);(d.data||[]).forEach(x=>dietCounts[x.client_id]=(dietCounts[x.client_id]||0)+1);}
  if(userIds.length){const ch=await db.from("vii_challenge_entries").select("id,user_id").in("user_id",userIds);if(!ch.error&&ch.data?.length){const logs=await db.from("vii_challenge_daily_logs").select("user_id").in("user_id",userIds);(logs.data||[]).forEach(x=>challengeCounts[x.user_id]=(challengeCounts[x.user_id]||0)+1);}}
  $("clientList").innerHTML=clientCache.length?clientCache.map(c=>`<div class="data-row"><div><b>${safeText(c.full_name||"VII Client")}</b><small>${safeText(c.email||c.phone||"No contact")} · Started ${safeText(c.start_date||"—")}</small><small>${dietCounts[c.id]||0} active diet plan(s) · ${challengeCounts[c.user_id]||0} challenge check-in(s)</small></div><span class="status-pill">UNDER TRAINING</span></div>`).join(""):"No monitored clients yet. Accepted client enrolments will appear here.";
  ["sessionClient","workoutClient","dietClient"].forEach(id=>$(id).innerHTML='<option value="">Select client</option>'+clientCache.map(c=>`<option value="${safeText(c.id)}">${safeText(c.full_name)}</option>`).join(""));
}
async function addClient(){if(!currentUser)return;const full_name=$("clientName").value.trim();if(!full_name){toast("Enter client name.",true);return;}const {error}=await db.from("clients").insert({trainer_id:currentUser.id,full_name,email:$("clientEmail").value.trim()||null,phone:$("clientPhone").value.trim()||null,start_date:$("clientStart").value||today,client_status:"active"});if(error){toast(errText(error),true);return;}$("clientName").value="";$("clientEmail").value="";$("clientPhone").value="";toast("Client added.");await loadClients();await loadOverviewCounts();}
async function loadSessions(){if(!currentUser)return;await loadClients();const {data,error}=await db.from("pt_sessions").select("id,client_id,session_date,duration_minutes,session_status,notes").eq("trainer_id",currentUser.id).order("session_date",{ascending:false}).limit(100);if(error){$("sessionList").textContent=errText(error);return;}$("sessionList").innerHTML=(data||[]).map(s=>{const c=clientCache.find(x=>x.id===s.client_id);return `<div class="data-row"><div><b>${safeText(c?.full_name||"Client")}</b><small>${safeText(s.session_date)} · ${safeText(s.duration_minutes||0)} min · ${safeText(s.notes||"")}</small></div><span class="status-pill">${safeText(s.session_status||"recorded")}</span></div>`}).join("")||"No PT sessions recorded.";}
async function addSession(){const client_id=$("sessionClient").value;if(!client_id){toast("Select a client first.",true);return;}const {error}=await db.from("pt_sessions").insert({trainer_id:currentUser.id,client_id,session_date:$("sessionDate").value||today,duration_minutes:Number($("sessionDuration").value||60),session_status:$("sessionStatus").value,notes:$("sessionNotes").value.trim()});if(error){toast(errText(error),true);return;}toast("PT session saved.");$("sessionNotes").value="";await loadSessions();await loadOverviewCounts();}
async function addWorkout(){const client_id=$("workoutClient").value,title=$("workoutTitle").value.trim();if(!client_id||!title){toast("Select a client and enter a title.",true);return;}const {error}=await db.from("workout_programmes").insert({trainer_id:currentUser.id,client_id,title,description:$("workoutDescription").value.trim(),start_date:$("workoutStart").value||today,end_date:$("workoutEnd").value||null});if(error){toast(errText(error),true);return;}toast("Workout programme saved.");$("workoutTitle").value="";$("workoutDescription").value="";}
async function addDiet(){const client_id=$("dietClient").value,plan_title=$("dietTitle").value.trim();if(!client_id||!plan_title){toast("Select a client and enter a plan title.",true);return;}const {error}=await db.from("diet_plans").insert({user_id:currentUser.id,trainer_id:currentUser.id,client_id,plan_title,calorie_target:Number($("dietCalories").value||0),protein_target_g:Number($("dietProtein").value||0),notes:$("dietDetails").value.trim(),details:{description:$("dietDetails").value.trim()},is_active:true});if(error){toast(errText(error),true);return;}toast("Diet plan saved.");$("dietTitle").value="";$("dietDetails").value="";}
async function loadReviews(){if(!currentUser)return;const {data,error}=await db.from("vii_client_reviews").select("*").eq("trainer_user_id",currentUser.id).eq("status","approved").order("created_at",{ascending:false}).limit(50);$("reviewList").innerHTML=error?`<div class="muted">${safeText(errText(error))}</div>`:(data||[]).map(r=>`<div class="data-row"><div><b>${"★".repeat(Number(r.rating)||0)}</b><small>${safeText(r.review_text)}</small></div><span class="status-pill">APPROVED</span></div>`).join("")||"No approved reviews yet.";}
async function loadTrainerEnrolments(){if(!currentUser)return;const {data,error}=await db.from("vii_client_enrolment_requests").select("*").eq("trainer_user_id",currentUser.id).order("created_at",{ascending:false});if(error){$("trainerEnrolments").textContent=errText(error);return;}$("trainerEnrolments").innerHTML=(data||[]).map(r=>`<div class="data-row"><div><b>${safeText(r.client_name||"VII Client")}</b><small>${safeText(r.client_email||r.client_user_id)} · ${safeText(r.message||"")} · ${safeText(r.created_at||"")}</small></div><span class="status-pill">${safeText(r.status)}</span>${r.status==="pending"?`<button class="btn btn-primary" data-enrol-action="accepted" data-id="${r.id}">Accept</button><button class="btn btn-quiet" data-enrol-action="rejected" data-id="${r.id}">Reject</button>`:""}</div>`).join("")||"No enrolment requests yet.";}
async function processEnrolment(id,decision){const {error}=await db.rpc("vii_trainer_process_enrolment",{p_request_id:id,p_decision:decision});if(error){toast(errText(error),true);return;}toast(`Enrolment ${decision}.`);await loadTrainerEnrolments();await loadClients();await loadOverviewCounts();}
async function loadMyEnrolments(){if(!currentUser)return;const {data,error}=await db.from("vii_client_enrolment_requests").select("*").eq("client_user_id",currentUser.id).order("created_at",{ascending:false});if(error){$("myEnrolments").textContent=errText(error);return;}const ids=(data||[]).map(x=>x.trainer_user_id);let names={};if(ids.length){const t=await db.from("vii_public_trainers_v2").select("user_id,full_name,vii_id,vii_trainer_id").in("user_id",ids);(t.data||[]).forEach(x=>names[x.user_id]=x);}$("myEnrolments").innerHTML=(data||[]).map(r=>`<div class="data-row"><div><b>${safeText(names[r.trainer_user_id]?.full_name||"VII Trainer")}</b><small>${safeText(names[r.trainer_user_id]?.vii_id||names[r.trainer_user_id]?.vii_trainer_id||"")} · ${safeText(r.created_at||"")}</small></div><span class="status-pill">${safeText(r.status)}</span></div>`).join("")||"You have not requested enrolment with a trainer yet. Explore Find Trainers.";}
async function loadClientJourney(){
  if(!currentUser||role()!=="client")return;
  const box=$("clientTrainerConnection"),diet=$("clientDietPlans");
  box.textContent="Checking your trainer connection…";diet.textContent="Loading diet plans…";
  const {data:requests,error}=await db.from("vii_client_enrolment_requests").select("id,trainer_user_id,status,created_at").eq("client_user_id",currentUser.id).order("created_at",{ascending:false});
  if(error){box.textContent="Trainer connection could not be checked: "+errText(error);diet.textContent="Diet plans are unavailable until the connection can be checked.";return;}
  const rows=requests||[],accepted=rows.filter(x=>x.status==="accepted"),pending=rows.filter(x=>x.status==="pending");
  const ids=[...new Set(rows.map(x=>x.trainer_user_id).filter(Boolean))];let names={};
  if(ids.length){const r=await db.from("vii_public_trainers_v2").select("user_id,full_name,vii_id,vii_trainer_id,country,city").in("user_id",ids);(r.data||[]).forEach(t=>names[t.user_id]=t);}
  const primary=accepted[0]||null;
  const mode=primary?"TRAINER MONITORED":"SELF-GUIDED";
  $("clientModeTitle").textContent=primary?"TRAINER-MONITORED JOURNEY":"SELF-GUIDED JOURNEY";
  $("clientModeDescription").textContent=primary?"Your trainer has accepted your enrolment. Your permitted training records can now be monitored.":"Your goals and 90-day challenge are managed independently. A pending request does not activate trainer monitoring.";
  $("clientModeBadge").textContent=mode;$("journeyModeStatus").textContent=mode;
  $("clientTrainerSummary").textContent=primary?`Connected trainer: ${names[primary.trainer_user_id]?.full_name||"VII Trainer"}`:pending.length?`${pending.length} trainer request${pending.length>1?"s":""} awaiting acceptance.`:"No trainer connected yet.";
  $("selfGuidedCard").classList.toggle("mode-selected",!primary);$("trainerModeCard").classList.toggle("mode-selected",!!primary);
  if(primary){const t=names[primary.trainer_user_id]||{};box.innerHTML=`<div class="connection-person"><div class="connection-avatar">VII</div><div><b>${safeText(t.full_name||"VII Verified Trainer")}</b><small>${safeText(t.vii_id||t.vii_trainer_id||"VII professional")} · ${safeText([t.city,t.country].filter(Boolean).join(", "))}</small><span class="connection-state">✓ ENROLMENT ACCEPTED · MONITORING ACTIVE</span></div></div>`;
    const c=await db.from("clients").select("id").eq("user_id",currentUser.id).eq("trainer_id",primary.trainer_user_id).limit(1).maybeSingle();
    if(c.error){diet.textContent="Your trainer connection is active. Diet visibility depends on the client-record permissions configured by VII.";}
    else if(c.data){const d=await db.from("diet_plans").select("id,plan_title,calorie_target,protein_target_g,notes,created_at,is_active").eq("client_id",c.data.id).eq("is_active",true).order("created_at",{ascending:false});
      if(d.error)diet.textContent="Your trainer is connected. Diet plan access is not available under the current database permissions.";
      else diet.innerHTML=(d.data||[]).map(x=>`<div class="data-row diet-plan-row"><div><b>${safeText(x.plan_title||"Nutrition plan")}</b><small>${safeText(x.calorie_target||"—")} kcal · Protein ${safeText(x.protein_target_g||"—")} g</small><small>${safeText(x.notes||"Follow the instructions shared by your trainer.")}</small></div><span class="status-pill">ACTIVE PLAN</span></div>`).join("")||"Your trainer is connected. No active diet plan has been shared yet.";
    }else diet.textContent="Your trainer connection is active. Your client workspace record is being prepared; contact your trainer if you expected a diet plan.";
  }else{
    box.innerHTML=pending.length?`<div class="connection-pending">${pending.length} enrolment request(s) awaiting trainer acceptance. Until accepted, your challenge remains self-guided.</div>`:`<div class="connection-empty">No trainer connection yet. Your public 90-day challenge works independently. You can connect with a verified trainer whenever you choose.</div>`;
    diet.textContent="No trainer-managed diet plan yet. Explore verified trainers or continue with your self-guided challenge.";
  }
}
async function loadClientReviewPanel(){if(!currentUser)return;const {data,error}=await db.from("vii_client_enrolment_requests").select("id,trainer_user_id,status").eq("client_user_id",currentUser.id).eq("status","accepted");if(error){$("reviewTrainer").innerHTML='<option value="">Could not load accepted trainers</option>';return;}const ids=(data||[]).map(x=>x.trainer_user_id);let trainers=[];if(ids.length){const r=await db.from("vii_public_trainers_v2").select("user_id,full_name").in("user_id",ids);trainers=r.data||[];}$("reviewTrainer").innerHTML='<option value="">Select trainer</option>'+trainers.map(t=>`<option value="${t.user_id}">${safeText(t.full_name||"VII Trainer")}</option>`).join("");const hist=await db.from("vii_client_reviews").select("rating,review_text,status,created_at").eq("client_user_id",currentUser.id).order("created_at",{ascending:false});$("clientReviewHistory").innerHTML=(hist.data||[]).map(r=>`<div class="data-row"><div><b>${"★".repeat(r.rating)}</b><small>${safeText(r.review_text)}</small></div><span class="status-pill">${safeText(r.status)}</span></div>`).join("")||"No reviews submitted.";}
async function submitClientReview(){const trainer_user_id=$("reviewTrainer").value,review_text=$("reviewText").value.trim();if(!trainer_user_id||!review_text){toast("Select a trainer and enter your review.",true);return;}const {data:enrol}=await db.from("vii_client_enrolment_requests").select("id").eq("client_user_id",currentUser.id).eq("trainer_user_id",trainer_user_id).eq("status","accepted").maybeSingle();const {error}=await db.from("vii_client_reviews").insert({client_user_id:currentUser.id,trainer_user_id,enrolment_id:enrol?.id||null,rating:Number($("reviewRating").value),review_text,status:"pending"});if(error){toast(errText(error),true);return;}$("reviewText").value="";toast("Review submitted for VII moderation.");await loadClientReviewPanel();}
async function loadAdminDashboard(){if(!isAdmin()){toast("Admin permission required.",true);return;}const {data:summary,error:sumErr}=await db.rpc("vii_admin_dashboard_summary");if(sumErr){console.warn(sumErr);}
  if(summary){$("adminAccounts").textContent=summary.registered_accounts??"—";$("adminVerified").textContent=summary.verified_trainers??"—";$("adminClients").textContent=summary.clients??"—";$("adminPending").textContent=summary.pending_applications??"—";$("adminEnrolments").textContent=summary.enrolment_requests??"—";$("adminReviews").textContent=summary.pending_reviews??"—";}
  await Promise.all([loadAdminApplications(),loadAdminTrainers(),loadAdminClients(),loadAdminEnrolments(),loadAdminReviews(),loadAdminActivity()]);}
async function loadAdminApplications(){
  if(!isAdmin()) return;
  const {data,error}=await db.from("trainer_applications").select("*").order("submitted_at",{ascending:false}).limit(200);
  if(error){$("applicationList").textContent=errText(error);return;}
  const rows=(data||[]).map(a=>{
    const cert=a.certificate_path ? `<button class="btn btn-quiet" data-certificate="${safeText(a.certificate_path)}">View document</button>` : "";
    const actions=a.application_status!=="approved" ? `<button class="btn btn-primary" data-review-app="approved" data-id="${a.id}">Approve & issue VII ID</button><button class="btn btn-quiet" data-review-app="rejected" data-id="${a.id}">Reject</button>` : `<span class="status-pill">ID ISSUED</span>`;
    return `<div class="data-row admin-row"><div><b>${safeText(a.full_name||"Trainer application")}</b><small>${safeText(a.email||"")} · ${safeText([a.city,a.country].filter(Boolean).join(", "))}</small><small>${safeText(a.qualification||"")} · ${safeText(a.experience_years||0)} years · ${safeText(a.application_status||"pending")}</small>${a.certification_details?`<small>Certificates: ${safeText(a.certification_details)}</small>`:""}</div>${cert}<span class="status-pill">${safeText(a.application_status||"pending")}</span>${actions}</div>`;
  });
  $("applicationList").innerHTML=rows.join("")||"No trainer applications yet.";
}
async function reviewApplication(id,decision){let notes="";if(decision==="rejected")notes=prompt("Reason for rejection (visible to admin):")||"Application did not meet verification requirements.";const {data,error}=await db.rpc("vii_admin_review_trainer_application",{p_application_id:id,p_decision:decision,p_admin_notes:notes});if(error){toast(errText(error),true);return;}toast(decision==="approved"?`Trainer verified. Permanent ID: ${data?.vii_id||"issued"}`:"Application rejected.");await loadAdminDashboard();}
async function viewCertificate(path){const {data,error}=await db.storage.from("vii-certificates").createSignedUrl(path,300);if(error){toast(errText(error),true);return;}window.open(data.signedUrl,"_blank","noopener,noreferrer");}
async function loadAdminTrainers(){
  const {data:accounts,error}=await db.from("profiles").select("id,full_name,email,created_at,role,account_type").eq("account_type","trainer").order("created_at",{ascending:false}).limit(300);
  if(error){$("adminTrainerList").textContent=errText(error);return;}
  const ids=(accounts||[]).map(x=>x.id);let details={};
  if(ids.length){const t=await db.from("trainer_profiles").select("user_id,vii_id,vii_trainer_id,country,city,verification_status,membership_status,is_public").in("user_id",ids);(t.data||[]).forEach(x=>details[x.user_id]=x);}
  $("adminTrainerList").innerHTML=(accounts||[]).map(a=>{const t=details[a.id]||{};return `<div class="data-row"><div><b>${safeText(a.full_name||"Trainer applicant")}</b><small>${safeText(a.email||"")} · ${safeText([t.city,t.country].filter(Boolean).join(", "))}</small><small>${safeText(t.vii_id||t.vii_trainer_id||"VII ID not issued yet")}</small></div><span class="status-pill">${safeText(t.verification_status||"application not submitted")} · ${safeText(t.membership_status||"membership inactive")}</span></div>`;}).join("")||"No trainer registrations yet.";
}
async function loadAdminClients(){const {data,error}=await db.from("vii_admin_client_accounts").select("id,full_name,email,phone,country,city,created_at,role").order("created_at",{ascending:false}).limit(300);$("adminClientList").innerHTML=error?safeText(errText(error)):(data||[]).map(c=>`<div class="data-row"><div><b>${safeText(c.full_name||"VII Client")}</b><small>${safeText(c.email||"")} · ${safeText([c.city,c.country].filter(Boolean).join(", "))}</small></div><span class="status-pill">CLIENT</span></div>`).join("")||"No client accounts.";}
async function loadAdminEnrolments(){const {data,error}=await db.from("vii_client_enrolment_requests").select("*").order("created_at",{ascending:false}).limit(300);$("adminEnrolmentList").innerHTML=error?safeText(errText(error)):(data||[]).map(r=>`<div class="data-row"><div><b>${safeText(r.client_name||r.client_user_id)}</b><small>Trainer account: ${safeText(r.trainer_user_id)} · ${safeText(r.created_at||"")}</small></div><span class="status-pill">${safeText(r.status)}</span></div>`).join("")||"No enrolments yet.";}
async function loadAdminReviews(){const {data,error}=await db.from("vii_client_reviews").select("*").order("created_at",{ascending:false}).limit(300);$("adminReviewList").innerHTML=error?safeText(errText(error)):(data||[]).map(r=>`<div class="data-row"><div><b>${"★".repeat(r.rating)} · ${safeText(r.review_text)}</b><small>Client ${safeText(r.client_user_id)} · Trainer ${safeText(r.trainer_user_id)}</small></div><span class="status-pill">${safeText(r.status)}</span>${r.status==="pending"?`<button class="btn btn-primary" data-review-moderate="approved" data-id="${r.id}">Approve</button><button class="btn btn-quiet" data-review-moderate="rejected" data-id="${r.id}">Reject</button>`:""}</div>`).join("")||"No reviews.";}
async function moderateReview(id,status){const {error}=await db.from("vii_client_reviews").update({status,reviewed_at:new Date().toISOString()}).eq("id",id);if(error){toast(errText(error),true);return;}toast("Review moderation saved.");await loadAdminReviews();}
async function loadAdminActivity(){const {data,error}=await db.from("vii_admin_activity_logs").select("*").order("created_at",{ascending:false}).limit(30);$("adminActivity").innerHTML=error?safeText(errText(error)):(data||[]).map(x=>`<div class="data-row"><div><b>${safeText(x.action_type||x.action||"Admin activity")}</b><small>${safeText(x.created_at||"")}</small></div></div>`).join("")||"No activity recorded.";}
async function startChallenge(){if(!currentUser){openAuth("login");return;}const {data,error}=await db.from("vii_challenge_entries").select("*").eq("user_id",currentUser.id).order("created_at",{ascending:false}).limit(1).maybeSingle();if(error){toast(errText(error),true);return;}if(data){await loadChallengeHistory(data);toast("Challenge loaded.");return;}const {data:created,error:insertError}=await db.from("vii_challenge_entries").insert({user_id:currentUser.id,start_date:today,status:"active"}).select("*").single();if(insertError){toast(errText(insertError),true);return;}toast("90-day challenge started.");await loadChallengeHistory(created);}
async function loadChallengeHistory(challenge){const start=new Date(challenge.start_date||today),day=Math.max(1,Math.min(90,Math.floor((new Date(today)-start)/86400000)+1));$("challengeState").textContent=`Challenge started ${challenge.start_date||today}.`;$("challengeDayLabel").textContent=`Day ${day} / 90`;$("challengeProgressBar").style.width=`${day/90*100}%`;const {data,error}=await db.from("vii_challenge_daily_logs").select("*").eq("challenge_id",challenge.id).eq("user_id",currentUser.id).order("log_date",{ascending:false}).limit(90);if(error){$("challengeHistory").textContent=errText(error);return;}$("challengeHistory").innerHTML=(data||[]).map(x=>`<div class="history-row"><div><b>${safeText(x.log_date)}</b><small>${x.workout_completed?"Workout completed":"Workout not completed"} · Water ${safeText(x.water_litres??"—")} L</small></div><b>${safeText(x.weight_kg??"—")} kg</b></div>`).join("")||"No daily entries yet.";window.currentChallenge=challenge;}
async function saveChallengeLog(){if(!currentUser){openAuth("login");return;}if(!window.currentChallenge){toast("Click Start / Resume first.",true);return;}const payload={challenge_id:window.currentChallenge.id,user_id:currentUser.id,log_date:$("logDate").value||today,weight_kg:$("logWeight").value?Number($("logWeight").value):null,water_litres:$("logWater").value?Number($("logWater").value):null,workout_completed:$("logWorkout").value==="true",notes:$("logNotes").value.trim()};const {error}=await db.from("vii_challenge_daily_logs").upsert(payload,{onConflict:"challenge_id,log_date"});if(error){toast(errText(error),true);return;}toast("Daily entry saved.");await loadChallengeHistory(window.currentChallenge);}
async function logout(){await db.auth.signOut();currentUser=null;profile=null;trainerProfile=null;ownApplication=null;setView("home");toast("Logged out.");await refreshSession();}

// Global click routing for directory enrolment, trainer actions and admin review controls.
document.addEventListener("click",async e=>{
  const view=e.target.closest("[data-view]");if(view){e.preventDefault();setView(view.dataset.view);return;}
  const tab=e.target.closest("[data-tab]");if(tab){switchTab(tab.dataset.tab);return;}
  const mode=e.target.closest("[data-authmode]");if(mode){setAuthMode(mode.dataset.authmode);return;}
  const close=e.target.closest("[data-close]");if(close){closeAuth();return;}
  const action=e.target.closest("[data-action]")?.dataset.action;if(action==="trainer-apply"){if(!currentUser)openAuth("signup","trainer");else{setView("workspace");setTimeout(()=>switchTab("application"),150);}return;}if(action==="login"){openAuth("login");return;}
  const enrol=e.target.closest("[data-enrol]");if(enrol){await requestEnrolment(enrol.dataset.enrol,enrol.dataset.profile);return;}
  const enrolAction=e.target.closest("[data-enrol-action]");if(enrolAction){await processEnrolment(enrolAction.dataset.id,enrolAction.dataset.enrolAction);return;}
  const app=e.target.closest("[data-review-app]");if(app){await reviewApplication(app.dataset.id,app.dataset.reviewApp);return;}
  const cert=e.target.closest("[data-certificate]");if(cert){await viewCertificate(cert.dataset.certificate);return;}
  const mod=e.target.closest("[data-review-moderate]");if(mod){await moderateReview(mod.dataset.id,mod.dataset.reviewModerate);return;}
});
$("loginOpen").onclick=()=>openAuth("login");$("signupOpen").onclick=()=>openAuth("signup","client");$("ctaJoin").onclick=()=>openAuth("signup","client");$("menuToggle").onclick=()=>$ ("mainNav").classList.toggle("open");
$("authForm").addEventListener("submit",async e=>{e.preventDefault();const email=$("authEmail").value.trim(),password=$("authPassword").value;$("authSubmit").disabled=true;try{if(authMode==="signup"){const accountType=$("authAccountType").value;const {data,error}=await db.auth.signUp({email,password,options:{data:{full_name:$("authName").value.trim(),account_type:accountType},emailRedirectTo:location.origin+location.pathname}});if(error)throw error;if(data.session){closeAuth();await refreshSession();setView("workspace");if(accountType==="trainer")setTimeout(()=>switchTab("application"),200);toast("Account created.");if(pendingEnrolmentTarget){const target=pendingEnrolmentTarget;pendingEnrolmentTarget=null;await requestEnrolment(target.trainerUserId,target.trainerProfileId);}}else notice("authMessage",`Account created as ${accountType}. Check your email to confirm, then log in.`);}else{const {error}=await db.auth.signInWithPassword({email,password});if(error)throw error;closeAuth();await refreshSession();setView("workspace");await openWorkspace();toast("Welcome to VII.");if(pendingEnrolmentTarget){const target=pendingEnrolmentTarget;pendingEnrolmentTarget=null;await requestEnrolment(target.trainerUserId,target.trainerProfileId);}}}catch(err){notice("authMessage",errText(err),true);}finally{$("authSubmit").disabled=false;}});
$("forgotPassword").onclick=async()=>{const email=$("authEmail").value.trim();if(!email){notice("authMessage","Enter your email address first.",true);return;}const {error}=await db.auth.resetPasswordForEmail(email,{redirectTo:location.origin+location.pathname});if(error)notice("authMessage",errText(error),true);else notice("authMessage","Password reset email sent. Check your inbox.");};
$("logoutBtn").onclick=logout;$("saveProfile").onclick=saveProfile;$("submitApplication").onclick=submitApplication;$("addClient").onclick=addClient;$("reloadClients").onclick=loadClients;$("addSession").onclick=addSession;$("reloadSessions").onclick=loadSessions;$("addWorkout").onclick=addWorkout;$("addDiet").onclick=addDiet;$("reloadReviews").onclick=loadReviews;$("reloadEnrolments").onclick=loadTrainerEnrolments;$("reloadMyEnrolments").onclick=loadMyEnrolments;$("submitClientReview").onclick=submitClientReview;
$("reloadApplications").onclick=loadAdminDashboard;$("reloadTrainers").onclick=loadAdminTrainers;$("reloadAdminClients").onclick=loadAdminClients;$("reloadAdminEnrolments").onclick=loadAdminEnrolments;$("reloadAdminReviews").onclick=loadAdminReviews;$("searchTrainers").onclick=loadDirectory;$("refreshDirectory").onclick=loadDirectory;$("startChallenge").onclick=startChallenge;$("saveChallengeLog").onclick=saveChallengeLog;
$("year").textContent=new Date().getFullYear();$("logDate").value=today;$("sessionDate").value=today;$("clientStart").value=today;$("workoutStart").value=today;
db.auth.onAuthStateChange((_event,session)=>{currentUser=session?.user||null;setTimeout(()=>refreshSession().catch(console.error),0);});
refreshSession().catch(console.error);
