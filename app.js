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
const isTrainer=()=>role()==="trainer" || profile?.account_type==="trainer" || !!trainerProfile;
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
  if(tab==="application"&&(!isTrainer()||role()==="client"&&profile?.account_type!=="trainer")){toast("Trainer workspace only.",true);return;}
  if(tab==="client-targets"&&!isVerifiedTrainer()){toast("Verified trainer access is required.",true);return;}
  if(["clients","sessions","programmes","enrolments","reviews"].includes(tab)&&!isVerifiedTrainer()){toast("Trainer access is required.",true);return;}
  if(["my-enrolments","client-reviews"].includes(tab)&&isTrainer()){toast("Open the trainer workspace instead.",true);return;}
  activeTab=tab;document.querySelectorAll(".side-link").forEach(b=>b.classList.toggle("active",b.dataset.tab===tab));document.querySelectorAll(".tab-content").forEach(v=>v.classList.toggle("active",v.id==="tab-"+tab));
  const jobs={clients:loadClients,sessions:loadSessions,reviews:loadReviews,admin:loadAdminDashboard,enrolments:loadTrainerEnrolments,"client-targets":loadTrainerClientTargets,"my-enrolments":loadMyEnrolments,"client-reviews":loadClientReviewPanel};jobs[tab]?.();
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
  const trainerName=profile?.full_name||trainerProfile?.full_name||currentUser.user_metadata?.full_name||currentUser.email.split("@")[0];
  $("workspaceTitle").innerHTML=admin?'GLOBAL <em>ADMIN.</em>':trainer?`WELCOME, <em>${safeText(trainerName)}</em>`:'MY <em>TRANSFORMATION.</em>';
  $("workspaceSubtitle").textContent=trainer?`Your VII professional dashboard · ${currentUser.email}`:currentUser.email;
  if(trainer){const heroTitle=$("trainerHero").querySelector("h2");if(heroTitle)heroTitle.innerHTML=`WELCOME BACK, <em>${safeText(trainerName)}</em>.`;}

  $("metricViiId").textContent=trainerProfile?.vii_id||trainerProfile?.vii_trainer_id||(ownApplication?"Pending verification":"—");
  $("metricRole").textContent=admin?"ADMIN":trainer?(isVerifiedTrainer()?"VERIFIED TRAINER":"PENDING TRAINER"):"CLIENT";
  $("trainerHeroId").textContent=trainerProfile?.vii_id||trainerProfile?.vii_trainer_id||"VII ID PENDING";
  $("trainerHeroStatus").textContent=(trainerProfile?.verification_status||ownApplication?.application_status||"NOT VERIFIED").toUpperCase();
  $("careerClients").textContent=trainerProfile?.total_clients??"—";
  $("careerSessions").textContent=trainerProfile?.total_sessions??"—";
  $("careerRating").textContent=trainerProfile?.avg_rating??"—";
  $("careerReviews").textContent=trainerProfile?.total_reviews??"—";
  $("accountStatus").textContent=admin?"You have platform administrator access.":trainer?`Professional status: ${trainerProfile?.verification_status||ownApplication?.application_status||"pending"}. Identity verification is controlled by VII administration.`:"Your client account is active. Discover verified trainers and manage your fitness goals.";
  $("statusPill").textContent=admin?"ADMIN":trainer?(trainerProfile?.verification_status||ownApplication?.application_status||"PENDING"):"CLIENT";
  $("profileName").value=profile?.full_name||trainerProfile?.full_name||"";$("profilePhone").value=profile?.phone||"";$("profileCountry").value=profile?.country||trainerProfile?.country||"";$("profileCity").value=profile?.city||trainerProfile?.city||"";
  $("profileBio").value=trainerProfile?.public_bio||trainerProfile?.bio||trainerProfile?.biography||"";$("profileSpecialisations").value=(trainerProfile?.public_specialisations||trainerProfile?.specialisations||trainerProfile?.specializations||[]).join(", ");$("profilePhoto").value=trainerProfile?.profile_photo||profile?.avatar_url||"";$("profileGym").value=trainerProfile?.current_gym||"";$("profileExperience").value=trainerProfile?.experience_years??"";$("profileSlug").value=trainerProfile?.public_profile_slug||"";$("profilePublic").checked=!!trainerProfile?.is_public;
  $("appName").value=profile?.full_name||"";$("appPhone").value=profile?.phone||"";$("appEmail").value=currentUser.email||"";$("appCountry").value=profile?.country||"";$("appCity").value=profile?.city||"";
  const trainerTabs=["profile","application","clients","sessions","programmes","enrolments","reviews"];
  document.querySelectorAll('.side-link[data-tab="profile"]').forEach(x=>x.classList.toggle("hidden",admin));
  document.querySelectorAll('.side-link[data-tab="application"]').forEach(x=>x.classList.toggle("hidden",!trainer||admin));
  document.querySelectorAll(".trainer-profile-only").forEach(x=>x.classList.toggle("hidden",!trainer));
  const profileHeading=$("tab-profile").querySelector("h3");const profileDescription=$("tab-profile").querySelector(".panel-heading p");
  if(profileHeading)profileHeading.textContent=trainer?"PROFESSIONAL PROFILE":"MEMBER PROFILE";
  if(profileDescription)profileDescription.textContent=trainer?"Manage your VII professional identity and public trainer details.":"Keep your basic member contact details up to date.";
  document.querySelectorAll('.side-link[data-tab="clients"],.side-link[data-tab="sessions"],.side-link[data-tab="programmes"]').forEach(x=>x.classList.toggle("hidden",!isVerifiedTrainer()||admin));
  document.querySelectorAll('.side-link[data-tab="my-enrolments"],.side-link[data-tab="client-reviews"]').forEach(x=>x.classList.toggle("hidden",trainer||admin));
  document.querySelectorAll('.side-link[data-tab="enrolments"],.side-link[data-tab="reviews"],.side-link[data-tab="client-targets"]').forEach(x=>x.classList.toggle("hidden",!isVerifiedTrainer()||admin));
  if(admin){document.querySelectorAll(".admin-only").forEach(x=>x.classList.remove("hidden"));}
  await loadOverviewCounts();
  if(admin)switchTab("admin");else if(trainer){switchTab("overview");if(ownApplication){$("appExperience").value=ownApplication.experience_years||"";$("appQualification").value=ownApplication.qualification||"";$("appCertifications").value=ownApplication.certification_details||"";$("appBiography").value=ownApplication.biography||"";$("appSpecialisations").value=(ownApplication.specialisations||[]).join(", ");notice("applicationResult",`Your application status: ${ownApplication.application_status||"pending"}.`);}}else{switchTab("overview");await loadClientTransformationSummary();await loadClientBmiProfile();}
}

