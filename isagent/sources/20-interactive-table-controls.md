## Interactive: filter the ISA tables

The control below filters rows across this section's ISA tables as you type — useful for narrowing
the master component table and per-ISA cheat sheets to one architecture or feature family.

<script>
(function(){
  var main=document.querySelector('main')||document.body;
  var tables=main.querySelectorAll('table'); if(!tables.length) return;
  var tools=document.createElement('div'); tools.className='table-tools';
  tools.innerHTML='<label>Filter rows: <input type="search" id="isagent-rowfilter" placeholder="type to filter ISA table rows…"></label>';
  main.insertBefore(tools, main.firstChild);
  var inp=tools.querySelector('#isagent-rowfilter');
  inp.addEventListener('input',function(){
    var q=inp.value.trim().toLowerCase();
    for(var t=0;t<tables.length;t++){
      var trs=tables[t].querySelectorAll('tbody tr');
      for(var i=0;i<trs.length;i++){ trs[i].style.display=(!q||trs[i].textContent.toLowerCase().indexOf(q)>-1)?'':'none'; }
    }
  });
})();
</script>
