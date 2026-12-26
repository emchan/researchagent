# Method and tooling [#](#method-and-tooling)
`ctags`, `cscope` and `clang` are not installed in this environment, so the analyzer uses two static front-ends:

- **Python — `ast` (stdlib).** Parse each tracked `*.py` file that mentions a capability
keyword; index every `FunctionDef`/`AsyncFunctionDef`; record every `Call` together with its enclosing function, giving caller→callee edges. Cannot resolve dynamic dispatch or decorators that wrap a function at runtime.

- **C/C++ — `git grep` index + regex.** Search the tracked tree for capability API names
(`ggml_backend_dev_supports_op`, `urDeviceGetInfo`, `cudaDeviceGetAttribute`, `hipDeviceGetAttribute`, `CompileGraph`, …), take the definition site and the call sites from the indexed lines. Macro-generated definitions and aliases can be missed.

Both are *static* approximations: virtual/dynamic calls are not resolved. Same-named capability methods on different backend classes (e.g. vLLM's `Platform` subclasses) are grouped by method name in the tables, so a caller edge means 'calls a method with this name', not a proven dynamic dispatch to a specific class.
