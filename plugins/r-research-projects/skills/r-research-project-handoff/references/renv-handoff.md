# Prepare and test a handoff with renv

## Choose the action from the project state

- **Adopt in a project that has no lockfile.** From the project root, use `renv::init()` when the user has chosen to adopt renv. It creates project infrastructure, sets up the local library and normally discovers and records dependencies. Review the existing `.Rprofile` first. Use `renv::init(bare = TRUE)` if deliberately starting with an empty project library and selecting packages explicitly.
- **Recreate an existing environment.** Open a trusted copy from the project root with the documented R version and project startup enabled. Inspect `.Rprofile` before executing it. Run `renv::restore()` to restore the project's lockfile and then run `renv::status()` to inspect synchronization. Restart R before running the analysis if packages already loaded in that session were replaced.
- **Record an intentional change.** Run the affected analysis in the updated environment, then use `renv::snapshot()` and review the resulting changes to versions and sources. When implicit discovery misses dynamically loaded packages, inspect `renv::dependencies()`. Declare direct dependencies in `DESCRIPTION` and use the explicit snapshot type if that fits the project. Verify that every required dependency is represented and obtainable with the recipient's access. Avoid replacing a known lockfile to make a restore error disappear.

Include `renv.lock`, the project `.Rprofile`, `renv/activate.R` and `renv/settings.json` in the handoff, along with any intentional ignore or profile settings. Project libraries and caches are local build products. A lockfile records package sources and versions and records the R version. Set up that version of R and any external tools, compilers or system libraries separately. A machine-local package path needs an approved, recipient-accessible source.

## Minimal analysis and README excerpt

Save this as `analysis.R` in a new demonstration project. It uses the public `airquality` dataset bundled with R and `jsonlite` for the requested artifact.

```r
ozone <- airquality$Ozone
result <- list(
  observed_days = sum(!is.na(ozone)),
  mean_ozone_ppb = mean(ozone, na.rm = TRUE)
)
jsonlite::write_json(result, "ozone-summary.json", auto_unbox = TRUE)
```

For a new demonstration project, the author can run `renv::init(bare = TRUE)`, install the dependency with `renv::install("jsonlite")`, source the script to check the artifact, and capture the working environment with `renv::snapshot()`. The recipient opens a fresh R session at the project root with normal project startup, runs the following once for setup, and sources `analysis.R` in the restored environment.

```r
renv::restore()
renv::status()
```

```r
source("analysis.R")
```

Check `ozone-summary.json` for 116 observed days out of 153 and a mean of about 42.1293 ppb. A fresh command-line rerun from the restored project root can use `Rscript analysis.R` with project startup enabled. `Rscript --vanilla` suppresses `.Rprofile` and therefore automatic activation. If using it in a test, load the intended project environment explicitly.

## Troubleshoot before changing the environment

- If status and the lockfile disagree, identify whether a dependency is missing, the R version differs, the wrong profile or project root is active, or the library has drifted. If automatic activation is bypassed, inspect startup flags and overrides such as `R_PROFILE_USER`. Verify package versions in the environment that actually produced the output.
- If restore fails, inspect the first failing package, the recorded source and version, repository access, and any build or system-library error. Resolve that condition or document the blocker. A successful cache-based rerun verifies local recovery but leaves fresh retrieval untested.
- If the code runs but results differ, compare input versions and sample counts first, then model options, seeds, package and external tool versions, platform settings and the relevant output values. Use a meaningful numeric tolerance where binary identity is unnecessary. Distinguish a synthetic smoke test from real-input reproduction.

## Sources

- Posit's [renv introduction and collaboration guidance](https://rstudio.github.io/renv/articles/renv.html), [restore reference](https://rstudio.github.io/renv/reference/restore.html), [snapshot reference](https://rstudio.github.io/renv/reference/snapshot.html) and [dependency discovery reference](https://rstudio.github.io/renv/reference/dependencies.html).
- R documents which [startup files](https://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html) run and which [Rscript options](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/Rscript.html) change startup behavior.
- Wilson and colleagues describe practical research organization, documentation and collaboration. [Good enough practices in scientific computing](https://doi.org/10.1371/journal.pcbi.1005510).