function buildClientTargetPlan(a){
  const weight=Number(a.weight_kg),bmi=Number(a.bmi),goal=a.fitness_goal;
  const plan={title:"Your personal fitness target",current_weight_kg:weight,target_weight_kg:null,timeline_weeks:8,milestones:[],weekly_actions:[],status:"self_guided",safety_note:"BMI is a screening measure only. It does not diagnose health or distinguish muscle from fat. Review this plan with a qualified professional if you have a medical condition, are pregnant, have a history of disordered eating, or feel unwell."};
  if(bmi<18.5){plan.title="Build strength and support healthy progress";plan.timeline_weeks=12;plan.milestones=["Discuss your BMI result and nutrition needs with a qualified healthcare professional.","Build a consistent strength and recovery routine.","Review weight and wellbeing with professional guidance."];plan.weekly_actions=["Prioritise balanced meals and adequate recovery.","Use gradual, supervised strength training.","Track energy, strength and wellbeing—not weight alone."];plan.safety_note="Your BMI is below the usual adult reference range. VII will not automatically prescribe a weight target. Please discuss an appropriate plan with a qualified healthcare professional.";}
  else if(goal==="fat_loss" && bmi>=25){
    const target=Number((weight*0.95).toFixed(1));plan.title="Your sustainable fat-loss starter plan";plan.target_weight_kg=target;plan.timeline_weeks=16;
    plan.milestones=[`First checkpoint: ${(weight-(weight-target)*0.33).toFixed(1)} kg`, `Second checkpoint: ${(weight-(weight-target)*0.66).toFixed(1)} kg`, `Starter target: ${target.toFixed(1)} kg`];
    plan.weekly_actions=["Aim for consistent movement and strength sessions suited to your ability.","Choose balanced meals and regular sleep; avoid crash diets.","Review weight trends weekly, not day-to-day fluctuations."];
    plan.safety_note="The suggested first milestone is a modest 5% change, not a deadline or guarantee. A gradual pace is generally safer; a trainer or healthcare professional should individualise the plan.";
  } else if(goal==="muscle_gain"){
    plan.title="Your strength and muscle-building plan";plan.timeline_weeks=12;plan.milestones=["Establish baseline strength and measurements.","Progress training loads or repetitions gradually.","Reassess strength, recovery and body measurements."];plan.weekly_actions=["Follow progressive resistance training with recovery days.","Eat balanced meals with adequate protein for your needs.","Track strength, repetitions and measurements; scale weight is secondary."];
  } else if(goal==="maintain"){
    plan.title="Your fitness maintenance plan";plan.timeline_weeks=8;plan.milestones=["Establish your current weight and activity baseline.","Maintain consistent training and daily movement.","Review strength, energy and weight trend."];plan.weekly_actions=["Keep a consistent movement routine.","Balance strength, cardio, sleep and recovery.","Use a weight trend rather than reacting to daily changes."];
  } else {
    plan.title="Your general fitness improvement plan";plan.timeline_weeks=8;plan.milestones=["Set your starting activity and strength baseline.","Build consistency with a manageable weekly routine.","Reassess fitness, energy and recovery."];plan.weekly_actions=["Increase activity gradually at a comfortable pace.","Include strength and cardiovascular activity suited to you.","Track consistency, energy and fitness improvements."];
  }
  return plan;
}
function calculateClientBMI(){
  const age=Number($("bmiAge").value),height=Number($("bmiHeight").value),weight=Number($("bmiWeight").value);
  if(!Number.isFinite(age)||age<18||age>120){notice("bmiNotice","Enter an age from 18 to 120. For anyone under 18, BMI must be assessed using age- and sex-specific growth charts.",true);return null;}
  if(!Number.isFinite(height)||height<100||height>250||!Number.isFinite(weight)||weight<20||weight>350){notice("bmiNotice","Enter a valid height (100–250 cm) and weight (20–350 kg).",true);return null;}
  const bmi=weight/Math.pow(height/100,2);const category=bmi<18.5?"Below adult reference range":bmi<25?"Within adult reference range":bmi<30?"Above adult reference range":"High adult BMI range";
  const min=18.5*Math.pow(height/100,2),max=24.9*Math.pow(height/100,2);
  const goal=$("bmiGoal").value;let guidance={fat_loss:bmi>=25?"Your selected goal is fat loss. VII will create a modest starter milestone; your trainer can review it.":"Your BMI is within or below the adult reference range. Focus on strength, fitness and wellbeing rather than automatic weight loss.",muscle_gain:"Your selected goal is muscle and strength. Prioritise progressive resistance training, recovery and adequate nutrition. BMI does not distinguish muscle from fat.",maintain:"Your selected goal is maintenance. Track strength, energy, consistency and waist or other measures alongside weight.",general_fitness:"Your selected goal is general fitness. Build a consistent routine around movement, strength, cardiovascular fitness, sleep and recovery."}[goal];
  const assessment={age,height_cm:height,weight_kg:weight,bmi:Number(bmi.toFixed(2)),bmi_category:category,activity_level:$("bmiActivity").value,fitness_goal:goal,reference_min_weight_kg:Number(min.toFixed(1)),reference_max_weight_kg:Number(max.toFixed(1)),notes:$("bmiNotes").value.trim()||null};
  assessment.target_plan=buildClientTargetPlan(assessment);
  $("bmiValue").textContent=bmi.toFixed(1);$("bmiCategory").textContent=category;$("bmiRange").textContent=`Adult reference weight range at your height: ${min.toFixed(1)}–${max.toFixed(1)} kg`;$ ("bmiGoalText").textContent=guidance;$("bmiResult").classList.remove("hidden");$("bmiNotice").classList.add("hidden");
  renderClientTargetPlan(assessment.target_plan,"preview");
  return assessment;
}
function renderClientTargetPlan(plan,status="self_guided",trainerNotes=""){
  if(!plan)return;const panel=$("bmiTargetSheet");if(!panel)return;panel.classList.remove("hidden");
  $("targetTitle").textContent=plan.title||"YOUR FITNESS TARGET";$("targetSubtitle").textContent="Generated from your latest saved BMI assessment. You can update your assessment at any time.";
  $("targetStatus").textContent=status==="approved"?"TRAINER APPROVED":status==="awaiting_trainer"?"AWAITING TRAINER REVIEW":status==="preview"?"PREVIEW PLAN":"SELF-GUIDED PLAN";
  $("targetCurrentWeight").textContent=`${Number(plan.current_weight_kg||0).toFixed(1)} kg`;
  $("targetWeight").textContent=plan.target_weight_kg?`${Number(plan.target_weight_kg).toFixed(1)} kg`:"Fitness focus";
  $("targetTimeline").textContent=`${plan.timeline_weeks||8} weeks`;
  $("targetMilestones").innerHTML=(plan.milestones||[]).map(x=>`<li>${safeText(x)}</li>`).join("");
  $("targetActions").innerHTML=(plan.weekly_actions||[]).map(x=>`<li>${safeText(x)}</li>`).join("");
  $("targetSafety").textContent=plan.safety_note||"BMI is a screening measure, not a diagnosis.";
  $("targetTrainerNote").textContent=trainerNotes?`Trainer feedback: ${trainerNotes}`:"";
}
async function loadClientBmiProfile(){if(!currentUser)return;const {data,error}=await db.from("vii_client_bmi_profiles").select("age,height_cm,weight_kg,bmi,bmi_category,activity_level,fitness_goal,reference_min_weight_kg,reference_max_weight_kg,notes").eq("user_id",currentUser.id).maybeSingle();if(error){console.warn("BMI profile:",error.message);notice("bmiNotice","BMI storage is not ready. Run SUPABASE_BMI_SETUP.sql once in your existing Supabase SQL Editor.",true);return;}if(data){$("bmiAge").value=data.age??"";$("bmiHeight").value=data.height_cm??"";$("bmiWeight").value=data.weight_kg??"";$("bmiActivity").value=data.activity_level||"moderate";$("bmiGoal").value=data.fitness_goal||"general_fitness";$("bmiNotes").value=data.notes||"";calculateClientBMI();}
  const history=await db.from("vii_client_bmi_assessments").select("id,bmi,weight_kg,bmi_category,fitness_goal,created_at").eq("user_id",currentUser.id).order("created_at",{ascending:false}).limit(8);
  if(!history.error){$("bmiAssessmentHistory").innerHTML=(history.data||[]).map(x=>`<div class="data-row"><div><b>${safeText(x.bmi)} BMI · ${safeText(x.weight_kg)} kg</b><small>${new Date(x.created_at).toLocaleDateString()} · ${safeText(x.fitness_goal.replaceAll("_"," "))}</small></div><span class="status-pill">${safeText(x.bmi_category)}</span></div>`).join("")||"No previous assessments yet.";}
  const latest=await db.from("vii_client_fitness_targets").select("plan,status,trainer_notes").eq("client_user_id",currentUser.id).order("created_at",{ascending:false}).limit(1);
  if(!latest.error&&latest.data?.[0])renderClientTargetPlan(latest.data[0].plan,latest.data[0].status,latest.data[0].trainer_notes||"");
}
async function saveClientBmiProfile(){
  const assessment=calculateClientBMI();if(!assessment)return;if(!currentUser||isTrainer()||isAdmin()){toast("BMI assessments are available in client accounts only.",true);return;}
  const accepted=await db.from("vii_client_enrolment_requests").select("trainer_user_id").eq("client_user_id",currentUser.id).eq("status","accepted").order("created_at",{ascending:false}).limit(1);
  const trainerId=!accepted.error&&accepted.data?.[0]?.trainer_user_id||null;
  const plan={...assessment.target_plan,current_weight_kg:assessment.weight_kg};
  const {data:assessmentRow,error:assessmentError}=await db.from("vii_client_bmi_assessments").insert({user_id:currentUser.id,age:assessment.age,height_cm:assessment.height_cm,weight_kg:assessment.weight_kg,bmi:assessment.bmi,bmi_category:assessment.bmi_category,activity_level:assessment.activity_level,fitness_goal:assessment.fitness_goal,notes:assessment.notes,reference_min_weight_kg:assessment.reference_min_weight_kg,reference_max_weight_kg:assessment.reference_max_weight_kg}).select("id").single();
  if(assessmentError){notice("bmiNotice","Could not save assessment history: "+errText(assessmentError)+". Run the latest VII BMI SQL setup.",true);return;}
  const status=trainerId?"awaiting_trainer":"self_guided";
  const {error:targetError}=await db.from("vii_client_fitness_targets").insert({assessment_id:assessmentRow.id,client_user_id:currentUser.id,assigned_trainer_user_id:trainerId,plan,status});
  if(targetError){notice("bmiNotice","Assessment saved, but the target sheet could not be saved: "+errText(targetError)+". Run the latest VII BMI SQL setup.",true);return;}
  const {error:profileError}=await db.from("vii_client_bmi_profiles").upsert({user_id:currentUser.id,age:assessment.age,height_cm:assessment.height_cm,weight_kg:assessment.weight_kg,bmi:assessment.bmi,bmi_category:assessment.bmi_category,activity_level:assessment.activity_level,fitness_goal:assessment.fitness_goal,reference_min_weight_kg:assessment.reference_min_weight_kg,reference_max_weight_kg:assessment.reference_max_weight_kg,notes:assessment.notes,updated_at:new Date().toISOString()},{onConflict:"user_id"});
  if(profileError){notice("bmiNotice","Your assessment and target were saved, but latest profile could not be updated: "+errText(profileError),true);return;}
  renderClientTargetPlan(plan,status);notice("bmiNotice",trainerId?"Your BMI assessment is saved. Your preliminary target sheet is ready and your connected trainer can review it.":"Your BMI assessment and personalised starter target sheet have been saved.");toast("BMI assessment and target sheet saved.");await loadClientBmiProfile();
}
async function loadTrainerClientTargets(){
  if(!isVerifiedTrainer())return;const {data,error}=await db.from("vii_client_fitness_targets").select("id,client_user_id,plan,status,trainer_notes,created_at").eq("assigned_trainer_user_id",currentUser.id).order("created_at",{ascending:false}).limit(100);
  if(error){$("trainerClientTargets").textContent=errText(error);return;}
  $("trainerClientTargets").innerHTML=(data||[]).map(t=>`<article class="target-review-card"><div class="data-row"><div><b>${safeText(t.plan?.title||"Client fitness target")}</b><small>Client: ${safeText(t.client_user_id)} · ${new Date(t.created_at).toLocaleDateString()}</small></div><span class="status-pill">${safeText(t.status.replaceAll("_"," "))}</span></div><p class="muted">Current: ${safeText(t.plan?.current_weight_kg??"—")} kg · Suggested target: ${safeText(t.plan?.target_weight_kg??"Fitness focus")} · ${safeText(t.plan?.timeline_weeks??8)} weeks</p><label>Trainer feedback<textarea id="targetNote-${t.id}" rows="2">${safeText(t.trainer_notes||"")}</textarea></label><div class="quick-actions"><button class="btn btn-primary" data-target-review="approved" data-id="${t.id}">Approve target</button><button class="btn btn-outline" data-target-review="revision_requested" data-id="${t.id}">Request changes</button></div></article>`).join("")||"No client target sheets shared with you yet.";
}
async function reviewClientTarget(id,status){if(!isVerifiedTrainer())return;const notes=$("targetNote-"+id)?.value.trim()||"";const {error}=await db.from("vii_client_fitness_targets").update({status,trainer_notes:notes,reviewed_by:currentUser.id,reviewed_at:new Date().toISOString()}).eq("id",id).eq("assigned_trainer_user_id",currentUser.id);if(error){toast("Could not update target: "+errText(error),true);return;}toast(status==="approved"?"Target sheet approved.":"Feedback sent to client.");await loadTrainerClientTargets();}
function printClientTargetSheet(){const panel=$("bmiTargetSheet");if(!panel||panel.classList.contains("hidden")){toast("Save or calculate your BMI assessment first.",true);return;}const w=window.open("","_blank","width=900,height=700");if(!w){toast("Allow pop-ups to download your target sheet.",true);return;}const content=panel.cloneNode(true);content.classList.remove("hidden");w.document.write(`<!doctype html><html><head><title>VII Personal Fitness Target Sheet</title><style>body{font:15px Arial;color:#172016;padding:32px;max-width:850px;margin:auto}h3{font-size:24px}small{color:#526052}.target-metrics,.target-plan-grid{display:flex;gap:22px;margin:22px 0}.target-metrics>div,.target-plan-grid>div{flex:1;padding:15px;border:1px solid #ccd5c6;border-radius:10px}li{margin:9px 0}.target-safety{font-size:12px;color:#596459;border-top:1px solid #ddd;padding-top:15px}.status-pill{font-size:11px}button{display:none}</style></head><body>${content.outerHTML}<script>window.onload=()=>window.print()<\/script></body></html>`);w.document.close();}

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
async function saveProfile(){if(!currentUser)return;const update={full_name:$("profileName").value.trim(),phone:$("profilePhone").value.trim(),country:$("profileCountry").value.trim(),city:$("profileCity").value.trim()};const {error:pErr}=await db.from("profiles").update(update).eq("id",currentUser.id);if(pErr){toast("Profile update failed: "+errText(pErr),true);return;}if(trainerProfile){if($("profilePublic").checked&&!isVerifiedTrainer()){toast("Your profile can become public only after VII verification.",true);return;}const fields={full_name:update.full_name,country:update.country,city:update.city,profile_photo:$("profilePhoto").value.trim()||null,bio:$("profileBio").value.trim(),biography:$("profileBio").value.trim(),public_bio:$("profileBio").value.trim(),current_gym:$("profileGym").value.trim(),experience_years:Number($("profileExperience").value||0),specialisations:parseList($("profileSpecialisations").value),public_specialisations:parseList($("profileSpecialisations").value),public_profile_slug:$("profileSlug").value.trim()||null,is_public:$("profilePublic").checked&&isVerifiedTrainer()};const {error}=await db.from("trainer_profiles").update(fields).eq("user_id",currentUser.id);if(error){toast("Basic profile saved; trainer profile update failed: "+errText(error),true);return;}}await refreshSession();toast("Profile saved.");}
async function loadClients(){if(!currentUser||!isTrainer())return;const {data,error}=await db.from("clients").select("id,user_id,full_name,email,phone,start_date,client_status,created_at").eq("trainer_id",currentUser.id).order("created_at",{ascending:false});if(error){$("clientList").textContent=errText(error);return;}clientCache=data||[];$("clientList").innerHTML=clientCache.length?clientCache.map(c=>`<div class="data-row"><div><b>${safeText(c.full_name)}</b><small>${safeText(c.email||c.phone||"No contact")} · ${safeText(c.start_date||"")}</small></div><span class="status-pill">${safeText(c.client_status||"active")}</span></div>`).join(""):"No clients yet. Client enrolments accepted by you will appear here.";["sessionClient","workoutClient","dietClient"].forEach(id=>$(id).innerHTML='<option value="">Select client</option>'+clientCache.map(c=>`<option value="${safeText(c.id)}">${safeText(c.full_name)}</option>`).join(""));}
async function addClient(){if(!currentUser)return;const full_name=$("clientName").value.trim();if(!full_name){toast("Enter client name.",true);return;}const {error}=await db.from("clients").insert({trainer_id:currentUser.id,full_name,email:$("clientEmail").value.trim()||null,phone:$("clientPhone").value.trim()||null,start_date:$("clientStart").value||today,client_status:"active"});if(error){toast(errText(error),true);return;}$("clientName").value="";$("clientEmail").value="";$("clientPhone").value="";toast("Client added.");await loadClients();await loadOverviewCounts();}
async function loadSessions(){if(!currentUser)return;await loadClients();const {data,error}=await db.from("pt_sessions").select("id,client_id,session_date,duration_minutes,session_status,notes").eq("trainer_id",currentUser.id).order("session_date",{ascending:false}).limit(100);if(error){$("sessionList").textContent=errText(error);return;}$("sessionList").innerHTML=(data||[]).map(s=>{const c=clientCache.find(x=>x.id===s.client_id);return `<div class="data-row"><div><b>${safeText(c?.full_name||"Client")}</b><small>${safeText(s.session_date)} · ${safeText(s.duration_minutes||0)} min · ${safeText(s.notes||"")}</small></div><span class="status-pill">${safeText(s.session_status||"recorded")}</span></div>`}).join("")||"No PT sessions recorded.";}
async function addSession(){const client_id=$("sessionClient").value;if(!client_id){toast("Select a client first.",true);return;}const {error}=await db.from("pt_sessions").insert({trainer_id:currentUser.id,client_id,session_date:$("sessionDate").value||today,duration_minutes:Number($("sessionDuration").value||60),session_status:$("sessionStatus").value,notes:$("sessionNotes").value.trim()});if(error){toast(errText(error),true);return;}toast("PT session saved.");$("sessionNotes").value="";await loadSessions();await loadOverviewCounts();}
async function addWorkout(){const client_id=$("workoutClient").value,title=$("workoutTitle").value.trim();if(!client_id||!title){toast("Select a client and enter a title.",true);return;}const {error}=await db.from("workout_programmes").insert({trainer_id:currentUser.id,client_id,title,description:$("workoutDescription").value.trim(),start_date:$("workoutStart").value||today,end_date:$("workoutEnd").value||null});if(error){toast(errText(error),true);return;}toast("Workout programme saved.");$("workoutTitle").value="";$("workoutDescription").value="";}
async function addDiet(){const client_id=$("dietClient").value,plan_title=$("dietTitle").value.trim();if(!client_id||!plan_title){toast("Select a client and enter a plan title.",true);return;}const {error}=await db.from("diet_plans").insert({user_id:currentUser.id,trainer_id:currentUser.id,client_id,plan_title,calorie_target:Number($("dietCalories").value||0),protein_target_g:Number($("dietProtein").value||0),notes:$("dietDetails").value.trim(),details:{description:$("dietDetails").value.trim()},is_active:true});if(error){toast(errText(error),true);return;}toast("Diet plan saved.");$("dietTitle").value="";$("dietDetails").value="";}
async function loadReviews(){if(!currentUser)return;const {data,error}=await db.from("vii_client_reviews").select("*").eq("trainer_user_id",currentUser.id).eq("status","approved").order("created_at",{ascending:false}).limit(50);$("reviewList").innerHTML=error?`<div class="muted">${safeText(errText(error))}</div>`:(data||[]).map(r=>`<div class="data-row"><div><b>${"★".repeat(Number(r.rating)||0)}</b><small>${safeText(r.review_text)}</small></div><span class="status-pill">APPROVED</span></div>`).join("")||"No approved reviews yet.";}
async function loadTrainerEnrolments(){if(!currentUser)return;const {data,error}=await db.from("vii_client_enrolment_requests").select("*").eq("trainer_user_id",currentUser.id).order("created_at",{ascending:false});if(error){$("trainerEnrolments").textContent=errText(error);return;}$("trainerEnrolments").innerHTML=(data||[]).map(r=>`<div class="data-row"><div><b>${safeText(r.client_name||"VII Client")}</b><small>${safeText(r.client_email||r.client_user_id)} · ${safeText(r.message||"")} · ${safeText(r.created_at||"")}</small></div><span class="status-pill">${safeText(r.status)}</span>${r.status==="pending"?`<button class="btn btn-primary" data-enrol-action="accepted" data-id="${r.id}">Accept</button><button class="btn btn-quiet" data-enrol-action="rejected" data-id="${r.id}">Reject</button>`:""}</div>`).join("")||"No enrolment requests yet.";}
async function processEnrolment(id,decision){const {error}=await db.rpc("vii_trainer_process_enrolment",{p_request_id:id,p_decision:decision});if(error){toast(errText(error),true);return;}toast(`Enrolment ${decision}.`);await loadTrainerEnrolments();await loadClients();await loadOverviewCounts();}
async function loadMyEnrolments(){if(!currentUser)return;const {data,error}=await db.from("vii_client_enrolment_requests").select("*").eq("client_user_id",currentUser.id).order("created_at",{ascending:false});if(error){$("myEnrolments").textContent=errText(error);return;}const ids=(data||[]).map(x=>x.trainer_user_id);let names={};if(ids.length){const t=await db.from("vii_public_trainers_v2").select("user_id,full_name,vii_id,vii_trainer_id").in("user_id",ids);(t.data||[]).forEach(x=>names[x.user_id]=x);}$("myEnrolments").innerHTML=(data||[]).map(r=>`<div class="data-row"><div><b>${safeText(names[r.trainer_user_id]?.full_name||"VII Trainer")}</b><small>${safeText(names[r.trainer_user_id]?.vii_id||names[r.trainer_user_id]?.vii_trainer_id||"")} · ${safeText(r.created_at||"")}</small></div><span class="status-pill">${safeText(r.status)}</span></div>`).join("")||"You have not requested enrolment with a trainer yet. Explore Find Trainers.";}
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
function challengeDayForDate(dateValue, challenge){
  const a=new Date((challenge.start_date||today)+"T00:00:00Z");
  const b=new Date(dateValue+"T00:00:00Z");
  return Math.floor((b-a)/86400000)+1;
}
function dateFromLog(log){return String(log.log_date||"").slice(0,10);}
function longestCheckinStreak(logs){
  const dates=[...new Set(logs.map(dateFromLog).filter(Boolean))].sort();
  let best=0,run=0,prev=null;
  for(const d of dates){const n=new Date(d+"T00:00:00Z");const next=prev?Math.round((n-prev)/86400000):0;run=prev&&next===1?run+1:1;best=Math.max(best,run);prev=n;}
  return best;
}
function currentCheckinStreak(logs){
  const dates=new Set(logs.map(dateFromLog));let cursor=new Date(today+"T00:00:00Z");
  if(!dates.has(today)){cursor.setUTCDate(cursor.getUTCDate()-1);if(!dates.has(cursor.toISOString().slice(0,10)))return 0;}
  let count=0;while(dates.has(cursor.toISOString().slice(0,10))){count++;cursor.setUTCDate(cursor.getUTCDate()-1);}return count;
}
function renderChallengeBadges(logs,challenge,stageCounts){
  const loggedDays=new Set(logs.map(x=>challengeDayForDate(dateFromLog(x),challenge)));
  const maxStreak=longestCheckinStreak(logs);
  const elapsed=Math.max(0,Math.min(90,Math.floor((new Date(today+"T00:00:00Z")-new Date((challenge.start_date||today)+"T00:00:00Z"))/86400000)+1));
  const allStages=stageCounts.every(n=>n>=24);
  const items=[
    [7,"7-Day Warrior","Log your Day 7 check-in.",loggedDays.has(7)],
    [14,"14-Day Streak","Build a 14-day consecutive check-in streak.",maxStreak>=14],
    [21,"Discipline Badge","Build a 21-day consecutive check-in streak.",maxStreak>=21],
    [30,"30-Day Finisher","Complete at least 24 check-ins in Starter.",elapsed>=30&&stageCounts[0]>=24],
    [45,"Halfway Hero","Log your Day 45 check-in.",loggedDays.has(45)],
    [60,"60-Day Champion","Complete at least 24 check-ins in Warrior.",elapsed>=60&&stageCounts[1]>=24],
    [75,"Final Push","Log your Day 75 check-in.",loggedDays.has(75)],
    [90,"Transformation Legend","Log Day 90 and reach 80% in all three stages.",elapsed>=90&&loggedDays.has(90)&&allStages]
  ];
  $("challengeBadges").innerHTML=items.map(x=>`<div class="achievement-badge ${x[3]?"earned":""}"><div class="badge-symbol">${x[3]?"✦":"◇"}</div><b>${safeText(x[1])}</b><small>${safeText(x[2])}</small><span class="badge-state">${x[3]?"UNLOCKED":"LOCKED"}</span></div>`).join("");
  $("badgeCount").textContent=`${items.filter(x=>x[3]).length} / 8 UNLOCKED`;
}
async function startChallenge(){
  if(!currentUser){openAuth("login");return;}
  const {data,error}=await db.from("vii_challenge_entries").select("*").eq("user_id",currentUser.id).order("created_at",{ascending:false}).limit(1).maybeSingle();
  if(error){toast(errText(error),true);return;}
  if(data){await loadChallengeHistory(data);toast("Challenge loaded.");return;}
  const {data:created,error:insertError}=await db.from("vii_challenge_entries").insert({user_id:currentUser.id,start_date:today,status:"active",goal:"90-day transformation"}).select("*").single();
  if(insertError){toast(errText(insertError),true);return;}
  toast("90-day challenge started.");await loadChallengeHistory(created);
}
async function loadChallengeHistory(challenge){
  const start=new Date((challenge.start_date||today)+"T00:00:00Z");
  const elapsed=Math.max(1,Math.min(90,Math.floor((new Date(today+"T00:00:00Z")-start)/86400000)+1));
  $("challengeState").textContent=`Challenge started ${challenge.start_date||today}. Your daily record is private to your account.`;
  $("challengeDayLabel").textContent=`Day ${elapsed} / 90`;
  $("challengeProgressBar").style.width=`${elapsed/90*100}%`;
  const {data,error}=await db.from("vii_challenge_daily_logs").select("*").eq("challenge_id",challenge.id).eq("user_id",currentUser.id).order("log_date",{ascending:false}).limit(90);
  if(error){$("challengeHistory").textContent=errText(error);return;}
  const logs=data||[];window.currentChallenge=challenge;window.currentChallengeLogs=logs;
  const stageCounts=[0,0,0];
  logs.forEach(x=>{const d=challengeDayForDate(dateFromLog(x),challenge);if(d>=1&&d<=30)stageCounts[0]++;else if(d>=31&&d<=60)stageCounts[1]++;else if(d>=61&&d<=90)stageCounts[2]++;});
  const total=logs.length,streak=currentCheckinStreak(logs),consistency=Math.round(total/Math.max(1,elapsed)*100);
  $("challengeStreak").textContent=`${streak} day${streak===1?"":"s"}`;
  $("challengeCheckins").textContent=`${total} / 90`;
  $("challengeConsistency").textContent=`${Math.min(100,consistency)}%`;
  $("challengeStage").textContent=elapsed<=30?"STARTER":elapsed<=60?"WARRIOR":"ELITE";
  const ids=["stageStarter","stageWarrior","stageElite"],countIds=["stageStarterCount","stageWarriorCount","stageEliteCount"],barIds=["stageStarterBar","stageWarriorBar","stageEliteBar"];
  stageCounts.forEach((n,i)=>{$(countIds[i]).textContent=`${n} / 24 days`;$(barIds[i]).style.width=`${Math.min(100,n/24*100)}%`;$(ids[i]).classList.toggle("active",i===Math.min(2,Math.floor((elapsed-1)/30)));});
  renderChallengeBadges(logs,challenge,stageCounts);
  $("challengeHistory").innerHTML=logs.map(x=>{
    const details=[x.workout_completed?"Workout completed":(x.workout_notes==="Planned rest day"?"Planned rest day":"Workout not completed"),`Water ${safeText(x.water_litres??"—")} L`,x.steps!=null?`${safeText(x.steps)} steps`:null,x.calories_burned!=null?`${safeText(x.calories_burned)} kcal burned`:null,x.mood?`Mood: ${safeText(x.mood)}`:null].filter(Boolean).join(" · ");
    return `<div class="history-row"><div><b>${safeText(x.log_date)}</b><small>${details}</small></div><b>${x.weight_kg!=null?safeText(x.weight_kg)+" kg":"—"}</b></div>`;
  }).join("")||"No daily entries yet. Start with one honest check-in.";
  const todayLog=logs.find(x=>dateFromLog(x)===$("logDate").value);
  if(todayLog){
    $("logWeight").value=todayLog.weight_kg??"";$("logWater").value=todayLog.water_litres??"";
    $("logCaloriesIn").value=todayLog.calories_consumed??"";$("logCaloriesOut").value=todayLog.calories_burned??"";$("logSteps").value=todayLog.steps??"";
    $("logWorkout").value=todayLog.workout_notes==="Planned rest day"?"rest":String(!!todayLog.workout_completed);
    $("logDiet").value=todayLog.diet_followed==null?"":String(!!todayLog.diet_followed);$("logMood").value=todayLog.mood||"";$("logNotes").value=todayLog.notes||"";
  }
}
async function saveChallengeLog(){
  if(!currentUser){openAuth("login");return;}
  if(!window.currentChallenge){toast("Click Start / Resume first.",true);return;}
  const logDate=$("logDate").value||today,day=challengeDayForDate(logDate,window.currentChallenge);
  if(day<1||day>90){toast("Choose a date within your 90-day challenge.",true);return;}
  const numberOrNull=id=>$(id).value===""?null:Number($(id).value);
  const workoutValue=$("logWorkout").value;
  const dietValue=$("logDiet").value;
  const payload={
    challenge_id:window.currentChallenge.id,user_id:currentUser.id,log_date:logDate,
    weight_kg:numberOrNull("logWeight"),water_litres:numberOrNull("logWater"),
    calories_consumed:numberOrNull("logCaloriesIn"),calories_burned:numberOrNull("logCaloriesOut"),
    steps:numberOrNull("logSteps"),mood:$("logMood").value||null,
    workout_completed:workoutValue==="true",workout_notes:workoutValue==="rest"?"Planned rest day":null,
    diet_followed:dietValue===""?null:dietValue==="true",notes:$("logNotes").value.trim()
  };
  for(const key of ["weight_kg","water_litres","calories_consumed","calories_burned","steps"]){if(payload[key]!=null&&(!Number.isFinite(payload[key])||payload[key]<0)){toast("Please enter valid non-negative numbers.",true);return;}}
  const {error}=await db.from("vii_challenge_daily_logs").upsert(payload,{onConflict:"challenge_id,log_date"});
  if(error){toast(errText(error),true);return;}
  toast("Daily check-in saved.");await loadChallengeHistory(window.currentChallenge);
}
function wrapCanvasText(ctx,text,x,y,maxWidth,lineHeight,maxLines=3){
  const words=String(text||"").split(/\s+/);let line="",lines=0;
  for(const word of words){const test=line?line+" "+word:word;if(ctx.measureText(test).width>maxWidth&&line){ctx.fillText(line,x,y);line=word;y+=lineHeight;lines++;if(lines>=maxLines-1)break;}else line=test;}
  if(line){ctx.fillText(line,x,y);}
}
function createChallengeStory(){
  if(!window.currentChallenge){toast("Start / resume your challenge first.",true);return false;}
  const date=$("logDate").value||today,log=(window.currentChallengeLogs||[]).find(x=>dateFromLog(x)===date);
  if(!log){toast("Save this date's check-in before creating its story card.",true);return false;}
  const canvas=$("challengeStoryCanvas"),ctx=canvas.getContext("2d"),day=challengeDayForDate(date,window.currentChallenge);
  const gradient=ctx.createLinearGradient(0,0,1080,1350);gradient.addColorStop(0,"#101810");gradient.addColorStop(.55,"#080c09");gradient.addColorStop(1,"#1b2815");ctx.fillStyle=gradient;ctx.fillRect(0,0,1080,1350);
  ctx.strokeStyle="#33452b";ctx.lineWidth=2;ctx.strokeRect(54,54,972,1242);
  ctx.fillStyle="#c5ff62";ctx.font="700 42px Arial";ctx.fillText("VII",92,132);
  ctx.fillStyle="#aab7a5";ctx.font="600 18px Arial";ctx.fillText("GLOBAL FITNESS JOURNEY",92,170);
  ctx.fillStyle="#f2f7ed";ctx.font="700 76px Arial";ctx.fillText(`DAY ${day}`,92,310);
  ctx.fillStyle="#c5ff62";ctx.font="700 30px Arial";ctx.fillText(day<=30?"STARTER STAGE":day<=60?"WARRIOR STAGE":"ELITE STAGE",96,365);
  ctx.fillStyle="#edf4e8";ctx.font="600 28px Arial";ctx.fillText("TODAY'S PROGRESS",92,485);
  const metrics=[["STEPS",log.steps??"—"],["KCAL BURNED",log.calories_burned??"—"],["KCAL INTAKE",log.calories_consumed??"—"],["WATER",log.water_litres!=null?`${log.water_litres} L`:"—"]];
  metrics.forEach((m,i)=>{const x=92+(i%2)*455,y=535+Math.floor(i/2)*190;ctx.fillStyle="#121b12";ctx.fillRect(x,y,410,145);ctx.strokeStyle="#3b5030";ctx.strokeRect(x,y,410,145);ctx.fillStyle="#aab7a5";ctx.font="600 19px Arial";ctx.fillText(m[0],x+28,y+42);ctx.fillStyle="#c5ff62";ctx.font="700 48px Arial";ctx.fillText(String(m[1]),x+28,y+105);});
  ctx.fillStyle="#eaf3e4";ctx.font="600 25px Arial";ctx.fillText(`WORKOUT: ${log.workout_notes==="Planned rest day"?"REST DAY":log.workout_completed?"COMPLETED":"NOT COMPLETED"}`,92,975);
  ctx.fillText(`MOOD: ${(log.mood||"NOT RECORDED").toUpperCase()}`,92,1030);
  const streak=currentCheckinStreak(window.currentChallengeLogs||[]);ctx.fillStyle="#c5ff62";ctx.font="700 38px Arial";ctx.fillText(`${streak}-DAY CURRENT STREAK`,92,1130);
  ctx.fillStyle="#aab7a5";ctx.font="500 21px Arial";ctx.fillText("CONSISTENCY IS BUILT ONE DAY AT A TIME.",92,1210);
  ctx.fillStyle="#71816d";ctx.font="500 17px Arial";ctx.fillText("VII • YOUR JOURNEY. YOUR RECORD.",92,1260);
  $("storyPreview").classList.remove("hidden");$("shareStory").disabled=false;return true;
}
async function shareChallengeStory(){
  const canvas=$("challengeStoryCanvas");if(!canvas||$("storyPreview").classList.contains("hidden")){toast("Create your story card first.",true);return;}
  const blob=await new Promise(resolve=>canvas.toBlob(resolve,"image/png"));if(!blob){toast("Could not create the story image.",true);return;}
  const file=new File([blob],"VII-Daily-Progress.png",{type:"image/png"});
  if(navigator.canShare?.({files:[file]})&&navigator.share){try{await navigator.share({files:[file],title:"My VII fitness progress",text:"My VII 90-day transformation progress."});return;}catch(e){if(e.name==="AbortError")return;}}
  const url=URL.createObjectURL(blob),a=document.createElement("a");a.href=url;a.download="VII-Daily-Progress.png";a.click();setTimeout(()=>URL.revokeObjectURL(url),1000);toast("Story card downloaded. You can share it on WhatsApp or Instagram.");
}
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
  const targetReview=e.target.closest("[data-target-review]");if(targetReview){await reviewClientTarget(targetReview.dataset.id,targetReview.dataset.targetReview);return;}
  const cert=e.target.closest("[data-certificate]");if(cert){await viewCertificate(cert.dataset.certificate);return;}
  const mod=e.target.closest("[data-review-moderate]");if(mod){await moderateReview(mod.dataset.id,mod.dataset.reviewModerate);return;}
});
$("loginOpen").onclick=()=>openAuth("login");$("signupOpen").onclick=()=>openAuth("signup","client");$("ctaJoin").onclick=()=>openAuth("signup","client");$("menuToggle").onclick=()=>$ ("mainNav").classList.toggle("open");
$("authForm").addEventListener("submit",async e=>{e.preventDefault();const email=$("authEmail").value.trim(),password=$("authPassword").value;$("authSubmit").disabled=true;try{if(authMode==="signup"){const accountType=$("authAccountType").value;const {data,error}=await db.auth.signUp({email,password,options:{data:{full_name:$("authName").value.trim(),account_type:accountType},emailRedirectTo:location.origin+location.pathname}});if(error)throw error;if(data.session){closeAuth();await refreshSession();setView("workspace");if(accountType==="trainer")setTimeout(()=>switchTab("application"),200);toast("Account created.");if(pendingEnrolmentTarget){const target=pendingEnrolmentTarget;pendingEnrolmentTarget=null;await requestEnrolment(target.trainerUserId,target.trainerProfileId);}}else notice("authMessage",`Account created as ${accountType}. Check your email to confirm, then log in.`);}else{const {error}=await db.auth.signInWithPassword({email,password});if(error)throw error;closeAuth();await refreshSession();setView("workspace");await openWorkspace();toast("Welcome to VII.");if(pendingEnrolmentTarget){const target=pendingEnrolmentTarget;pendingEnrolmentTarget=null;await requestEnrolment(target.trainerUserId,target.trainerProfileId);}}}catch(err){notice("authMessage",errText(err),true);}finally{$("authSubmit").disabled=false;}});
$("forgotPassword").onclick=async()=>{const email=$("authEmail").value.trim();if(!email){notice("authMessage","Enter your email address first.",true);return;}const {error}=await db.auth.resetPasswordForEmail(email,{redirectTo:location.origin+location.pathname});if(error)notice("authMessage",errText(error),true);else notice("authMessage","Password reset email sent. Check your inbox.");};
$("calculateBmi").onclick=calculateClientBMI;$("saveBmi").onclick=saveClientBmiProfile;$("printTargetSheet").onclick=printClientTargetSheet;$("reloadClientTargets").onclick=loadTrainerClientTargets;
$("logoutBtn").onclick=logout;$("saveProfile").onclick=saveProfile;$("submitApplication").onclick=submitApplication;$("addClient").onclick=addClient;$("reloadClients").onclick=loadClients;$("addSession").onclick=addSession;$("reloadSessions").onclick=loadSessions;$("addWorkout").onclick=addWorkout;$("addDiet").onclick=addDiet;$("reloadReviews").onclick=loadReviews;$("reloadEnrolments").onclick=loadTrainerEnrolments;$("reloadMyEnrolments").onclick=loadMyEnrolments;$("submitClientReview").onclick=submitClientReview;
$("reloadApplications").onclick=loadAdminDashboard;$("reloadTrainers").onclick=loadAdminTrainers;$("reloadAdminClients").onclick=loadAdminClients;$("reloadAdminEnrolments").onclick=loadAdminEnrolments;$("reloadAdminReviews").onclick=loadAdminReviews;$("searchTrainers").onclick=loadDirectory;$("refreshDirectory").onclick=loadDirectory;$("startChallenge").onclick=startChallenge;$("saveChallengeLog").onclick=saveChallengeLog;$("generateStory").onclick=createChallengeStory;$("shareStory").onclick=shareChallengeStory;
$("year").textContent=new Date().getFullYear();$("logDate").value=today;$("sessionDate").value=today;$("clientStart").value=today;$("workoutStart").value=today;
db.auth.onAuthStateChange((_event,session)=>{currentUser=session?.user||null;setTimeout(()=>refreshSession().catch(console.error),0);});
refreshSession().catch(console.error);
