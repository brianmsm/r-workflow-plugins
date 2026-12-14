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
