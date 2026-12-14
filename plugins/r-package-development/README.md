# R Package Development

**Release 0.1.0** · `r-package-development-v0.1.0`

Use [`r-package-engineering`](skills/r-package-engineering/SKILL.md) to scope a new package or contribute to an existing one. It covers API and class design, dependency choices, documentation, testing and release checks. For example, ask the agent to add a regression test for an exported function and verify the source tarball in a fresh session.

The [worked example](skills/r-package-engineering/references/worked-package.md) builds a small package from synthetic inputs. Run its integration test from the repository root with `Rscript --vanilla tests/package-development.R`. It requires R, roxygen2 and testthat (edition 3 support). It also builds the [result interface](skills/r-package-engineering/references/result-interfaces.md) and checks S3 dispatch with only the package namespace loaded. See [performance and compiled code](skills/r-package-engineering/references/performance-and-native-code.md) for a separate, optional compiler exercise. A synthetic fit comparison exercises a shared convergence check. For the package, it generates documentation, builds a source tarball, and checks installation, examples, and tests under `R CMD check --no-manual` in a temporary directory.
