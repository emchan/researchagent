/* recovered script 0 from pre-migration page */
(function(){
(function(){var panel=document.getElementById('evo-illus-detail');if(!panel)return;var INFO={'moe-in':['Token into the FFN slot','In a MoE layer each token enters the feed-forward slot that a dense transformer would fill; the difference is what sits behind it.'],'moe-router':['Router / gating','Scores every expert for the token and keeps the top-k; gate weights scale each expert output.'],'moe-experts':['Expert FFNs','Each expert is an independent feed-forward block; only the selected top-k run for a given token, so compute per token stays bounded while capacity grows.'],'moe-combine':['Weighted sum','Selected expert outputs are combined with the gate weights to produce the layer output.'],'ssm-tokens':['Input sequence','Tokens enter the recurrent chain one step at a time.'],'ssm-state':['Selective state h_t','A recurrent, input-dependent state carries information forward; update cost per step is constant rather than quadratic in context.'],'ssm-out':['Output y_t','The readout from the state at each step; because state is recurrent, cost grows linearly with sequence length.'],'spec-draft':['Draft model','A small, cheap model proposes k candidate tokens autoregressively.'],'spec-draft-toks':['Proposed tokens','The candidate continuation the target model will check in parallel.'],'spec-verify':['Target verify pass','The large model scores all proposed tokens in one parallel forward pass, accepting a prefix and rejecting the first mismatch.'],'spec-accept':['Accepted prefix','Accepted tokens are emitted without further draft steps; latency win comes from verifying k tokens per pass.'],'spec-reject':['Rejected tail','On mismatch the tail is discarded/resampled from the target distribution, keeping output distribution equal to the target model.']};function show(k){var d=INFO[k];if(!d)return;panel.innerHTML='<strong>'+d[0]+'</strong><ul><li>'+d[1]+'</li></ul>';}document.addEventListener('mouseover',function(e){var g=e.target&&e.target.closest?e.target.closest('[data-illus]'):null;if(g)show(g.getAttribute('data-illus'));});document.addEventListener('focusin',function(e){var g=e.target&&e.target.closest?e.target.closest('[data-illus]'):null;if(g)show(g.getAttribute('data-illus'));});})();
})();
/* recovered script 2 from pre-migration page */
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
/* recovered script 3 from pre-migration page */
(function(){
(function(){
function buildOutline(){
    var nav=document.getElementById('outline'); if(!nav) return;
    var links=[];
    document.querySelectorAll('section[id] > h2, section[id] > h1, section[id] > .chapter-title, main h2[id], main h1[id], main h3[id]').forEach(function(h){
      var sec=h.closest('section')||h.parentElement; var id=sec && sec.id ? sec.id : h.id; if(!id) return;
      var a=document.createElement('a'); a.href='#'+id; a.textContent=h.textContent.replace(/\s+/g,' ').trim();
      nav.appendChild(a); links.push(a);
    });
  }
  function setupSearch(){
    var q=document.getElementById('sectionq'), box=document.getElementById('sectionhits'); if(!q||!box) return;
    var items=[]; document.querySelectorAll('section[id]').forEach(function(sec){
      var h=sec.querySelector('h2,h3'); if(!h) return;
      items.push({id:sec.id, title:h.textContent.replace(/\s+/g,' ').trim(), text:sec.textContent.replace(/\s+/g,' ').toLowerCase()});
    });
    q.addEventListener('input', function(){
      var v=q.value.trim().toLowerCase(); box.innerHTML='';
      if(!v){ box.classList.remove('open'); return; }
      var hits=items.filter(function(it){return it.title.toLowerCase().includes(v)||it.text.includes(v);}).slice(0,12);
      if(!hits.length){ box.innerHTML='<div class="nohit">No matches</div>'; box.classList.add('open'); return; }
      hits.forEach(function(it){ var a=document.createElement('a'); a.href='#'+it.id; a.textContent=it.title; a.onclick=function(){box.classList.remove('open');}; box.appendChild(a); });
      box.classList.add('open');
    });
  }
  function setupOutlineToggle(){
    var btn=document.getElementById('outline-toggle'), nav=document.getElementById('outline'); if(!btn||!nav) return;
    btn.addEventListener('click', function(){ var open=nav.classList.toggle('open'); btn.setAttribute('aria-expanded', String(open)); });
  }
buildOutline(); setupSearch(); setupOutlineToggle();
})();
})();
/* recovered script 4 from pre-migration page */
(function(){
(function(){
  function hi(code){
    var s = code.textContent;
    var ph=[];
    function put(h){ph.push(h); return 'zzPH'+(ph.length-1)+'zz';}
    s = s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
    s = s.replace(/(\/\/.*?$|#.*?$)/gm, function(m){return put('<span class="tok-com">'+m+'</span>');});
    s = s.replace(/("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')/g, function(m){return put('<span class="tok-str">'+m+'</span>');});
    s = s.replace(/\b(0x[0-9a-fA-F]+|\d+\.?\d*(?:e[+\-]?\d+)?)\b/g, function(m){return put('<span class="tok-num">'+m+'</span>');});
    var kw=/\b(def|return|if|else|elif|for|while|in|not|and|or|import|from|as|class|with|try|except|raise|True|False|None|print|range|len|sum|min|max|float|int|void|const|static|struct|unsigned|char|auto|template|typename|using|namespace|include|switch|case|break|continue|new|delete)\b/g;
    s = s.replace(kw, function(m){return put('<span class="tok-kw">'+m+'</span>');});
    s = s.replace(/zzPH(\d+)zz/g, function(_,n){return ph[+n];});
    s = s.replace(/(<span class="tok-kw">def<\/span>\s+)([A-Za-z_][A-Za-z0-9_]*)/g,'$1<span class="tok-fn">$2</span>');
    code.innerHTML = s;
  }
  document.querySelectorAll('pre code').forEach(function(c){ if(!c.querySelector('.tok-kw')) hi(c); });
})();
})();
/* recovered script 5 from pre-migration page */
(function(){
(function(){
  var DETAIL={
    embed:{t:"Input tokens → embedding + position",b:["A tokenizer maps text to integer ids; an embedding table turns each id into a vector.", "Position is injected (RoPE rotates pairs by angle ∝ position) so attention can tell order apart.", "Cost: embedding lookup is memory-bound; the table itself can be a large share of parameters."]},
    norm1:{t:"RMSNorm (pre-norm)",b:["Rescales each vector to unit root-mean-square before the sublayer; no mean subtraction, no bias.", "Pre-norm placement keeps gradients stable in deep stacks (60+ layers).", "Cost: negligible FLOPs, but a memory-bandwidth pass over activations."]},
    attention:{t:"Multi-head self-attention",b:["Each head projects Q, K, V; scores are QKᵀ/√d with a causal mask, softmaxed, then mixed over V.", "Heads run in parallel and are concatenated through an output projection.", "Cost: O(T²·d) compute and O(T²) attention memory in training; KV cache dominates decode memory. Variants: GQA shares KV heads; linear attention/SSM replace this block entirely."]},
    residual1:{t:"Residual connection (attention)",b:["Output = x + Attention(Norm(x)): the sublayer learns a correction, not a replacement.", "The identity path lets gradients flow unchanged through depth.", "Cost: one elementwise add over the activation tensor."]},
    ffn:{t:"Feed-forward / MoE block",b:["Per-token MLP (typically SwiGLU: gate × up, then down-projection) applied independently at every position.", "MoE variant: a router sends each token to top-k experts on other ranks (all-to-all dispatch/combine) — computed capacity grows, active FLOPs stay similar.", "Cost: MLP matmuls dominate block FLOPs; MoE trades dense compute for all-to-all traffic."]},
    residual2:{t:"Residual connection (FFN) — repeat ×N",b:["Output = x + FFN(Norm(x)), completing one transformer layer.", "The identical block repeats N times; depth is the main scaling lever.", "Cost: another elementwise add; total cost is block cost × N."]},
    head:{t:"Final norm → output head",b:["A final norm, then a projection to vocabulary logits (often weight-tied to the embedding).", "Softmax over logits gives next-token probabilities; sampling/greedy picks the emitted token.", "Cost: logits are [batch, seq, vocab] — the head matmul is a major inference cost at large vocab."]}
  };
  var panel=document.getElementById('arch-detail');
  var blocks=document.querySelectorAll('#arch-infographic .ab');
  function show(k){
    var d=DETAIL[k]; if(!d||!panel) return;
    panel.innerHTML='<strong>'+d.t+'</strong><ul>'+d.b.map(function(x){return '<li>'+x+'</li>';}).join('')+'</ul>';
    var cap=document.getElementById('arch-cap'); if(cap) cap.innerHTML='<b>Selected block:</b> '+d.t+'.';
    blocks.forEach(function(b){ b.classList.toggle('sel', b.getAttribute('data-arch')===k); });
  }
  blocks.forEach(function(b){
    var k=b.getAttribute('data-arch');
    b.addEventListener('click', function(){ show(k); });
    b.addEventListener('keydown', function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(k); } });
    b.addEventListener('mouseenter', function(){ show(k); });
    b.addEventListener('focus', function(){ show(k); });
  });
})();
})();
/* recovered script 6 from pre-migration page */
(function(){
(function(){
  var D=[["1980s", "Neural Networks", "Perceptrons, early MLPs; no sequence modeling"], ["2004", "Word2Vec / GloVe", "Statistical language models via neural embeddings"], ["2017", "Transformer", "Self-attention mechanism; foundation for all modern LLMs (GPT/BERT era begins)"], ["2018", "BERT / GPT-2", "Bidirectional and causal decoder architectures at scale"], ["2020", "GPT-3 (175B)", "Emergent abilities at scale; benchmark jumps"], ["2021", "BERT-Large era", "Continued scaling; first multimodal approaches begin"], ["2022", "GPT-4 era", "Instruction following and reasoning become the headline capability"], ["2023", "LLaMA / Mistral / Claude 3", "Open-weight wave; instruction-tuned models become standard"], ["2024", "Gemini 1.5 / DeepSeek V2-V3 / Qwen 2.5", "Multimodal models, long context, strong open MoE"], ["2024", "LLaMA 3 family", "Meta large family including MoE variants"], ["2024", "Mistral Large / Claude 3.5", "Efficient architectures; unified multimodal processing"], ["2024", "Hunyuan-Large", "Large open MoE from Tencent (sparse activation)"], ["2024-25", "Mamba / RWKV (SSMs)", "State-space models with linear-time sequence scaling"], ["2024-25", "Speculative decoding + DPO", "Inference acceleration and preference alignment techniques"]];
  var panel=document.getElementById('tl-detail');
  function show(i){ var d=D[i]; if(!d||!panel) return; panel.innerHTML='<strong>'+d[0]+' — '+d[1]+'</strong><ul><li>'+d[2]+'</li></ul>'; }
  document.querySelectorAll('.tl-node').forEach(function(n){ var i=+n.getAttribute('data-i'); n.addEventListener('click',function(){show(i);}); n.addEventListener('mouseenter',function(){show(i);}); n.addEventListener('focus',function(){show(i);}); n.addEventListener('keydown',function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(i);} }); });
})();
})();
/* recovered script 7 from pre-migration page */
(function(){
(function(){
  var D=[["1980s", "Neural Networks", "Early perceptrons and MLPs: fixed-size inputs, no sequence memory. Everything later adds a way to carry context forward."], ["2017", "Transformer", "Vaswani et al.: self-attention replaces recurrence \u2014 every token attends to every other in parallel. The ancestral mechanism all modern LLMs inherit."], ["2018", "BERT", "Bidirectional encoder pretrained with masked-language modeling: reads both directions, excels at understanding tasks."], ["2020", "GPT-3 (175B)", "Causal decoder at scale: next-token prediction alone yields broad emergent capability with few-shot prompting."], ["2023", "LLaMA (7B)", "Open weights reset the field: small, well-trained open models beat larger closed ones on efficiency."], ["2023-24", "Mamba / SSM", "State-space recurrence with linear-time scaling: a selective-scan alternative to quadratic attention."], ["2023-24", "Multimodal (GPT-4o)", "One architecture over text, vision, and audio tokens \u2014 modality encoders feed a shared transformer trunk."], ["2024-25", "MoE scaling", "Sparse expert layers (e.g. Hunyuan-Large class): total capacity grows while per-token active compute stays bounded."]];
  var panel=document.getElementById('anc-detail');
  function show(i){ var d=D[i]; if(!d||!panel) return; panel.innerHTML='<strong>'+d[0]+' — '+d[1]+'</strong><ul><li>'+d[2]+'</li></ul>'; }
  document.querySelectorAll('.anc-node').forEach(function(n){ var i=+n.getAttribute('data-k'); n.addEventListener('click',function(){show(i);}); n.addEventListener('mouseenter',function(){show(i);}); n.addEventListener('focus',function(){show(i);}); n.addEventListener('keydown',function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(i);} }); });
})();
})();
/* recovered script 8 from pre-migration page */
(function(){
(function(){
  var D=[["transformer-base", "Standard Transformer", "N identical blocks of multi-head attention + FFN + residuals. GPT, BERT, and T5 all start here; every variant below swaps one block."], ["causal-decoder", "Causal Decoder Only", "Mask the future: each position sees only earlier tokens. This is what makes autoregressive generation and KV-cached decoding work (GPT/LLaMA/Mistral lineage)."], ["moe-parallel", "Mixture of Experts", "Replace the dense FFN with top-k routed experts: per-token FLOPs stay flat while total parameters climb. Cost moves to all-to-all dispatch/combine."], ["ssm-linear", "State Space Models", "Replace attention with a selective state-space recurrence (Mamba/RWKV): O(n) time/memory in sequence length instead of attention's O(n\u00b2)."], ["multimodal-unified", "Unified Multimodal", "Modality encoders project image/audio into the token stream of one transformer (GPT-4o, Gemini, Claude class)."], ["speculative-decode", "Speculative Decoding", "A small draft model proposes several tokens; the large target verifies them in one parallel pass. Same output distribution, fewer sequential steps."], ["rlla", "RL-based Alignment", "DPO/IPO optimize preferences directly on policy/reference log-ratios, replacing multi-stage RLHF pipelines with a classification-style loss."], ["long-context-window", "Long Context Windows", "RoPE scaling, sparse/efficient attention, and KV management push windows from 4K to 128K\u20131M tokens; memory and latency, not parameters, become the limit."]];
  var panel=document.getElementById('evo-detail');
  function show(i){ var d=D[i]; if(!d||!panel) return; panel.innerHTML='<strong>'+d[1]+'</strong><ul><li>'+d[2]+'</li></ul>'; }
  document.querySelectorAll('.evo-node').forEach(function(n){ var i=+n.getAttribute('data-k'); n.addEventListener('click',function(){show(i);}); n.addEventListener('mouseenter',function(){show(i);}); n.addEventListener('focus',function(){show(i);}); n.addEventListener('keydown',function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(i);} }); });
})();
})();
