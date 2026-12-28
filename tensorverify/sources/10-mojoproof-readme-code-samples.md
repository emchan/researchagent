# MojoProof — README code samples

Source: [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof) README (fetched 2026-12-06)

## sh
This fetches a reference file (a Lean toolchain or source) from GitHub, illustrating the bootstrap step for reproducing the verification environment.

<code>curl [https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh](https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh) -sSf | sh
source ~/.elan/env
git clone [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof)
cd MojoProof
lake exe cache get
lake build</code></pre>
<a id="lean"></a>
## lean
<p class="code-expl" data-expl="1">This MojoProof example imports a verified kernel module (Vsub) and prints its axioms, showing how a consumer checks exactly which assumptions a proved kernel relies on.

<code>import MojoProof.Kernels.Vsub

#print axioms MojoProof.Kernels.vadd.correct
#print axioms MojoProof.Kernels.vsub.correct</code></pre>
## sh
<p class="code-expl" data-expl="1">This command type-checks the Axioms.lean file with the project's Lean toolchain, the standard way to confirm the axiom set a proof depends on.

```
lake env lean Axioms.lean
```
