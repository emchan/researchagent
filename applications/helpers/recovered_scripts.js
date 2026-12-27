/* recovered script 0 from pre-migration page */
(function(){
(function(){
  /* Outline sidebar */
  var nav=document.getElementById('outline'),btn=document.getElementById('outline-toggle');
  var secs=Array.prototype.slice.call(document.querySelectorAll('main section'));
  secs.forEach(function(sec){
    var h2=sec.querySelector('h2');
    var a=document.createElement('a');a.href='#'+sec.id;
    a.textContent=h2?h2.textContent:sec.id;
    /* permalink on each h2 */
    if(h2){
      var p=document.createElement('a');p.href='#'+sec.id;p.textContent=' #';
      p.className='permalink';p.setAttribute('aria-label','Permalink to '+ (h2.textContent||sec.id));
      p.style.cssText='color:var(--muted);text-decoration:none;font-weight:400;font-size:.8em';
      h2.appendChild(p);
    }
    nav.appendChild(a);
  });
  function toggle(){var open=nav.classList.toggle('open');btn.setAttribute('aria-expanded',open);}
  btn.addEventListener('click',toggle);
  nav.addEventListener('click',function(e){if(e.target.tagName==='A'&&window.innerWidth<1200)nav.classList.remove('open');});

  /* Live search */
  var q=document.getElementById('sectionq'),hits=document.getElementById('sectionhits');
  var index=secs.map(function(sec){
    var h2=sec.querySelector('h2');
    return {id:sec.id,title:h2?h2.textContent:sec.id,text:(sec.textContent||'').toLowerCase()};
  });
  function esc(s){return s.replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
  function jump(id){
    var sec=document.getElementById(id);if(!sec)return;
    sec.scrollIntoView({behavior:'smooth',block:'start'});
    try{history.replaceState(null,'','#'+id);}catch(e){location.hash=id;}
    sec.setAttribute('tabindex','-1');sec.focus({preventScroll:true});
    hits.classList.remove('open');hits.innerHTML='';q.value='';
  }
  function search(){
    var term=q.value.trim().toLowerCase();
    if(term.length<2){hits.classList.remove('open');hits.innerHTML='';return;}
    var terms=term.split(/\s+/);
    var list=index.map(function(r){
      var c=0,i=-1;
      while((i=r.text.indexOf(terms[0],i+1))!==-1){c++;i+=terms[0].length;}
      terms.slice(1).forEach(function(t){var j=-1;while((j=r.text.indexOf(t,j+1))!==-1){c++;j+=t.length;}});
      return {id:r.id,title:r.title,count:c};
    }).filter(function(r){return r.count>0;}).sort(function(a,b){return b.count-a.count;});
    if(!list.length){hits.innerHTML='<div class="nohit">No matching sections.</div>';}
    else{hits.innerHTML=list.slice(0,25).map(function(r){return '<a href="#'+r.id+'" role="option" data-id="'+r.id+'">'+esc(r.title)+' <span style="color:var(--accent2);font-weight:700">('+r.count+'×)</span></a>';}).join("");}
    hits.classList.add('open');
  }
  var t=null;
  q.addEventListener('input',function(){clearTimeout(t);t=setTimeout(search,120);});
  q.addEventListener('keydown',function(e){
    if(e.key==='Enter'){var first=hits.querySelector('a');if(first){e.preventDefault();jump(first.getAttribute('data-id'));}}
    else if(e.key==='Escape'){hits.classList.remove('open');hits.innerHTML='';q.value='';}
  });
  hits.addEventListener('click',function(e){var a=e.target.closest('a[data-id]');if(a){e.preventDefault();jump(a.getAttribute('data-id'));}});
  document.addEventListener('click',function(e){if(!e.target.closest('#search-bar'))hits.classList.remove('open');});

  /* Sortable tables */
  document.querySelectorAll('table.sortable th').forEach(function(th){
    th.addEventListener('click',function(){
      var table=th.closest('table');
      var idx=Array.prototype.indexOf.call(th.parentNode.children,th);
      var tbody=table.querySelector('tbody');
      var rows=Array.prototype.slice.call(tbody.querySelectorAll('tr'));
      var dir=th.dataset.dir==='asc'?'desc':'asc';
      table.querySelectorAll('th').forEach(function(h){delete h.dataset.dir;var s=h.querySelector('.arrow');if(s)s.remove();});
      th.dataset.dir=dir;
      var span=document.createElement('span');span.className='arrow';span.textContent=dir==='asc'?' ▲':' ▼';
      th.appendChild(span);
      rows.sort(function(r1,r2){
        var a=(r1.children[idx]?r1.children[idx].textContent:'').trim();
        var b=(r2.children[idx]?r2.children[idx].textContent:'').trim();
        var na=parseFloat(a.replace(/[^0-9.\-–%×x]/g,'')),nb=parseFloat(b.replace(/[^0-9.\-–%×x]/g,''));
        var cmp;
        if(!isNaN(na)&&!isNaN(nb))cmp=na-nb;else cmp=a.localeCompare(b);
        return dir==='asc'?cmp:-cmp;
      });
      rows.forEach(function(r){tbody.appendChild(r);});
    });
  });

  /* Detail bar for cards */
  var bar=document.getElementById('detail-bar');
  function show(el){var d=el.getAttribute('data-detail');if(!d)return;bar.textContent=d;bar.classList.add('visible');}
  function hide(){bar.classList.remove('visible');}
  document.addEventListener('mouseover',function(e){var c=e.target.closest('[data-detail]');if(c)show(c);});
  document.addEventListener('mouseout',function(e){if(e.target.closest('[data-detail]'))hide();});
  document.addEventListener('focusin',function(e){var c=e.target.closest('[data-detail]');if(c)show(c);});
  document.addEventListener('focusout',hide);
  document.addEventListener('click',function(e){var c=e.target.closest('.card[data-detail]');if(c){show(c);c.setAttribute('aria-expanded','true');}});

  /* Deep-link on load */
  if(location.hash){
    var id=decodeURIComponent(location.hash.slice(1));
    var el=document.getElementById(id);
    if(el){setTimeout(function(){el.scrollIntoView({block:'start'});},50);}
  }
})();
})();
/* recovered script 1 from pre-migration page */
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
