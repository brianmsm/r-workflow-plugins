# Performance and compiled boundaries

## Locate a user-visible cost

1. Reproduce a representative task including realistic sizes, missingness and object classes. Record elapsed time, memory pressure and the expected value. Separate installation, cold startup, model fitting, extraction and rendering. Use `system.time()` for an end-to-end pass. Profile repeated work with [profvis](https://profvis.r-lib.org/) or `Rprof()` and `summaryRprof()`. Sampling can miss very short calls.
2. Fix the algorithm and repeated work first. Reuse an invariant decomposition or one fitted model where assumptions match. Keep caches bounded, keyed by every material input and free of private records. Avoid growing vectors or binding a data frame on every iteration.
3. Prefer a vectorized primitive when its semantics and allocation costs fit. A preallocated `for` loop is appropriate for recurrences, early exits and irregular work. A map can clarify independent calls but guarantees no speedup. Avoid an enormous intermediate matrix just to remove a loop. Chunk the work when peak memory dominates.
4. Compare alternatives on the same inputs outside setup. With [bench::mark](https://bench.r-lib.org/reference/mark.html) keep result checking enabled and examine median time, allocations and garbage collection. Check peak process memory separately for native allocations. Attribute differences, missing values, ties, weights and numerical tolerances matter. Validate again end to end. Avoid brittle wall-clock assertions in unit tests.
5. For parallel execution account for startup, data transfer, RNG streams and nested BLAS threads. Let callers control resources. Keep a serial fallback and test order and reproducibility. Do not silently use all cores.

For example, compare `rowMeans(x)` with `apply(x, 1, mean)` on the same numeric matrix. Confirm names, empty dimensions and missing-value handling first. A result on one machine does not justify rewriting unrelated code. See [Advanced R on profiling](https://adv-r.hadley.nz/perf-measure.html).

## Introduce compiled code only for a measured bottleneck

Keep one stable R entry point for validation, defaults, classes and conditions. Pass plain, explicitly typed inputs into a private kernel. Batch small calls. Specify indexing, lengths, missing values, overflow and ownership at the boundary. Keep R API calls on the main thread. Translate native exceptions or panics through the binding's supported mechanism. Retain a small reference implementation for parity tests.

| Existing environment | Integration route | Verify |
| --- | --- | --- |
| C++ using cpp11 | In a new package use `usethis::use_cpp11()`, put registered functions in `src/`, then regenerate with `cpp11::cpp_register()`. | Check LinkingTo, generated wrappers, registered routines, namespace, headers and the required standard. [cpp11](https://cpp11.r-lib.org/articles/cpp11.html) |
| Rcpp | Use [use_rcpp](https://usethis.r-lib.org/reference/use_rcpp.html) and `Rcpp::compileAttributes()` with the project's attributes. | Preserve existing build flags and review generated exports. Do not mix binding systems for convenience. |
| Rust | In a disposable branch inspect [rextendr::use_extendr()](https://extendr.github.io/rextendr/reference/use_extendr.html) before scaffolding. Keep Rust code in the crate, declare exports and regenerate R wrappers with the installed version's documented tools. | Check Cargo dependencies, locks, licences, compiler requirements, build scripts and offline source installation on target systems. |
| Existing C or Fortran | Follow the package's registered native interface. | Check symbol registration, argument conventions, memory protection and portability against [Writing R Extensions](https://cran.r-project.org/doc/manuals/r-release/R-exts.html). |

Inspect the scaffold diff before adopting it. Never edit generated bindings as the implementation. Test the built tarball in a clean library, including the first load and a real call. Check unsupported platforms and toolchains before promising a binary or submission. Include compilation and conversion costs in the deployment decision.

### Optional bridge smoke test

This intentionally trivial kernel checks the bridge only. Keep `abs(x)` in ordinary R. The input contract is a plain double vector. Missing and non-finite values pass through the usual floating-point absolute value operation.

```cpp
#include <cpp11.hpp>
#include <cmath>

[[cpp11::register]]
cpp11::writable::doubles absolute_values(cpp11::doubles x) {
  cpp11::writable::doubles out(x.size());
  for (R_xlen_t i = 0; i < x.size(); ++i) {
    out[i] = std::fabs(x[i]);
  }
  return out;
}
```

With a working compiler and the development dependencies of cpp11 (including decor), use `cpp11::cpp_source()` on the snippet in a temporary directory. Compare against `abs()` before attempting a package build. A standalone compilation does not verify installed dispatch or speed.
