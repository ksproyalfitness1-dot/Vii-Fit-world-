from pathlib import Path
from PIL import Image
import zipfile, re, shutil
base=Path('/mnt/data/vii_homepage_services')
# Make three local editorial crops from the generated triptych.
im=Image.open('/mnt/data/a_wide_cinematic_modern_fitness_health_promotion.png').convert('RGB')
w,h=im.size
crops=[(0,0,430,h),(405,0,1015,h),(990,0,w,h)]
for i,box in enumerate(crops,1):
    crop=im.crop(box)
    crop.save(base/f'vii-home-service-{i}.webp','WEBP',quality=86,method=6)
htmlp=base/'index.html'
html=htmlp.read_text(encoding='utf-8')
# Add the page-specific section stylesheet after the official palette refinement.
link='<link rel="stylesheet" href="vii-homepage-official-navy-lemon.css">'
assert link in html
html=html.replace(link,link+'\n<link rel="stylesheet" href="vii-homepage-services.css">',1)
anchor=''' </section>\n <section class="legacy-career-band">'''
assert anchor in html
sections=''' </section>
 <section class="vii-home-transform wrap" aria-labelledby="viiTransformTitle">
  <div class="vii-home-section-head"><div><span class="vii-home-eyebrow">REAL PROGRESS · PERSONAL JOURNEYS</span><h2 id="viiTransformTitle">Every journey has a <em>stronger chapter.</em></h2><p>Training, consistency and the right guidance can help make progress visible.</p></div><span class="vii-section-index">01 / TRANSFORM</span></div>
  <div class="vii-transform-grid">
   <article class="vii-transform-card"><img src="vii-home-service-1.webp" alt="Fitness journey in a modern gym" loading="lazy"><div class="vii-transform-copy"><span>STRENGTH &amp; CONFIDENCE</span><h3>Start where you are.</h3><p>Build healthy routines around your own goals.</p></div></article>
   <article class="vii-transform-card"><img src="vii-home-service-2.webp" alt="Personal trainer guiding a client through strength training" loading="lazy"><div class="vii-transform-copy"><span>COACHING &amp; CONSISTENCY</span><h3>Progress with guidance.</h3><p>Work with a professional who understands your goals.</p></div></article>
   <article class="vii-transform-card"><img src="vii-home-service-3.webp" alt="Nutrition consultation with a qualified professional" loading="lazy"><div class="vii-transform-copy"><span>NUTRITION &amp; WELLNESS</span><h3>Make informed choices.</h3><p>Build sustainable habits with suitable expert support.</p></div></article>
  </div>
  <p class="vii-image-disclaimer">Illustrative imagery. Member transformation stories and photographs will be published only with the member’s permission.</p>
 </section>
 <section class="vii-home-services">
  <div class="wrap">
   <div class="vii-home-section-head"><div><span class="vii-home-eyebrow">ONE NETWORK · MORE WAYS TO GROW</span><h2>Find the right <em>fitness support.</em></h2><p>Explore the people and places that can support your next step.</p></div><span class="vii-section-index">02 / DISCOVER</span></div>
   <div class="vii-service-grid">
    <article class="vii-service-card"><div class="vii-service-icon">⌂</div><span>GYM &amp; FITNESS SPACES</span><h3>Find your training environment.</h3><p>Discover fitness communities and connect with professionals in your area as the VII network expands.</p><a href="#directory" data-go="directory">Explore the VII network <b>↗</b></a></article>
    <article class="vii-service-card"><div class="vii-service-icon">✳</div><span>NUTRITION CONSULTATION</span><h3>Build better everyday habits.</h3><p>Connect with suitable fitness professionals for nutrition-focused guidance aligned with your goals.</p><a href="#directory" data-go="directory">Discover professionals <b>↗</b></a></article>
    <article class="vii-service-card"><div class="vii-service-icon">↗</div><span>TRAINING CONSULTATION</span><h3>Get a plan with purpose.</h3><p>Explore trainer profiles, specialisations and professional backgrounds before you connect.</p><a href="#directory" data-go="directory">Find an expert trainer <b>↗</b></a></article>
   </div>
   <div class="vii-service-note"><span class="vii-note-dot"></span><p>VII directory listings are based on public profiles approved for display. Consultation requests and gym discovery can expand as those services become available in the network.</p></div>
  </div>
 </section>
 <section class="legacy-career-band">'''
