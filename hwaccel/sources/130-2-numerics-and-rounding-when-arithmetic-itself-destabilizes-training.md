# 2. Numerics and rounding: when arithmetic itself destabilizes training [#](#2-numerics-and-rounding-when-arithmetic-itself-destabilizes-training)
Hardware precision choices are not neutral — the rounding behavior of the arithmetic unit changes the optimization dynamics, and several failure modes are *arithmetically induced*, not merely exposed by hardware:

- **Attention entropy collapse** (EMNLP 2025): softmax attention's variance sensitivity makes
attention probabilities concentrate on single tokens; the concentration grows the attention probability matrix norm ‖P‖_F, which explodes gradients and diverges the loss. Entropy-stable attention (QK-LayerNorm, ReLU-kernel attention) prevents it. Attention logit growth is quadratic in parameter norms (small-scale-proxy study, ICLR 2024): instabilities reproduce at small scale under high LR, so they are arithmetically predictable, not bad luck.

- **BF16 FlashAttention gradient blow-up** (arXiv 2609.34272): training healthy for 25B tokens, then
gradient norm grows a thousandfold and loss ends 0.2 nats above FP32 attention — *without a single NaN*. Two causes: a fused multiply-add in the forward softmax (an extreme-input NaN case never fixed in FA-3), and a broken conservation law — the softmax score gradient sums to zero along every row, so the query gradient is blind to where the keys sit as a group; rounding that sum to BF16 leaves a nonzero residue that leaks the mean key into the gradient, and the leak grows exactly as late training makes keys large and attention sharp. Recomputing two layers' attention backward in FP32 removes almost all excess gradient.

- **Low-precision bias accumulation** (WL-PTT ICLR 2026): flash attention in low precision produces
catastrophic loss explosion via two intertwined effects — emergence of similar low-rank attention representations and compounding *biased* rounding errors; a minimal modification to the attention rounding mitigates it. MX-format study (~1,000 models, 2×10¹⁷–4.8×10¹⁹ FLOPs): quantization of layer-norm affine parameters and a small fraction of activations introduces multiplicative gradient bias that triggers runaway divergence at larger compute scales; instabilities avertable/delayable by changing precision schemes mid-training.

- **Quantization time-bomb spikes** (arXiv 2610.38277): delayed, terminal divergences after prolonged
training, preceded by rapidly growing quantization error in the LM head — output-logit growth is the common precursor of loss spikes across cause classes.

- **Overflow mechanics**: fp16 training needs dynamic loss scaling (DeepSpeed's scaler raises
`OVERFLOW!` when it cannot find a scale that avoids overflow); bf16-trained checkpoints reused in fp16 contexts produce NaN loss (Hugging Face debugging docs); TPU-trained models commonly hit this on GPU. The general rule: the format's exponent range decides whether overflow is a scale-tuning problem (fp16+loss-scaling, bf16) or a structural one (fp8/mx without careful scaling).

**Why this matters for "hardware" collapse:** the arithmetic unit's rounding mode, accumulation width, and fused-op ordering are hardware decisions (tensor cores accumulate in fp32 but multiply in the input format; FMA contraction is a hardware/compiler choice). A run that diverges on one backend and not another is often diverging on *rounding*, not on a fault — see the llm numerics note (`llm/sources/numerics-rounding-agent-dumber.md`) for the non-associativity/flip-rate side of the same coin.
