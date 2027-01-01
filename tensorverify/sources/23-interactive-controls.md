# Interactive controls

## Interactive: filter + verification pipeline

The row filter sits directly above the first table on this page and narrows rows in every
verification table as you type; the pipeline diagram below shows the common architecture the
surveyed tools converge on (conceptual stages, not measurements).

<script>
(function(){
  var main=document.querySelector('main')||document.body;
  var tables=main.querySelectorAll('table'); if(!tables.length) return;
  var tools=document.createElement('div'); tools.className='table-tools';
  tools.innerHTML='<label>Filter rows: <input type="search" id="tv-rowfilter" placeholder="type to filter verification tables…"></label>';
  var anchor=main.querySelector('table')||main.firstChild;
  while(anchor.parentElement&&anchor.parentElement!==main) anchor=anchor.parentElement;
  main.insertBefore(tools, anchor);
  var inp=tools.querySelector('#tv-rowfilter');
  inp.addEventListener('input',function(){
    var q=inp.value.trim().toLowerCase();
    for(var t=0;t<tables.length;t++){
      var trs=tables[t].querySelectorAll('tbody tr');
      for(var i=0;i<trs.length;i++){ trs[i].style.display=(!q||trs[i].textContent.toLowerCase().indexOf(q)>-1)?'':'none'; }
    }
  });
})();
</script>

<svg viewBox="0 0 720 120" role="img" aria-label="Formal verification pipeline: vendor-stable ISA, mechanized semantics, tensor-level spec, proof, kernel result" style="max-width:100%;height:auto">
  <g font-family="system-ui" font-size="12">
    <rect x="8"   y="40" width="120" height="40" rx="6" fill="#eef2ff" stroke="#0b63d6"/><text x="68" y="64" text-anchor="middle" fill="#1e293b">stable ISA</text>
    <rect x="152" y="40" width="120" height="40" rx="6" fill="#eef2ff" stroke="#0b63d6"/><text x="212" y="64" text-anchor="middle" fill="#1e293b">mech. semantics</text>
    <rect x="296" y="40" width="120" height="40" rx="6" fill="#eef2ff" stroke="#0b63d6"/><text x="356" y="64" text-anchor="middle" fill="#1e293b">tensor spec</text>
    <rect x="440" y="40" width="120" height="40" rx="6" fill="#eef2ff" stroke="#0b63d6"/><text x="500" y="64" text-anchor="middle" fill="#1e293b">proof / check</text>
    <rect x="584" y="40" width="120" height="40" rx="6" fill="#dcfce7" stroke="#0e7a41"/><text x="644" y="64" text-anchor="middle" fill="#1e293b">kernel result</text>
    <line x1="128" y1="60" x2="152" y2="60" stroke="#64748b" marker-end="url(#arr)"/>
    <line x1="272" y1="60" x2="296" y2="60" stroke="#64748b"/>
    <line x1="416" y1="60" x2="440" y2="60" stroke="#64748b"/>
    <line x1="560" y1="60" x2="584" y2="60" stroke="#64748b"/>
  </g>
</svg>
