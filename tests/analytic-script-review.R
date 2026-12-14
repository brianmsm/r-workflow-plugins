# Exercise the agent-side checker without executing the reviewed scripts.
checker <- "plugins/r-analytic-core/skills/r-analytic-coding-principles/scripts/review-script.R"
source(checker)
path <- tempfile("review case ", fileext = ".R")
marker <- tempfile()
check <- function(lines, expected = character()) {
  writeLines(lines, path)
  out <- capture.output(status <- main(path))
  rules <- sub("^.*?\\[([a-z]+)\\].*$", "\\1", out)
  stopifnot(
    all(grepl(":[0-9]+ \\[", out)),
    identical(sort(rules), sort(expected)),
    status == as.integer(length(expected) > 0),
    identical(readLines(path), lines)
  )
}
check(character())
check(c("# library(mice)", '"stats::lm(x)"', "mice::nhanes"))
check(
  c("library('mice'); mice::nhanes", "stats::lm(y ~ x)"),
  rep("namespace", 2)
)
check(c("library(MASS, exclude = 'select')", "MASS::select(x)"))
check(c("library(pkg, character.only = TRUE)", "pkg::x"))
check(c("library(mice)", "detach('package:mice')", "mice::nhanes"))
check(c("d = 1", "library(mice)", "mice::nhanes"), "namespace")
check(
  c("suppressPackageStartupMessages(library(mice))", "mice::nhanes"),
  "namespace"
)
check(c(
  "suppressPackageStartupMessages(library(MASS, exclude = 'select'))",
  "MASS::select(x)"
))
check(c("library(dplyr)", "stats::filter(x)"), "namespace")
check(c("print(x, n = 20)", "for (p in plots) print(p)", "filter(n > 1)"))
check(c("fit_ok <- lavInspect(f, 'converged')", "lavInspect(f, 'nobs')"))
check(
  "print(lavaan::lavInspect(f, what = 'post.check'))",
  c("display", "diagnostic")
)
check("if (interactive()) plot(x)", "interactive")
check(c("imp <- mice::mice(d)", "imp$loggedEvents"), "diagnostic")
check(
  c("imp <- mice(d)", 'print(imp[["loggedEvents"]])'),
  c("display", "diagnostic")
)
check(c(
  "other$loggedEvents",
  "imp <- mice(d)",
  "events <- imp$loggedEvents",
  "if (!is.null(imp$loggedEvents)) imp$loggedEvents",
  "imp <- other",
  "imp$loggedEvents"
))
check(c("forest(fit)", 'pdf("f.pdf")', "forest( fit )", "dev.off()"), "plot")
check(c("plot(x)", "png()", "plot(x)", "invisible(dev.off())"), "plot")
check(c('pdf("f.pdf")', "forest(fit)", "dev.off()"), "device")
check(c("plot(x)", "png()", "plot(x)"), "device")
check(c("plot(x)", 'png("p.png")', "plot(x, col = 2)", "dev.off()"), "device")
check(c("plot(x)", "x <- y", 'pdf("p.pdf")', "plot(x)", "dev.off()"), "device")
check(
  c("plot(x)", 'pdf("p.pdf")', "par(las = 1)", "plot(x)", "dev.off()"),
  "device"
)
check(
  c("grDevices::svg('p.svg')", "plot(x)", "dev.off()"),
  c("namespace", "device")
)
check(
  c(
    "pdf('diag.pdf')",
    "print(plot(imp))",
    "print(densityplot(imp))",
    "dev.off()"
  ),
  c("device", "display", "display")
)
check(c(
  "forest(fit)",
  "plot(x)",
  "dev.new()",
  "other::pdf(x)",
  "'png()'",
  "# pdf()"
))
check(c("pdf(NULL)", "dev.off()", "cairo_pdf('f.pdf')"), rep("device", 2))
check(sprintf("pdf('%s')", marker), "device")
check(c("plot(x)", "plot(x)", "p <- ggplot(d)", "ggsave('p.pdf', plot = p)"))
check("tab <- data.frame(x = 1)", "table")
check("tab = data.frame(x = 1)", "table")
check("tab <- data.frame(x = 1, check.rows = TRUE)")
check("`<-`(x)")
check(c("as.data.frame(x)", "predict(fit, newdata = data.frame(x = 1))"))
check("d <- data.frame(row.names = letters)", character())
check("x |> filter(a > 0)", "pipe")
check(
  c("mutate(first_score = value,", "       second_score = value)"),
  "layout"
)
check('filter(label == "Some long expression containing | or &")')
check(
  "x |> dplyr::mutate(first_score = value, second_score = value)",
  c("pipe", "layout")
)
check(c(
  "x |>",
  "  mutate(",
  "    first_score = value,",
  "    second_score = value",
  "  )"
))
check(strrep("a", 81), "width")
check(sprintf("file.create('%s')", marker))
stopifnot(!file.exists(marker))
run <- function(code, expected) {
  writeLines(code, path)
  status <- system2(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", checker, shQuote(path)),
    stdout = FALSE,
    stderr = FALSE
  )
  stopifnot(status == expected)
}
run("x", 0)
run("print(x)", 1)
run("x(", 2)
unlink(path)

