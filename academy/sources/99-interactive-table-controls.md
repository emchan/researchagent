## Interactive: filter the reference tables

The control below filters rows across this section's reference tables as you type — handy for
narrowing the CPU/GPU/number-format tables to one row family while reading the basics.

<script>
(function(){
  var main=document.querySelector('main')||document.body;
  var tables=main.querySelectorAll('table'); if(!tables.length) return;
  var tools=document.createElement('div'); tools.className='table-tools';
  tools.innerHTML='<label>Filter rows: <input type="search" id="academy-rowfilter" placeholder="type to filter table rows…"></label>';
  main.insertBefore(tools, main.firstChild);
  var inp=tools.querySelector('#academy-rowfilter');
  inp.addEventListener('input',function(){
    var q=inp.value.trim().toLowerCase();
    for(var t=0;t<tables.length;t++){
      var trs=tables[t].querySelectorAll('tbody tr');
      for(var i=0;i<trs.length;i++){ trs[i].style.display=(!q||trs[i].textContent.toLowerCase().indexOf(q)>-1)?'':'none'; }
    }
  });
})();
</script>
