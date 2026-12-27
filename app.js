// VII visual concept interactions — presentation only; no live data or auth is connected.
document.querySelectorAll('a[href^="#"]').forEach(link=>link.addEventListener('click',()=>{document.querySelectorAll('nav a').forEach(a=>a.classList.remove('active'));if(link.closest('nav'))link.classList.add('active')}));
