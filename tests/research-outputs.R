# Run from the repository root with Rscript --vanilla tests/research-outputs.R.
# The checks read the actual R examples, render figures and inspect DOCX cells.
run_examples <- function() {
  root <- normalizePath("plugins/r-research-outputs/skills")
  scratch <- tempfile()
  dir.create(scratch)
  old <- setwd(scratch)
  on.exit({
    setwd(old)
    unlink(scratch, recursive = TRUE)
  })

  example <- function(skill, topic) {
    path <- file.path(root, skill, "references", paste0(topic, ".md"))
    lines <- readLines(path, encoding = "UTF-8")
    fences <- which(lines %in% c("```r", "```"))
    env <- new.env(parent = globalenv())
    results <- list()
    for (i in seq(1, length(fences), by = 2)) {
      code <- lines[(fences[i] + 1):(fences[i + 1] - 1)]
      results[[length(results) + 1]] <- eval(parse(text = code), env)
    }
    list(env = env, display = results[[1]], results = results)
  }

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)
  paired <- example("r-research-visualization", "paired-change")
  print(paired$display)
  lines <- ggplot2::layer_data(paired$display, 1)
  points <- ggplot2::layer_data(paired$display, 2)
  stopifnot(
    identical(lines$y, c(6, 9, 8, 7)),
    identical(as.integer(lines$group), c(1L, 1L, 2L, 2L)),
    identical(points$y, c(6, 9, 8, 7, 5))
  )

  plot <- example("r-research-visualization", "intervals")
  print(plot$display)
  intervals <- ggplot2::layer_data(plot$display, 2)
  stopifnot(
    identical(intervals$x, c(1.204, -0.503)),
    identical(intervals$xmin, c(0.302, -1.601)),
    identical(intervals$xmax, c(2.396, 0.398))
  )

  palette <- example("r-research-visualization", "colour-and-access")
  trend <- palette$env$trend
  print(trend)
  paths <- ggplot2::layer_data(trend, 1)
  labels <- ggplot2::layer_data(trend, 3)
  stopifnot(
    setequal(labels$label[labels$x == 3], c("68%", "67%")),
    labels$vjust[labels$label == "68%"] < 0,
    labels$vjust[labels$label == "67%"] > 1
  )
  stopifnot(
    identical(paths$y, c(62, 65, 68, 51, 60, 67)),
    length(unique(paths$linetype)) == 2,
    length(unique(ggplot2::layer_data(trend, 2)$shape)) == 2,
    all(colorspace::contrast_ratio(palette$env$inks, "white") >= 3),
    grepl("51%", ggplot2::get_alt_text(trend), fixed = TRUE)
  )

  panels <- example("r-research-visualization", "panels-and-delivery")
  share <- ggplot2::layer_data(panels$env$share)
  volume <- ggplot2::layer_data(panels$env$volume)
  stopifnot(
    identical(share$y, volume$y),
    is.null(ggplot2::get_labs(panels$env$share)$x),
    is.null(ggplot2::get_labs(panels$env$volume)$x),
    identical(share$x, c(0.4, 0.2, 0.3)),
    identical(volume$x, c(40, 80, 60)),
    all(share$xmin == 0), all(volume$xmin == 0),
    file.size("queues.pdf") > 0
  )

  pct <- example("r-statistical-tables", "valid-percentages")
  rates <- pct$env$rates
  stopifnot(
    all(rates$yes == c(2, 0, 0)),
    all(rates$valid == c(3, 1, 0)),
    all(rates$missing == 1),
    isTRUE(all.equal(rates$percent, c(200 / 3, 0, NA_real_))),
    !is.nan(rates$percent[3])
  )
  flextable::save_as_docx(pct$display, path = "rates.docx")
  cells <- function(path) {
    doc <- officer::read_docx(path)
    officer::docx_summary(doc)$text
  }
  stopifnot(all(c("66.7", "0.0", "—") %in% cells("rates.docx")))

  html <- xml2::read_html(gt::as_raw_html(pct$results[[2]]))
  percentages <- xml2::xml_find_all(html, "//tbody/tr/td[last()]")
  stopifnot(identical(xml2::xml_text(percentages), c("66.7%", "0.0%", "—")))

  table <- example("r-statistical-tables", "estimates")
  stopifnot(
    identical(plot$env$effects, table$env$effects),
    all(c("1.20", "-0.50", "0.30", "-1.60", "2.40", "0.40") %in% cells("effects.docx"))
  )
  message("Verified palette, panels, paired observations, interval coordinates, rates, HTML and DOCX values.")
}

run_examples()
