# 4. AI and machine learning: prediction machines tuned by feedback

## The one-sentence idea

Machine learning replaces hand-written rules with **adjustable knobs**: show the machine
many examples, measure how wrong its guesses are, and nudge every knob a little in the
direction that made the guesses better — repeat until useful.

## Training is tuning; inference is using

![Training loop and overfitting vs generalization](../assets/fig-training-loop.svg)

Two phases, never to be confused:

- **Training:** the machine makes guesses on examples whose answers we know, computes a
  **loss** (a single number saying how wrong it was), and adjusts its knobs to reduce the
  next loss. This is the expensive phase — GPUs, clusters, days.
- **Inference:** the tuned machine answers new questions. Cheap per question, but at
  planet scale the inference bill dominates.

The knobs are called **parameters** or **weights**; modern models have billions. Nobody
sets them by hand — an algorithm called **gradient descent** does: imagine standing in a
foggy valley of possibilities, feeling the slope under your feet with each step (the
**gradient** is just "which way is downhill?"), and stepping downhill repeatedly. The
valley is the loss landscape; each knob is one dimension of it. **Backpropagation** is the
bookkeeping trick that computes every knob's slope in one efficient pass.

A nursery version: to teach a toy ball-thrower, you don't derive physics — you throw,
watch where the ball lands, adjust the arm angle slightly, throw again. Gradient descent
is that loop, automated, over billions of knobs at once.

## Neural networks: stacked layers of dot products

A **neural network** chains simple units: each unit takes a dot product of its inputs with
its knob-weights (Chapter 3), bends the result through a simple S-shaped or clipped
nonlinearity, and passes it on. Stack enough layers and the composition can approximate
wildly complex patterns — images, language, protein shapes — from raw examples alone.
Dozens of architectures (convolutions for images, transformers for sequences in Chapter 5)
differ mainly in *how* information flows between layers.

## Generalization: the whole point, and the main trap

A model that memorizes its training examples but fails on new ones has **overfit** — like a
student who memorizes past exam answers without learning the subject. Practitioners guard
against it by holding out **test data** the model never trained on: its score there is the
honest estimate of usefulness. Bigger models, more data, and regularization (gentle
pressure against extreme knob settings) all push toward generalization, up to limits set
by data quality.

Two consequences worth internalizing before reading any AI claim:

1. **Benchmarks are exams.** A model can be tuned to an exam; always ask what data the
   score came from and whether it resembles your real task.
2. **Errors are statistical.** A trained model is a very sophisticated pattern-matcher, not
   a logic engine; it can be confidently, fluently wrong (Chapter 5 returns to this).

## Where the compute goes

Training cost grows with parameters × data × epochs (passes over the data). Because the
work is dominated by matrix multiplications (Chapter 3) executed in enormous parallel
batches (Chapter 2), training is a GPU-cluster activity; inference is streaming weights
instead (Chapter 6). "Scaling laws" — empirical curves showing loss falling predictably as
models, data, and compute grow — explain why frontier AI is an industrial-scale endeavor.

**Check yourself**

1. In one sentence each: what is the loss for, and what does the gradient tell you?
2. A model scores 99% on its training set and 55% on held-out data. Diagnosis?
3. Why is it misleading to say a trained model "understands" in the same way a student
   does? What *has* it actually captured?

**Go deeper in researchagent:** [`llm`](../llm/index.html) tracks architectures and
benchmarks; [`applications`](../applications/index.html) evaluates real-world uses and
their failure modes; [`tensorverify`](../tensorverify/index.html) asks what can be *proved*
about these systems.

<div class="takeaways"><strong>Takeaways — Ch 4</strong>
<ul>
<li>Machine learning tunes adjustable parameters by measuring loss and stepping downhill via gradients, computed efficiently by backpropagation.</li>
<li>Training fits the model on known examples; inference applies the tuned model to new questions.</li>
<li>Neural networks stack dot products with nonlinearities, with architectures differing mainly in how information flows between layers.</li>
<li>Generalization to held-out data is the real test; memorizing training examples is overfitting.</li>
<li>Trained models are statistical pattern-matchers, not logic engines, so they can be confidently and fluently wrong.</li>
</ul></div>
