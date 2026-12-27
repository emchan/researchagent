Source: [https://github.com/gpu-verifier/sentryward](https://github.com/gpu-verifier/sentryward) README (fetched 2026-12-06)

### Shell
These are the SentryWard install and invocation commands: install the package, then run the synchronization/race/lifetime checks against a kernel library. They illustrate the tool's command-line surface.

<code>pip install sentryward                # the synchronization check, including race freedom
pip install "sentryward[reference]"   # adds PyTorch for reference equivalence</code></pre>
### Shell
<p class="code-expl" data-expl="1">This SentryWard example runs the synchronization check (including the well-synchronization and race-freedom obligations) over a kernel, showing the verifier's check categories in one command.

<code># Run the synchronization check, including race freedom
sentryward kernel.ptx --input input.json > output.json

# Override one analysis assumption for this invocation
sentryward kernel.ptx --input input.json --assume order_independent_atomics

# Accepted keys and repository defaults
sentryward --list-assumptions

# Also check equivalence to a PyTorch reference
sentryward kernel.ptx \
  --input input.json \
  --reference reference.py \
  --reference-binding reference_binding.json \
  --timeout 500 \
  --memory-limit-mib 81920 > output.json</code></pre>
<a id="python"></a>
## python
<p class="code-expl" data-expl="1">This<div class="takeaways">**Takeaways — SentryWard**- SentryWard targets warp-specialized kernels where producer/consumer hand-off dominates.- Barrier and shared-memory modeling is the technical center of gravity.- Its samples show the concurrency model explicitly, unlike purely functional checkers.</div>
 Python example drives SentryWard programmatically: import the verifier, call verify on a kernel, and inspect the result — the library API surface for embedding the checks in a build pipeline.

Code: ThisTakeaways — SentryWardSentryWard targets warp-specialized kernels where producer/consu

<code>from sentryward import verify

result = verify(
    "kernel.ptx",
    input="input.json",
    reference="reference.py",                    # optional
    reference_binding="reference_binding.json",  # optional
    timeout_seconds=500,
    memory_limit_mib=None,                       # default budget: 90% of the memory the process may use
    assumptions={"order_independent_atomics": True},  # optional
)
print(result["result"], result["checks"])</code></pre>
<a id="sh"></a>
## sh
<p class="code-expl" data-expl="1">These MojoProof setup commands install the package with its reference-dependency extra and create a virtualenv, the first steps toward machine-checking a compiled Mojo kernel.

`python -m pip install ".[reference]"`</pre>
## sh
<p class="code-expl" data-expl="1">These MojoProof build commands create the Lean environment and run the example kernels, showing how the proofs are built and exercised from a clean checkout.

<code>make venv
build/venv/bin/python -m pip install ".[reference,dev]"
make rerun-examples</code></p<div class="takeaways">**Takeaways — MojoProof**- MojoProof machine-checks compiled Mojo kernels in Lean.- It tests whether non-CUDA front ends can reach the same assurance level.- Treat sample proofs as existence proofs for the flow, not kernel guarantees.</div>
re>
## sh
<p class="code-expl" data-expl="1">This MojoProof command reruns the example kernels with custom run arguments, illustrating how the proof artifacts are regenerated against different kernel configurations.

```
make rerun-examples EXAMPLE_RUN_ARGS="--name pytorch__aten_MultiMarginLoss__sm_100a --timeout 500"
```
