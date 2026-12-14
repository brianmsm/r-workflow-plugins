# Run from the repository root with Rscript --vanilla tests/rmarkdown.R.
test_rmarkdown <- function() {
  if (!rmarkdown::pandoc_available()) {
    stop("R Markdown could not find Pandoc. Check PATH or RSTUDIO_PANDOC.")
  }

  scratch <- tempfile("rmarkdown-")
  dir.create(scratch)
  on.exit(unlink(scratch, recursive = TRUE), add = TRUE)

  example <- file.path(
    "plugins", "rmarkdown-workflows", "skills", "rmarkdown-maintenance",
    "references", "fuel-economy.Rmd"
  )
  stopifnot(file.copy(example, scratch))
  report <- file.path(scratch, "fuel-economy.Rmd")

  default <- rmarkdown::render(report, quiet = TRUE, envir = new.env())
  variant <- rmarkdown::render(
    report,
    params = list(cylinders = 6),
    output_file = "fuel-economy-six.html",
    quiet = TRUE,
    envir = new.env()
  )
  stopifnot(
    basename(default) == "fuel-economy.html",
    basename(variant) == "fuel-economy-six.html"
  )
  # Read both files after the second render to catch overwrites.
  default_html <- xml2::read_html(default)
  variant_html <- xml2::read_html(variant)
  default_text <- xml2::xml_text(xml2::xml_find_first(default_html, "//p"))
  variant_text <- xml2::xml_text(xml2::xml_find_first(variant_html, "//p"))
  stopifnot(
    gsub("[[:space:]]+", " ", default_text) == paste(
      "For 4 cylinders, the sample includes 11 cars.",
      "Mean fuel economy is 26.66 miles per gallon."
    ),
    gsub("[[:space:]]+", " ", variant_text) == paste(
      "For 6 cylinders, the sample includes 7 cars.",
      "Mean fuel economy is 19.74 miles per gallon."
    ),
    length(xml2::xml_find_all(default_html, "//*[@id='TOC']//a")) == 1L,
    length(xml2::xml_find_all(variant_html, "//img[starts-with(@src, 'data:image/')]")) == 1L
  )

  word <- rmarkdown::render(
    report,
    output_format = "word_document",
    params = list(cylinders = 6),
    quiet = TRUE,
    envir = new.env()
  )
  docx_files <- unzip(word, list = TRUE)$Name
  word_xml <- unzip(word, files = "word/document.xml", exdir = scratch)
  document <- xml2::read_xml(word_xml)
  word_text <- xml2::xml_text(xml2::xml_find_all(document, ".//w:p", xml2::xml_ns(document)))
  stopifnot(
    basename(word) == "fuel-economy.docx",
    any(grepl("For 6 cylinders, the sample includes 7 cars.", word_text, fixed = TRUE)),
    any(grepl("Mean fuel economy is 19.74 miles per gallon.", word_text, fixed = TRUE)),
    any(grepl("Fuel economy by weight for the selected cylinder count.", word_text, fixed = TRUE)),
    any(startsWith(docx_files, "word/media/"))
  )

  knitted <- rmarkdown::render(
    report,
    run_pandoc = FALSE,
    clean = FALSE,
    quiet = TRUE,
    envir = new.env()
  )
  stopifnot(
    endsWith(knitted, ".knit.md"),
    "For 4 cylinders, the sample includes 11 cars." %in% readLines(file.path(scratch, knitted)),
    !is.null(attr(knitted, "intermediates"))
  )
}

test_rmarkdown()
cat(
  "R Markdown renders passed: default HTML, parameterized HTML and DOCX, knitted Markdown.",
  "\n"
)
