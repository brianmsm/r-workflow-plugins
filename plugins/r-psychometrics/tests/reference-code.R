# Read the published R fences so tests execute the actual example code.
reference_code <- function(path, section = NULL) {
  lines <- readLines(path, warn = FALSE)
  if (!is.null(section)) {
    headings <- which(startsWith(lines, "## "))
    selected <- match(paste("##", section), lines[headings])
    stopifnot(!is.na(selected))
    boundaries <- c(headings, length(lines) + 1L)
    lines <- lines[seq.int(boundaries[selected] + 1L, boundaries[selected + 1L] - 1L)]
  }

  code <- character()
  in_r <- FALSE
  for (line in lines) {
    if (!in_r && identical(line, "```r")) {
      in_r <- TRUE
    } else if (in_r && identical(line, "```")) {
      in_r <- FALSE
    } else if (in_r) {
      code <- c(code, line)
    }
  }
  stopifnot(length(code) > 0L, !in_r)
  code
}
