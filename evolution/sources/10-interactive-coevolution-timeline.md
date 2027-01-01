# Interactive — co-evolution timeline

<div class="infographic" id="evo-interactive">
<h3>Interactive — co-evolution timeline</h3>
<p>Drag the year slider to see how compute, memory and interconnect moved together; the row filter above the first table hides rows across
every table on this page as you type. Era bands are structural (they label the
generations already documented in the compute / memory / interconnect chapters), not new measurements.</p>
<label>Year: <strong id="evo-year">2024</strong>
<input type="range" id="evo-range" min="2020" max="2028" value="2024" step="1"></label>
<div class="chart-wrap" style="height:220px"><canvas id="evo-tl-canvas" style="width:100%;height:100%;display:block" role="img" aria-label="Co-evolution timeline of compute, memory and interconnect generations by year"></canvas></div>
</div>
<script>
(function(){
  var eras=[
    {y:2020,c:"A100 / FP16",m:"HBM2e",i:"NVLink3 / PCIe4"},
    {y:2022,c:"H100 / FP8",m:"HBM3",i:"NVLink4 / IB NDR"},
    {y:2024,c:"H200 / B200",m:"HBM3e",i:"NVLink5 / IB XDR"},
    {y:2026,c:"Rubin-class / FP4",m:"HBM4",i:"NVLink6 / Ethernet scale-up"},
    {y:2028,c:"post-Rubin",m:"HBM4E",i:"optical / CPO interconnect"}
  ];
  var cv=document.getElementById('evo-tl-canvas'); if(!cv||!cv.getContext) return;
  function draw(year){
    var dpr=window.devicePixelRatio||1, w=cv.clientWidth||600, h=cv.clientHeight||220;
    cv.width=w*dpr; cv.height=h*dpr; var g=cv.getContext('2d'); g.scale(dpr,dpr);
    g.clearRect(0,0,w,h);
    var rows=[{k:'c',lab:'compute'},{k:'m',lab:'memory'},{k:'i',lab:'interconnect'}];
    var pad=90, colw=(w-pad-20)/eras.length;
    g.font='12px system-ui'; 
    rows.forEach(function(r,ri){
      var y=20+ri*60;
      g.fillStyle='#64748b'; g.fillText(r.lab,8,y+16);
      eras.forEach(function(e,ei){
        var x=pad+ei*colw;
        var active=(e.y<=year);
        g.fillStyle=active?'#0b63d6':'#e2e8f0';
        g.fillRect(x+4,y, colw-8, 26);
        if(active){ g.fillStyle='#fff'; g.fillText(e[r.k], x+8, y+17); }
      });
    });
    g.fillStyle='#94a3b8';
    eras.forEach(function(e,ei){ g.fillText(String(e.y), pad+ei*colw+colw/2-12, 16); });
  }
  var range=document.getElementById('evo-range'), lab=document.getElementById('evo-year');
  function on(){ lab.textContent=range.value; draw(+range.value); }
  range.addEventListener('input',on); window.addEventListener('resize',on); on();

  // row filter over this section's tables
  var main=document.querySelector('main')||document.body;
  var tables=main.querySelectorAll('table'); if(!tables.length) return;
  var tools=document.createElement('div'); tools.className='table-tools';
  tools.innerHTML='<label>Filter rows: <input type="search" id="evo-rowfilter" placeholder="type to filter table rows…"></label>';
  var anchor=main.querySelector('table')||main.firstChild;
  while(anchor.parentElement&&anchor.parentElement!==main) anchor=anchor.parentElement;
  main.insertBefore(tools, anchor);
  var inp=tools.querySelector('#evo-rowfilter');
  inp.addEventListener('input',function(){
    var q=inp.value.trim().toLowerCase();
    for(var t=0;t<tables.length;t++){
      var trs=tables[t].querySelectorAll('tbody tr');
      for(var i=0;i<trs.length;i++){ trs[i].style.display=(!q||trs[i].textContent.toLowerCase().indexOf(q)>-1)?'':'none'; }
    }
  });
})();
</script>
