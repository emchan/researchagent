<h1><strong>Chapter 1 — Overview of Popular LLM Models</strong></h1>

This chapter introduces the major architectures that power today's most capable large language models, explains the core mathematics behind how they work, and provides a minimal PyTorch implementation.

<!-- Architecture Infographic -->
## Model Architecture Overview — click a block
<figure class="fig" id="arch-infographic">
<svg viewBox="0 0 920 470" role="img" aria-label="Transformer block diagram: input tokens, embedding plus positional encoding, repeated blocks of norm, multi-head attention, residual, norm, feed-forward or MoE, residual, final norm and output head" style="width:100%;height:auto;background:var(--panel2);border:1px solid var(--line);border-radius:10px">
<style>
.ab{cursor:pointer}
.ab rect{fill:#fff;stroke:#0b63d6;stroke-width:1.6}
.ab text{font-family:system-ui,sans-serif;font-size:13px;font-weight:600;fill:#17203a;pointer-events:none}
.ab .sub{font-size:10.5px;font-weight:400;fill:#4a5a7a}
.ab:hover rect,.ab:focus rect{fill:#eaf2ff;outline:none}
.ab.sel rect{fill:#0b63d6}
.ab.sel text{fill:#fff}
.ab.sel .sub{fill:#dbeafe}
html[data-theme="dark"] .ab rect{fill:#171e2e;stroke:#5aa9ff}
html[data-theme="dark"] .ab text{fill:#e8ecf5}
html[data-theme="dark"] .ab .sub{fill:#9fb0cc}
html[data-theme="dark"] .ab:hover rect,html[data-theme="dark"] .ab:focus rect{fill:#1e2740}
@media (prefers-color-scheme:dark){html[data-theme="auto"] .ab rect{fill:#171e2e;stroke:#5aa9ff}html[data-theme="auto"] .ab text{fill:#e8ecf5}html[data-theme="auto"] .ab .sub{fill:#9fb0cc}html[data-theme="auto"] .ab:hover rect{fill:#1e2740}}

.arr{stroke:#4a5a7a;stroke-width:1.6;fill:none;marker-end:url(#ah)}
</style>
<defs><marker id="ah" markerWidth="8" markerHeight="8" refX="7" refY="3" orient="auto"><path d="M0,0 L7,3 L0,6 z" fill="#4a5a7a"/></marker></defs>
<g class="ab" data-arch="embed" tabindex="0" role="button" aria-label="Input tokens and embedding">
<rect x="330" y="12" width="260" height="52" rx="9"/><text x="460" y="34" text-anchor="middle">Input tokens</text><text class="sub" x="460" y="52" text-anchor="middle">tokenizer → ids → embedding + position (RoPE)</text></g>
<path class="arr" d="M460,64 L460,84"/>
<g class="ab" data-arch="norm1" tabindex="0" role="button" aria-label="RMSNorm before attention">
<rect x="360" y="86" width="200" height="40" rx="9"/><text x="460" y="111" text-anchor="middle">RMSNorm</text></g>
<path class="arr" d="M460,126 L460,146"/>
<g class="ab" data-arch="attention" tabindex="0" role="button" aria-label="Multi-head self-attention">
<rect x="320" y="148" width="280" height="58" rx="9"/><text x="460" y="172" text-anchor="middle">Multi-head self-attention</text><text class="sub" x="460" y="192" text-anchor="middle">Q·Kᵀ / √d · causal mask · softmax · ×V</text></g>
<path class="arr" d="M460,206 L460,226"/>
<g class="ab" data-arch="residual1" tabindex="0" role="button" aria-label="Residual connection after attention">
<rect x="360" y="228" width="200" height="40" rx="9"/><text x="460" y="253" text-anchor="middle">Add residual</text></g>
<path class="arr" d="M460,268 L460,288"/>
<g class="ab" data-arch="ffn" tabindex="0" role="button" aria-label="Feed-forward network or mixture of experts">
<rect x="320" y="290" width="280" height="58" rx="9"/><text x="460" y="314" text-anchor="middle">Feed-forward / MoE</text><text class="sub" x="460" y="334" text-anchor="middle">SwiGLU MLP — or top-k experts (all-to-all)</text></g>
<path class="arr" d="M460,348 L460,368"/>
<g class="ab" data-arch="residual2" tabindex="0" role="button" aria-label="Residual connection after feed-forward">
<rect x="360" y="370" width="200" height="40" rx="9"/><text x="460" y="395" text-anchor="middle">Add residual ×N layers</text></g>
<path class="arr" d="M460,410 L460,428"/>
<g class="ab" data-arch="head" tabindex="0" role="button" aria-label="Final norm and output head">
<rect x="330" y="430" width="260" height="34" rx="9"/><text x="460" y="452" text-anchor="middle">Final norm → output head</text></g>
<text x="640" y="180" font-family="system-ui,sans-serif" font-size="12" fill="#4a5a7a">repeat this block</text>
<text x="640" y="198" font-family="system-ui,sans-serif" font-size="12" fill="#4a5a7a">N times (e.g. dozens)</text>
</svg>
<figcaption><b>Figure: Transformer block (decoder).</b> <span id="arch-cap">N/A — no block selected; the panel below shows the overview.</span>  Click or focus any block for what it does, a worked intuition, and its cost. Variants (MoE, SSM, linear attention) swap individual blocks — see the detail panel.</figcaption>
</figure>
<div class="takeaways" id="arch-detail" aria-live="polite"><strong>Transformer block diagram</strong>- Click any block above (or tab to it and press Enter) for its role, mechanics, and cost.- Read top-to-bottom as one decoder layer; the whole stack repeats N times.- Alternatives swap blocks: MoE replaces the FFN, SSM/linear attention replaces attention.</div>

<!-- LLM Fundamentals -->
## LLM Fundamentals — The Mathematics

A Large Language Model is fundamentally a statistical function that maps sequences of input tokens to sequences of output tokens, trained to maximize likelihood under cross-entropy loss.

<div class="tablewrap scrollmax freeze-first">
| Concept | Formula | Meaning |
|---|---|---|
| Input embedding | x_t ∈ R^d | Token t becomes a dense vector x_t (a row of the embedding table). |
| Positional encoding (RoPE) | rotate pairs of x_t by angle ∝ t | Intersection-free way to inject order: dimensions are rotated, so relative distance is preserved. |
| Self-attention (one head) | Attention(Q,K,V) = softmax(QKᵀ / √d_k) · V | Each position mixes values from all (allowed) positions, weighted by query–key similarity. |
| Feed-forward layer | FFN(x) = W2 · act(W1 · x) | Per-token MLP; typically gated (SwiGLU): act = silu(gate) ⊙ up. |
| Multi-head attention | MHA = Concat(head_1 … head_h) · W_O | Heads run in parallel on different subspaces, then are re-mixed by one output projection. |
| Residual connection | y = x + Sublayer(x) | The sublayer learns a correction to its input; the identity path stabilises deep stacks. |
| Normalization (RMSNorm) | RMSNorm(x) = x / RMS(x) · γ | Rescales activations to unit RMS (no mean subtraction); pre-norm placement is the modern default. |
| Next-token prediction | p(y_t \| y_ | Final logits z_t over the vocabulary give the next-token distribution. |
| Cross-entropy loss | L = −Σ log p(y_t \| y_ | Training maximizes likelihood of the true next tokens; perplexity is its exponential. |</div>

**Key concepts:** Transformers stack N transformer layers, each with multi-head self-attention + FFN + residual connections. During training, the model minimizes cross-entropy loss over next-token predictions on a massive corpus (e.g., 100s of billions of tokens). At inference time, it generates text autoregressively — one token at a time.

<div class="info-bar alert-ai-generated">⚠️ AI Generated — The mathematical notation is a simplified representation. Real implementations include RMSNorm, gating mechanisms (e.g., SwiGLU), and layer normalization variations.</div>

<!-- Minimal PyTorch Example -->
## **Minimal PyTorch LLM Example**

<div class="pytorch-example" id="pytorch-llm">
```python

import math

import torch
from torch import nn, Tensor
from typing import Tuple, Dict, Any, List

# ── Tokenizer (simplified) ────────────────────────────────
VOCAB_SIZE = 5000

class SimpleTokenizer:
    def __init__(self):
        self.vocab = {f"t{i}": i for i in range(VOCAB_SIZE)}
        self.inv_vocab = {i: f"t{i}" for i in range(VOCAB_SIZE)}

    def encode(self, text: str) -> List[int]:
        return [self.vocab.get(w, 0) for w in text.split()]

    def decode(self, ids: List[int]) -> str:
        return " ".join([self.inv_vocab.get(i, "<UNK>") for i in ids])

# ── Transformer Block ───────────────────────────────────────
class AttentionBlock(nn.Module):
    """Multi-head self-attention with RMSNorm + FFN"""
    def __init__(self, d_model: int, n_heads: int = 8):
        super().__init__()
        assert d_model % n_heads == 0
        self.n_heads = n_heads
        self.head_dim = d_model // n_heads

        # Query, Key, Value projections
        self.q_proj = nn.Linear(d_model, d_model)
        self.k_proj = nn.Linear(d_model, d_model)
        self.v_proj = nn.Linear(d_model, d_model)

        # Output projection
        self.out_proj = nn.Linear(d_model, d_model)

        # Feed-forward: SwiGLU activation
        self.ffn_up   = nn.Linear(d_model, d_model * 4)
        self.ffn_gate = nn.GELU()
        self.ffn_down = nn.Linear(d_model * 4, d_model)

    def forward(self, x: Tensor) -> Tuple[Tensor, Tensor]:
        """Returns (output, attention_mask_for_awareness)"""
        B, T, D = x.size()
        
        # ── Attention ────────────────────────────────────────
        Q = self.q_proj(x).view(B, T, self.n_heads, self.head_dim).transpose(1, 2)
        K = self.k_proj(x).view(B, T, self.n_heads, self.head_dim).transpose(1, 2)
        V = self.v_proj(x).view(B, T, self.n_heads, self.head_dim).transpose(1, 2)

        attn_scores = torch.matmul(Q, K.transpose(-2, -1)) / (self.head_dim ** 0.5)
        # Causal mask for autoregressive decoding
        mask = torch.triu(torch.ones(B, T, T), diagonal=1).float()
        attn_scores -= 1e9 * mask
        attn_weights = torch.softmax(attn_scores, dim=-1)

        out = torch.matmul(attn_weights, V).transpose(1, 2).contiguous().view(B, T, D)
        
        # ── Feed-forward (SwiGLU) ────────────────────────────
        ff_out = self.ffn_up(x)
        gate = self.ffn_gate(ff_out)
        out_ff = gate * ff_out
        out = self.ffn_down(out_ff)

        # ── Layer Norm + Residual ────────────────────────────
        x_norm = (x + out) / math.sqrt(2.0)  # RMSNorm approx
        
        return x_norm, attn_weights

# ── Simple Transformer Model ────────────────────────────────
class SimpleTransformer(nn.Module):
    def __init__(self, vocab_size: int, d_model: int = 128, n_layers: int = 4, n_heads: int = 8):
        super().__init__()
        self.d_model = d_model
        self.embed = nn.Embedding(vocab_size, d_model)
        
        # Positional encoding (learned)
        pos_embed = nn.Parameter(torch.randn(512, d_model))  # learned, max seq len 512
        self.register_buffer("pos_embed", pos_embed)
        
        layers = []
        for _ in range(n_layers):
            layers.append(AttentionBlock(d_model, n_heads))
        self.layers = nn.ModuleList(layers)
        
        # Output projection (logits → vocab)
        self.out_proj = nn.Linear(d_model, vocab_size)

    def forward(self, input_ids: Tensor) -> Dict[str, Any]:
        B, T = input_ids.size()
        
        # Embedding + positional encoding
        x = self.embed(input_ids) * (self.d_model ** 0.5)
        for i in range(T):
            x = x + self.pos_embed[i].unsqueeze(0).expand(B, -1)
        
        # Transformer layers
        attn_mask = None
        for layer in self.layers:
            x, mask = layer(x)
            if mask is not None:
                attn_mask = mask
        
        # Output logits
        logits = self.out_proj(x)  # shape: [B, T, vocab_size]
        
        return {
            "logits": logits,           # [batch, seq_len, vocab]
            "attention_mask": attn_mask,  # optional for visualization
        }

# ── Minimal Training Loop ───────────────────────────────────
def train_step(model: SimpleTransformer, input_ids: Tensor) -> Tuple[float, Dict]:
    """One forward + loss step on a batch of sequences"""
    model.train()
    
    # Create target (shifted by 1)
    targets = input_ids[:, 1:].long()
    logits = model(input_ids[:, :-1])["logits"]  # predict the next token
    
    # Cross-entropy over all tokens except the last position
    loss_fn = nn.CrossEntropyLoss(reduction='mean')
    loss = loss_fn(logits.view(-1, -1), targets.view(-1))
    
    return float(loss.item()), {"loss": loss.item()}

# ── Demo ────────────────────────────────────────────────────
if __name__ == "__main__":
    
    # Build a tiny model (for demonstration)
    vocab = ["the", "cat", "sat", "on", "a", "mat", "and", "ate"]
    tok = SimpleTokenizer()
    
    model = SimpleTransformer(vocab_size=len(tok.vocab), d_model=32, n_layers=2, n_heads=4)
    print(f"Model parameters: {sum(p.numel() for p in model.parameters()):,}")
    
    # Sample input (e.g., 5 tokens)
    sample_ids = torch.tensor([[0, 1, 2, 3, 4]])  # "the cat sat on a"
    
    with torch.no_grad():
        outputs = model(sample_ids)
        logits = outputs["logits"]
        
        print(f"\nInput:     {' '.join(tok.inv_vocab[i] for i in sample_ids[0])}")
        print(f"Logits shape: {logits.shape}")  # [1, 5, 8]
    
    # Tiny training example
    batch = torch.randint(0, len(tok.vocab), (4, 32))  # 4 samples of length 32
    loss, info = train_step(model, batch)
    print(f"\nTraining loss: {loss:.4f}")

```
</div>

<div class="takeaways"><strong>Takeaways — Chapter 1: LLM landscape</strong>- Transformer variants differ mainly in attention efficiency, normalization, and feed-forward design — architecture choice drives cost more than raw parameter count.- Scaling laws reward balanced growth of parameters, data, and compute; unbalanced scaling wastes budget.- The minimal PyTorch example shows the moving parts — tokenizer, attention block, residual + norm, output head — that real models scale up.</div>