project <- tempfile("review project ")
scripts <- file.path(project, "scripts")
dir.create(scripts, recursive = TRUE)
path <- file.path(scripts, "analysis.R")
code <- c("data.frame(x = 1)", "print(x)", sprintf("file.create('%s')", marker))
writeLines(code, path)
shared <- file.path(project, "RESEARCH.md")
local <- file.path(project, "RESEARCH.local.md")
settings <- function(..., file = shared) {
  writeLines(c("```research-settings-v1", c(...), "```"), file)
}
check_settings <- function(
  args = path,
  table = FALSE,
  display = TRUE,
  status = 1L,
  advisory = character()
) {
  messages <- capture.output(
    findings <- capture.output(actual <- main(args)),
    type = "message"
  )
  stopifnot(
    actual == status,
    any(grepl("[table]", findings, fixed = TRUE)) == table,
    any(grepl("[display]", findings, fixed = TRUE)) == display,
    if (length(advisory)) {
      all(vapply(
        advisory,
        function(text) any(grepl(text, messages, fixed = TRUE)),
        logical(1)
      ))
    } else {
      !length(messages)
    },
    identical(readLines(path), code),
    !file.exists(marker)
  )
}

check_settings(table = TRUE)
check_settings(
  c("--style=neutral", path),
  advisory = "overrides the tidyverse default"
)
# A researcher can copy the actual project guide example without editing it.
guide <- readLines(
  "plugins/r-research-projects/skills/r-research-init/references/project-files.md"
)
start <- which(guide == "````markdown") + 1L
end <- which(guide == "````") - 1L
writeLines(guide[start:end], shared)
stopifnot(
  identical(
    read_research_settings(shared),
    c(`table-style` = "tidyverse", `style-policy` = "prefer")
  )
)
check_settings(table = TRUE)
settings("table-style: base", file = local)
check_settings()
unlink(local)
for (dialect in c("base", "data.table", "neutral")) {
  settings(paste("table-style:", dialect), "future-field: path:with:colons")
  check_settings()
}
settings("table-style: tidyverse")
check_settings(table = TRUE)
settings("table-style: base", file = local)
check_settings()
settings("table-style: tidyverse", "style-policy: require")
check_settings(table = TRUE, advisory = "require ignores local table-style")
check_settings(
  c("--style=neutral", path),
  advisory = c(
    "require ignores local table-style",
    "overrides project table-style tidyverse (required)",
    "Verify an explicit user exception"
  )
)
settings("style-policy: prefer", "table-style: tidyverse", file = local)
check_settings(table = TRUE, advisory = "require ignores local style-policy")
settings("table-style: tidyverse", "style-policy: require", file = local)
check_settings(table = TRUE)
check_settings(
  c("--style=neutral", path),
  advisory = "overrides project table-style tidyverse"
)
settings("table-style: base")
settings("style-policy: require", file = local)
check_settings()
check_settings(
  c("--style=tidyverse", path),
  table = TRUE,
  advisory = "overrides project table-style base (required)"
)
unlink(shared)
settings("table-style: base", file = local)
check_settings()
unlink(local)