html=html.replace(anchor,sections,1)
htmlp.write_text(html,encoding='utf-8')
css=r'''/* VII homepage discovery and transformation sections — restrained navy / blue / lemon. */
#page-home .vii-home-transform{padding:66px 0 58px}
#page-home .vii-home-section-head{display:flex;align-items:end;justify-content:space-between;gap:22px;margin:0 0 24px}
#page-home .vii-home-eyebrow{display:inline-block;color:#cddd75;font:700 9px 'Space Grotesk',sans-serif;letter-spacing:1.8px;margin-bottom:12px}
#page-home .vii-home-section-head h2{margin:0;color:#f2f6fc;font:800 clamp(28px,3.2vw,42px)/1.08 'Manrope',sans-serif;letter-spacing:-.045em}
#page-home .vii-home-section-head h2 em{font-style:normal;color:#d9ed62}
#page-home .vii-home-section-head p{margin:10px 0 0;color:#aebed1;font-size:12px;line-height:1.7;max-width:560px}
#page-home .vii-section-index{color:#8da5c0;font:700 8px 'Space Grotesk';letter-spacing:1.7px;white-space:nowrap;padding-bottom:5px}
#page-home .vii-transform-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px}
#page-home .vii-transform-card{position:relative;min-height:290px;overflow:hidden;border-radius:18px;border:1px solid rgba(151,184,220,.24);background:#101f34;box-shadow:0 16px 36px rgba(0,0,0,.18),inset 0 1px rgba(255,255,255,.1);isolation:isolate;transition:transform .28s,border-color .28s,box-shadow .28s}
#page-home .vii-transform-card:hover{transform:translateY(-4px);border-color:rgba(217,237,98,.48);box-shadow:0 22px 42px rgba(0,0,0,.24),0 0 22px rgba(133,166,203,.08)}
#page-home .vii-transform-card img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;z-index:-2;transition:transform .65s ease;filter:saturate(.82) contrast(.98)}
#page-home .vii-transform-card:hover img{transform:scale(1.035)}
#page-home .vii-transform-card:after{content:"";position:absolute;inset:25% 0 0;z-index:-1;background:linear-gradient(0deg,rgba(7,18,33,.97),rgba(7,18,33,.68) 44%,transparent)}
#page-home .vii-transform-copy{position:absolute;left:19px;right:18px;bottom:18px}
#page-home .vii-transform-copy span,#page-home .vii-service-card>span{color:#d9ed62;font:700 8px 'Space Grotesk';letter-spacing:1.45px}
#page-home .vii-transform-copy h3{margin:8px 0 5px;color:#f5f8fd;font:750 19px 'Manrope'}
#page-home .vii-transform-copy p{margin:0;color:#c2d0e0;font-size:10px;line-height:1.6}
#page-home .vii-image-disclaimer{margin:12px 0 0;color:#8498b0;font-size:9px;line-height:1.5}
#page-home .vii-home-services{padding:62px 0 66px;background:linear-gradient(180deg,rgba(15,31,52,.72),rgba(9,21,38,.68));border-top:1px solid rgba(151,184,220,.14);border-bottom:1px solid rgba(151,184,220,.14)}
#page-home .vii-service-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:15px}
#page-home .vii-service-card{min-height:238px;padding:22px 21px 19px;border:1px solid rgba(151,184,220,.24);border-radius:17px;background:linear-gradient(145deg,rgba(24,48,77,.68),rgba(11,26,46,.76));box-shadow:inset 0 1px rgba(255,255,255,.08);backdrop-filter:blur(15px);transition:transform .25s,border-color .25s,background .25s}
#page-home .vii-service-card:hover{transform:translateY(-3px);border-color:rgba(217,237,98,.42);background:linear-gradient(145deg,rgba(29,56,88,.76),rgba(12,28,49,.82))}
#page-home .vii-service-icon{display:grid;place-items:center;width:39px;height:39px;margin-bottom:17px;border-radius:12px;color:#d9ed62;font-size:21px;background:rgba(217,237,98,.09);border:1px solid rgba(217,237,98,.2)}
#page-home .vii-service-card h3{margin:9px 0 8px;color:#f1f5fb;font:750 17px/1.25 'Manrope'}
#page-home .vii-service-card p{min-height:52px;margin:0 0 16px;color:#aebed1;font-size:10px;line-height:1.7}
#page-home .vii-service-card a{display:flex;align-items:center;justify-content:space-between;gap:10px;padding-top:12px;border-top:1px solid rgba(151,184,220,.16);color:#dce8f6;font-size:10px;font-weight:700;text-decoration:none}
#page-home .vii-service-card a b{color:#d9ed62;font-size:15px;transition:transform .2s}
#page-home .vii-service-card a:hover b{transform:translate(3px,-2px)}
#page-home .vii-service-note{display:flex;align-items:flex-start;gap:10px;margin-top:17px;padding:13px 15px;border:1px solid rgba(151,184,220,.17);border-radius:12px;background:rgba(10,24,42,.45)}
#page-home .vii-note-dot{width:7px;height:7px;flex:0 0 7px;margin-top:4px;border-radius:50%;background:#d9ed62;box-shadow:0 0 9px rgba(217,237,98,.45)}
#page-home .vii-service-note p{margin:0;color:#94a9c0;font-size:9px;line-height:1.6}
@media(max-width:850px){#page-home .vii-transform-grid,#page-home .vii-service-grid{grid-template-columns:repeat(2,minmax(0,1fr))}#page-home .vii-transform-card:last-child,#page-home .vii-service-card:last-child{grid-column:1/-1}}
@media(max-width:560px){#page-home .vii-home-transform{padding:43px 0 40px}#page-home .vii-home-section-head{align-items:flex-start;flex-direction:column;gap:8px;margin-bottom:17px}#page-home .vii-home-section-head h2{font-size:30px}#page-home .vii-home-section-head p{font-size:10px}#page-home .vii-transform-grid,#page-home .vii-service-grid{grid-template-columns:1fr;gap:11px}#page-home .vii-transform-card{min-height:245px}#page-home .vii-transform-card:last-child,#page-home .vii-service-card:last-child{grid-column:auto}#page-home .vii-home-services{padding:43px 0}#page-home .vii-service-card{min-height:0;padding:18px}#page-home .vii-service-card p{min-height:0}#page-home .vii-section-index{display:none}}
@media(prefers-reduced-motion:reduce){#page-home .vii-transform-card,#page-home .vii-transform-card img,#page-home .vii-service-card,#page-home .vii-service-card a b{transition:none!important}}
'''
(base/'vii-homepage-services.css').write_text(css,encoding='utf-8')
notes='''VII HOMEPAGE SERVICES & TRANSFORMATION DISCOVERY UPDATE

Adds a transformation-inspired editorial section, keeps the existing live VII public trainer preview, and adds discovery cards for gym spaces, nutrition consultation and training consultation. Uses original illustrative imagery; no fabricated client transformations, trainer identities, ratings, gym listings or consultation bookings are presented as real. Member transformation photos must be uploaded with permission. Service discovery CTAs lead to the existing public trainer directory; the note makes clear that gym discovery and consultation workflows depend on future network availability.

Design follows the current official navy / blue / restrained lemon glass palette. Existing app.js, config.js, Supabase schema, SQL, authentication, roles, RLS and workspace screens are unchanged.
'''
(base/'HOMEPAGE-SERVICES-AND-TRANSFORMATIONS-UPDATE.txt').write_text(notes,encoding='utf-8')
readme=base/'README-INSTALL.txt'
if readme.exists():
    t=readme.read_text(encoding='utf-8',errors='replace')
    readme.write_text(t.rstrip()+'\n\nLatest homepage update: added transformation-inspired visuals, live public trainer preview, and discovery cards for gyms, nutrition consultation and training consultation. See HOMEPAGE-SERVICES-AND-TRANSFORMATIONS-UPDATE.txt.\n',encoding='utf-8')
out=Path('/mnt/data/VII-Homepage-Transformation-Trainers-Gym-Nutrition.zip')
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=8) as z:
    for p in base.iterdir():
        if p.is_file(): z.write(p,p.name)
with zipfile.ZipFile(out) as z:
    assert z.testzip() is None
    names=z.namelist()
    assert 'vii-homepage-services.css' in names
    assert 'vii-home-service-1.webp' in names and 'vii-home-service-2.webp' in names and 'vii-home-service-3.webp' in names
# Verify no app/backend file was changed from source archive
src=Path('/mnt/data/VII-Global-Official-Navy-Blue-Lemon-Homepage.zip')
with zipfile.ZipFile(src) as a, zipfile.ZipFile(out) as b:
    for fn in ['app.js','config.js','supabase-schema.sql','VII-Global-Additive-Fix.sql']:
        if fn in a.namelist(): assert a.read(fn)==b.read(fn),fn
print('built',out,'bytes',out.stat().st_size,'files',len(names))
