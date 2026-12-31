# 5. LLMs: machines that learned language by predicting the next word

## The one-sentence idea

A **large language model ([LLM](../llm/index.html))** is a neural network trained on a colossal amount of text
to do one humble thing — guess the most plausible **next token** — and, trained at
sufficient scale, that single skill produces systems that can summarize, code, translate,
and converse, because predicting text well forces learning an enormous amount about the
world the text describes.

## Tokens: language chopped into statistical chunks

Models don't read letters or words; they read **tokens** — frequent letter-chunks
("the", "ing", "Ġhello") learned from data. Typical text becomes ~0.75 tokens per English
word. Everything the model knows enters as token IDs, each converted to a list of numbers
(an **embedding**) that the network can compare and combine. Numbers, rare words, and
code get chopped into unusual pieces — a fact that explains many quirks (for instance,
LLMs counting letters in a word they never see letter-by-letter).

## The transformer and attention: every word looks at every other word

The architecture behind modern LLMs (the **transformer**, 2017) layers two operations:

- **Attention:** each token computes a relevance score for every earlier token (a dot
  product — Chapter 3 — passed through a softmax), then gathers a weighted blend of their
  information. It is a soft, learnable "look at the relevant parts" mechanism; multiple
  parallel **heads** look in different ways.
- **Feed-forward layers:** per-token transformations that process what attention gathered.

Stacks of these blocks (dozens deep, billions of parameters) turn token embeddings into
context-aware representations, ending in a probability distribution over the next token.

## Training in stages: from parrot to assistant

1. **Pretraining:** predict-the-next-token over trillions of tokens (books, web, code).
   This is where nearly all compute goes, and where world knowledge and reasoning patterns
   are absorbed implicitly.
2. **Instruction tuning (SFT):** fine-tune on examples of questions with good answers, so
   the model follows instructions instead of merely continuing text.
3. **Preference/RLHF-style alignment:** tune against human (or model-judged) preferences
   so outputs are helpful, harmless, and formatted usefully. This stage is why raw
   capability and product behavior often feel like different models.

## Inference: prefill, decode, and the [KV](../llm/index.html) cache

At run time the model works in two modes:

- **Prefill:** process your whole prompt at once (a big parallel matmul workload).
- **Decode:** generate one token at a time, each requiring a forward pass. To avoid
  recomputing attention over the past, the system caches per-token keys/values — the
  **KV cache** — whose size grows with context length and batch size and often becomes
  the binding constraint on how many users one GPU can serve.

Each generated token is sampled from the predicted distribution — **temperature** controls
how flat or peaked that distribution is (low = deterministic, high = adventurous). The
**context window** is the maximum token span the model can attend over at all.


![Prefill builds the KV cache; decode reads it one token at a time](../assets/fig-prefill-decode.svg)

## What LLMs are, and are not

- They are superb **statistical pattern engines**: excellent at drafting, summarizing,
  translating, coding boilerplate, and reasoning-like text patterns.
- They are not databases and not oracles: they can state falsehoods fluently
  (**hallucination**), their arithmetic is approximate unless given tools, and probing
  what they "know" requires care — which is why the other subprojects (verification,
  evaluation, hardware) exist.
- Multimodal models extend the same idea to images/audio/video tokens; **agents** wrap LLMs
  in loops with tools (search, code execution) and memory. Both build on, and inherit the
  limits of, the next-token core.

**Check yourself**

1. Why does the KV cache grow linearly with the number of tokens generated, and why does
   that matter for serving many users at once?
2. Lowering temperature makes outputs more repeatable — what does it do to the sampling
   distribution, in one sentence?
3. Why can an LLM write plausible Python yet miscount the letters in "strawberry"?

**Go deeper in researchagent:** [`llm`](../llm/index.html) surveys architectures and
trends properly; [`agentic-ecosystem`](../agentic-ecosystem/index.html) covers agents,
serving, and cost; the Kernel Academy track (in this subproject) derives attention and
KV-cache kernels operation by operation.

<div class="takeaways"><strong>Takeaways — Ch 5</strong>
<ul>
<li>An LLM learns by predicting the next token from tokenized text represented as numeric embeddings.</li>
<li>Transformers stack attention, which gathers information from relevant earlier tokens, with per-token feed-forward layers.</li>
<li>Development proceeds through pretraining, instruction tuning, and preference or RLHF-style alignment.</li>
<li>Inference splits into parallel prefill and one-token-at-a-time decode, with the KV cache growing as context and batch grow.</li>
<li>LLMs are statistical pattern engines rather than databases or oracles, so hallucination and approximate arithmetic remain possible.</li>
</ul></div>
