/* VII visual layer. Add data-vii-chart and a JSON data-vii-values attribute to chart containers.
   Values must come from your authenticated Supabase queries; this file never invents metrics. */
(()=>{'use strict';
 const cssEscape=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 function drawChart(el){
  let values=[];try{values=JSON.parse(el.getAttribute('data-vii-values')||'[]')}catch(_){values=[]}
  const title=el.getAttribute('data-vii-title')||'Progress overview';
  const subtitle=el.getAttribute('data-vii-subtitle')||'Live workspace data';
  const valid=Array.isArray(values)&&values.length>1&&values.every(v=>Number.isFinite(Number(v.value)));
  el.classList.add('vii-panel','vii-chart-panel','vii-animate-in');
  const head=`<div class="vii-chart-head"><div><div class="vii-chart-title">📈 ${cssEscape(title)}</div><div class="vii-chart-subtitle">${cssEscape(subtitle)}</div></div><span class="vii-chip">LIVE DATA</span></div>`;
  if(!valid){el.innerHTML=head+'<div class="vii-empty">📊 Your chart will appear when verified workspace data is available.</div>';return}
  const w=640,h=170,p=14,nums=values.map(v=>Number(v.value)),lo=Math.min(...nums),hi=Math.max(...nums),span=(hi-lo)||1;
  const pts=nums.map((v,i)=>`${p+i*(w-2*p)/(nums.length-1)},${h-p-((v-lo)/span)*(h-2*p)}`);
  const path=pts.join(' '),area=`${p},${h-p} ${path} ${w-p},${h-p}`;
  const labels=values.map(v=>`<span>${cssEscape(v.label??'')}</span>`).join('');
  el.innerHTML=head+`<svg class="vii-chart-canvas" viewBox="0 0 ${w} ${h}" role="img" aria-label="${cssEscape(title)} chart"><defs><linearGradient id="viiFill" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#36d8f2" stop-opacity=".32"/><stop offset="1" stop-color="#36d8f2" stop-opacity="0"/></linearGradient></defs><path d="M ${area.replaceAll(' ',' L ')} Z" fill="url(#viiFill)"/><polyline points="${path}" fill="none" stroke="#36d8f2" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>${pts.map(pt=>{const [x,y]=pt.split(',');return `<circle cx="${x}" cy="${y}" r="4" fill="#07111f" stroke="#7cecff" stroke-width="2"/>`}).join('')}</svg><div style="display:flex;justify-content:space-between;gap:8px;color:#91a8bf;font-size:.72rem">${labels}</div>`;
 }
 function init(){document.querySelectorAll('[data-vii-chart]').forEach(drawChart);document.querySelectorAll('[data-vii-trainer-photo]').forEach(img=>{img.classList.add('vii-trainer-portrait');img.loading='lazy';img.decoding='async'});document.querySelectorAll('[data-vii-trainer-card]').forEach(card=>card.classList.add('vii-trainer-card','vii-animate-in'));document.querySelectorAll('[data-vii-stat]').forEach(card=>card.classList.add('vii-stat'));}
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init,{once:true});else init();
})();