writeLines(
  c(
    "table-style: base",
    "```text",
    "table-style: base",
    "```",
    "````markdown",
    "```research-settings-v1",
    "table-style: base",
    "```",
    "````",
    "~~~markdown",
    "```research-settings-v1",
    "table-style: base",
    "```",
    "~~~"
  ),
  shared
)
check_settings(table = TRUE)
writeLines(
  c(
    "<!-- Previous settings",
    "```research-settings-v1",
    "table-style: base",
    "```",
    "-->",
    "<!-- A single-line comment -->",
    "```markdown",
    "<!-- Literal marker in a code example",
    "```",
    "```research-settings-v1",
    "table-style: tidyverse",
    "```"
  ),
  shared
)
check_settings(table = TRUE)
for (opening in c(
  "```research-settings-v2",
  "```research-settings-v1 ",
  "  ```research-settings-v1"
)) {
  writeLines(c(opening, "table-style: base", "```"), shared)
  check_settings(
    display = FALSE,
    status = 2L,
    advisory = "Expected the exact opening fence"
  )
}
settings("table-style: base", "table-style: neutral")
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "Duplicate setting table-style"
)
settings("table-style base")
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "Expected a key: value line"
)
settings("table-style: other")
check_settings(
  c("--style=neutral", path),
  display = FALSE,
  status = 2L,
  advisory = "Invalid value for table-style"
)
settings("style-policy: other")
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "Invalid value for style-policy"
)
settings("style-policy: require")
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "require needs a specific table-style"
)
settings("style-policy: require", "table-style: neutral")
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "require needs a specific table-style"
)
settings("table-style: base")
settings("table-style: unsupported", file = local)
check_settings(display = FALSE, status = 2L, advisory = "RESEARCH.local.md:2")
unlink(local)
writeLines(c("```research-settings-v1", "table-style: base"), shared)
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "Unclosed research-settings-v1 block"
)
writeLines(
  rep(c("```research-settings-v1", "table-style: base", "```"), 2),
  shared
)
check_settings(
  display = FALSE,
  status = 2L,
  advisory = "Duplicate research-settings-v1 block"
)

settings("table-style: base")
marker_files <- file.path(scripts, c("project.Rproj", "_quarto.yml"))
for (boundary in marker_files) {
  writeLines("", boundary)
  check_settings(table = TRUE)
  # A manuscript can be a Quarto project inside a larger study.
  check_settings(c(paste0("--project=", project), path))
  unlink(boundary)
}
git_marker <- file.path(scripts, ".git")
writeLines("", git_marker)
check_settings()
unlink(git_marker)
dir.create(git_marker)
check_settings()
writeLines("ref: refs/heads/main", file.path(git_marker, "HEAD"))
check_settings(table = TRUE)
unlink(git_marker, recursive = TRUE)
writeLines("gitdir: ../.git/worktrees/study", git_marker)
check_settings(table = TRUE)
unlink(git_marker)
settings("table-style: tidyverse", "style-policy: require")
nested_local <- file.path(scripts, "RESEARCH.local.md")
settings(
  "table-style: base",
  "guidance: concise",
  "code: hide",
  file = nested_local
)
check_settings(table = TRUE)
check_settings(c(paste0("--project=", scripts), path))
unlink(shared)
check_settings()
# A local-only study inside a larger repository is still discoverable.
for (boundary in file.path(project, c(".git", "team.Rproj", "_quarto.yml"))) {
  writeLines("gitdir: ../.git/worktrees/team", boundary)
  check_settings()
  check_settings(c(paste0("--project=", project), path), table = TRUE)
  settings("table-style: tidyverse", "style-policy: require")
  check_settings(table = TRUE)
  unlink(c(shared, boundary))
}
settings("table-style: base")
unlink(nested_local)
writeLines("# A nested project", file.path(scripts, "RESEARCH.md"))
check_settings(table = TRUE)
check_settings(c(paste0("--project=", project), path))
check_settings(
  c(paste0("--project=", project), path, "--style=tidyverse"),
  table = TRUE,
  advisory = "overrides project table-style base"
)
for (arg in c("--style=base", "--style", "--project=", "--unknown")) {
  check_settings(
    c(arg, path),
    display = FALSE,
    status = 2L,
    advisory = "Usage:"
  )
}
check_settings(
  c("--style=neutral", "--style=tidyverse", path),
  display = FALSE,
  status = 2L,
  advisory = "Usage:"
)
unlink(project, recursive = TRUE)
