# TxVerify — README code samples

Source: [https://github.com/mlc-ai/tx-verify](https://github.com/mlc-ai/tx-verify) README (fetched 2026-12-06)

<a id="bash"></a>
### Shell
These are the TxVerify build/run commands: fetch the Lean cache, then run the build script that verifies the compiled PTX of the target kernels. They show how a user invokes the verifier end-to-end.

```
lake exe cache get
Tools/build.sh                                  # lake --wfail build, serialized
lake env lean Tests/Kernel/Statements.lean             # theorem statements and axioms
lake env lean Tests/Kernel/Contract.lean               # contract text (rerun after comment-only edits)
TXVERIFY_BUILD=1 env -u PYTHONPATH python3 -m pytest -q -p no:cacheprovider tests
python3 Tools/contract_index.py --check         # rule index in Core/README.md
python3 Tools/coredoc.py --check                # docs/core is current
python3 Tools/reading_uses.py --lean            # interpretation disclosures
pre-commit run --all-files                      # text checks, quotes, lint
```
