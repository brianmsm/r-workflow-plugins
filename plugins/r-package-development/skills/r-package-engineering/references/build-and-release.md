# Build and release checks

Build in a scratch directory with the package path as input. Use the actual `Package` and `Version` from `DESCRIPTION` to identify the resulting tarball.

```sh
R CMD build /path/to/observedsummary
R CMD check observedsummary_0.0.1.tar.gz
```

Inspect the tarball file list for unintended data, credentials, reports and development artifacts. Review any `.Rbuildignore` changes against that list. Check the source tarball that would be distributed. A check of the source directory can miss differences introduced during the build. [Writing R Extensions](https://cran.r-project.org/doc/manuals/r-release/R-exts.html)

## Investigate check results

Read `00check.log` and any associated installation, example or test output under the check directory. Record the command, R version, platform, statuses, skipped steps and cause of unresolved diagnostics. Match the failure to its stage.

- **Install or load:** inspect `00install.out`, dependency declarations, generated namespace directives and files that the build included. Reproduce with the installed package in a fresh R process using the intended library.
- **Documentation or examples:** compare the reported topic's usage with the function signature and regenerate from the documentation source. Review the example transcript for undeclared packages, files, options or an assumed working directory.
- **Behavior:** inspect the failing test transcript and rerun the smallest public call with independently known expected output. Keep fixture preparation and meaningful failure diagnostics near the regression test.

If a scoped check omits a component (for example `--no-manual` where PDF tools are unavailable), report the omitted step. Retain the relevant log excerpt for the handoff.

## Release to the intended channel

- Review `DESCRIPTION` metadata and dependencies, licensing and redistribution rights, user-facing changes and any migration notes. Check the supported R and OS combinations that matter to the package. For GitHub CI, adapt the maintained R check workflow to the project's dependency and system-library needs. Inspect the check results for each relevant job. [r-lib/actions](https://r-lib.github.io/actions/index.html)
- For a documentation site, build locally with `pkgdown::build_site(preview = FALSE)` from the package root. Inspect the generated reference and articles for missing topics, stale API names or example failures. Deployment is a separate action. [pkgdown site build](https://pkgdown.r-lib.org/reference/build_site.html)

## Is CRAN the right channel?

Choose CRAN for broadly useful, redistributable software when a maintainer can respond to checks, user reports and downstream breakage. For a private workflow, rapidly changing prototype or restricted inputs required at runtime, consider a versioned internal repository or source archive. A public development repository can support early feedback.

For a CRAN release, follow the current [repository policy](https://cran.r-project.org/web/packages/policies.html) and [submission checklist](https://cran.r-project.org/web/packages/submission_checklist.html).

1. Confirm the name, informative description, maintainer email, rights and dependency availability. Increase the published version for an update. Check reverse dependencies. Contact affected maintainers with suggested adaptations, allow at least two weeks for breaking changes and describe the outreach in the submission.
2. Build with current R-release or R-patched. Run `R CMD check --as-cran` on the exact candidate tarball with current R-devel. If unavailable, explain the use of current R-patched or release R in the submission. Check portability including Windows. Obtain authorization for any external upload, including remote build services. Resolve errors, warnings and significant notes, explaining any unavoidable diagnostics.
3. With authorization, use the [submission form](https://cran.r-project.org/submit.html) and have the maintainer confirm by email. Track the response before uploading again. Address feedback in the resubmission comments. After acceptance, verify the published version and monitor check results. [R Packages release workflow](https://r-pkgs.org/release.html)
