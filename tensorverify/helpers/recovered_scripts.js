/* recovered script 0 from pre-migration page */
(function(){
(function(){
  var d=document.documentElement;
  function cur(sel,attr){var b=d.querySelector(sel+'[data-ra-'+attr+'="'+d.getAttribute('data-'+attr)+'"]');return !!b;}
  function sync(){
    var t=d.getAttribute('data-theme')||'auto', l=d.getAttribute('data-layout')||'';
    document.querySelectorAll('[data-ra-theme]').forEach(function(b){
      b.setAttribute('aria-pressed', String(b.getAttribute('data-ra-theme')===t));});
    document.querySelectorAll('[data-ra-layout]').forEach(function(b){
      b.setAttribute('aria-pressed', String(b.getAttribute('data-ra-layout')===l));});
  }
  document.addEventListener('click',function(e){
    var el=e.target&&e.target.closest?e.target.closest('[data-ra-theme],[data-ra-layout]'):null;
    if(!el)return;
    try{
      if(el.hasAttribute('data-ra-theme')){
        localStorage.setItem('ra-theme',el.getAttribute('data-ra-theme'));
        d.setAttribute('data-theme',el.getAttribute('data-ra-theme'));
      }
      if(el.hasAttribute('data-ra-layout')){
        d.setAttribute('data-layout',el.getAttribute('data-ra-layout'));
      }
    }catch(err){}
    sync();
  });
  window.addEventListener('storage',function(e){
    if(e.key==='ra-theme'){d.setAttribute('data-theme',localStorage.getItem('ra-theme')||'auto');sync();}
    if(e.key==='ra-layout'){var l=localStorage.getItem('ra-layout');
      d.setAttribute('data-layout',(l==='sidebar'||l==='tabs')?l:'sidebar');sync();}
  });
  sync();
})();
})();
/* recovered script 1 from pre-migration page */
(function(){
(function(){
  document.querySelectorAll(".ig-node").forEach(function(n){ n.addEventListener("click", function(){ var d=document.getElementById(n.getAttribute("data-detail")); if(!d) return; var was=n.classList.contains("active"); var scope=n.closest(".infographic")||document; scope.querySelectorAll(".ig-node").forEach(function(x){x.classList.remove("active");}); scope.querySelectorAll(".ig-detail").forEach(function(x){x.classList.remove("show");}); if(!was){ n.classList.add("active"); d.classList.add("show"); } }); });
  document.querySelectorAll('a[href^="#"]').forEach(function(a){ a.addEventListener("click", function(){ var id=a.getAttribute("href").slice(1); var el=document.getElementById(id); if(!el) return; var panel=el.closest(".tab-panel"); if(panel && !panel.classList.contains("show")){ var btn=document.querySelector('.tab-btn[data-panel="#'+panel.id+'"]'); if(btn) btn.click(); } }); });
})();
})();
