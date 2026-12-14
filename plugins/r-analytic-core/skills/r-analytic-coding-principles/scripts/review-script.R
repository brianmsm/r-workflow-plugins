# Agent-side review for standalone analytical scripts. Parse only, never source.
review <- function(path) {
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  tree <- parse(text = lines, keep.source = TRUE)
  if (!length(tree)) {
    return(0L)
  }
  tokens <- getParseData(tree, includeText = TRUE)

  children <- split(seq_len(nrow(tokens)), tokens$parent)
  child <- function(id) tokens[children[[as.character(id)]], ]
  node <- function(id) tokens[match(id, tokens$id), ]
  issues <- 0L
  flag <- function(line, rule, detail) {
    cat(sprintf("%s:%d [%s] %s\n", path, line, rule, detail))
    issues <<- issues + 1L
  }

  # Only unconditional, literal attachments in this file establish candidates.
  standard <- c(
    "base",
    "stats",
    "utils",
    "graphics",
    "grDevices",
    "methods",
    "datasets"
  )
  attached <- character()
  imputations <- character()
  call_name <- function(x) {
    if (is.call(x)) paste(deparse(x[[1]]), collapse = "") else ""
  }
  unwrap <- function(x, wrapper) {
    if (length(x) == 2L && call_name(x) %in% wrapper) x[[2]] else x
  }
  roots <- child(0)
  # Assignments with = have a different root token from ordinary expressions.
  roots <- roots[!roots$terminal, ]
  refs <- tokens[tokens$token == "SYMBOL_PACKAGE", ]
  for (i in seq_along(tree)) {
    root <- roots[i, ]
    expr <- tree[[i]]
    here <- refs$line1 >= root$line1 &
      refs$line1 <= root$line2 &
      (refs$line1 < root$line2 | refs$col1 <= root$col2) &
      (refs$line1 > root$line1 | refs$col1 >= root$col1)
    for (j in which(here)) {
      parts <- child(refs$parent[j])
      pkg <- gsub("`", "", refs$text[j], fixed = TRUE)
      if (pkg %in% c(standard, attached) && any(parts$token == "NS_GET")) {
        flag(
          refs$line1[j],
          "namespace",
          paste0(
            pkg,
            "::",
            tail(parts$text, 1),
            " — verify binding before removing prefix"
          )
        )
      }
    }
    if (!is.call(expr)) {
      next
    }
    op <- call_name(expr)
    assigned <- op %in%
      c("<-", "=") &&
      length(expr) == 3L &&
      is.symbol(expr[[2]])
    value <- if (assigned) expr[[3]] else expr
    if (assigned) {
      name <- as.character(expr[[2]])
      imputations <- setdiff(imputations, name)
      if (call_name(value) %in% c("mice", "mice::mice")) {
        imputations <- c(imputations, name)
      }
    }
    if (
      call_name(value) %in%
        c("data.frame", "base::data.frame") &&
        !any(
          names(value) %in%
            c("row.names", "check.rows", "check.names", "stringsAsFactors")
        )
    ) {
      flag(
        root$line1,
        "table",
        "Prefer tibble() for new tables when semantics match"
      )
    }
    # Report a duplicate instead of a second warning for the same export.
    device <- sub("^grDevices::", "", call_name(unwrap(value, "invisible")))
    if (
      device %in%
        c(
          "pdf",
          "png",
          "svg",
          "jpeg",
          "tiff",
          "bmp",
          "postscript",
          "cairo_pdf",
          "cairo_ps"
        )
    ) {
      duplicate <- i > 1L &&
        i + 2L <= length(tree) &&
        call_name(tree[[i - 1L]]) %in%
          c(
            "plot",
            "base::plot",
            "graphics::plot",
            "forest",
            "metafor::forest"
          ) &&
        identical(tree[[i - 1L]], tree[[i + 1L]]) &&
        call_name(unwrap(tree[[i + 2L]], "invisible")) %in%
          c("dev.off", "grDevices::dev.off")
      if (duplicate) {
        flag(
          roots$line1[i + 1L],
          "plot",
          "Duplicate drawing. For console use keep the first draw and remove the export"
        )
      } else {
        flag(
          root$line1,
          "device",
          "Keep the plot on the current device unless a file is required. Check the brief and downstream uses, then verify any export"
        )
      }
    }
    load <- unwrap(
      expr,
      c(
        "suppressPackageStartupMessages",
        "base::suppressPackageStartupMessages"
      )
    )
    if (
      call_name(load) %in% c("library", "base::library") && length(load) >= 2L
    ) {
      args <- as.list(load)[-1]
      if (any(c("exclude", "include.only") %in% names(args))) {
        next
      }
      pkg <- if ("package" %in% names(args)) args[["package"]] else args[[1]]
      if (
        is.character(pkg) ||
          (is.symbol(pkg) && is.null(args[["character.only"]]))
      ) {
        attached <- union(attached, as.character(pkg))
      }
    }
    if (op %in% c("detach", "base::detach")) {
      attached <- character()
    }
    if (op %in% c("print", "base::print") && length(expr) == 2L) {
      flag(
        root$line1,
        "display",
        "Use a bare expression for inspection. Keep print() when rendering requires it"
      )
    }
    if (
      op == "if" &&
        (identical(expr[[2]], quote(interactive())) ||
          identical(expr[[2]], quote(!interactive())))
    ) {
      flag(
        root$line1,
        "interactive",
        "Replay the unchanged script on a temporary device"
      )
    }
    target <- unwrap(expr, c("print", "base::print"))
    target_op <- call_name(target)
    if (
      target_op %in%
        c("$", "[[") &&
        length(target) == 3L &&
        is.symbol(target[[2]]) &&
        as.character(target[[2]]) %in% imputations &&
        (identical(target[[3]], "loggedEvents") ||
          (target_op == "$" && identical(target[[3]], quote(loggedEvents))))
    ) {
      flag(
        root$line1,
        "diagnostic",
        "Keep imputation events only when requested or relevant to a decision"
      )
    }
    if (
      target_op %in%
        c("lavInspect", "lavaan::lavInspect") &&
        length(target) >= 3L
    ) {
      args <- as.list(target)[-1]
      what <- if ("what" %in% names(args)) args[["what"]] else args[[2]]
      if (is.character(what) && what %in% c("converged", "post.check")) {
        flag(
          root$line1,
          "diagnostic",
          "Keep routine fit checks in verification unless needed as evidence"
        )
      }
    }
  }

  code <- tokens[tokens$terminal & tokens$token != "COMMENT", ]
  wide <- unique(code$line1[
    code$col2 > 80L &
      code$line1 == code$line2 &
      !code$token %in% c("STR_CONST", "LINE_DIRECTIVE")
  ])
  for (line in wide) {
    flag(line, "width", "Review code beyond column 80")
  }
  for (i in which(code$token == "PIPE" | code$text %in% c("%>%", "%<>%"))) {
    if (any(code$line1 == code$line1[i] & code$col1 > code$col2[i])) {
      flag(code$line1[i], "pipe", "Start the next verb on a new line")
    }
  }
  for (i in which(
    code$token == "SYMBOL_FUNCTION_CALL" &
      code$text %in%
        c("filter", "mutate", "summarise", "summarize", "filter_out")
  )) {
    call <- node(node(code$parent[i])$parent)
    parts <- child(call$id)
    opening <- parts[parts$token == "'('", ]
    args <- parts[parts$token == "expr", ]
    if (
      nrow(opening) != 1L || nrow(args) < 2L || args$line1[2] != opening$line1
    ) {
      next
    }
    inside <- code[
      code$line1 == opening$line1 &
        code$col1 > opening$col1 &
        (call$line2 > opening$line1 | code$col1 < call$col2),
    ]
    dense <- any(parts$token == "','") ||
      any(inside$token %in% c("AND", "OR", "AND2", "OR2")) ||
      any(inside$token == "SYMBOL_FUNCTION_CALL" & inside$text == "across")
    if (dense && (call$line1 != call$line2 || nchar(call$text) > 40L)) {
      flag(
        call$line1,
        "layout",
        "Break after ( and separate arguments or conditions"
      )
    }
  }
  issues
}

main <- function(paths) {
  if (!length(paths)) {
    message("Supply one or more .R file paths")
    return(2L)
  }
  statuses <- vapply(
    paths,
    function(path) {
      tryCatch(
        {
          if (!grepl("\\.[Rr]$", path)) {
            stop("Expected a standalone .R file")
          }
          as.integer(review(path) > 0L)
        },
        error = function(e) {
          message(path, ": ", conditionMessage(e))
          2L
        }
      )
    },
    integer(1)
  )
  max(statuses)
}

if (sys.nframe() == 0L) {
  status <- main(commandArgs(TRUE))
  if (status == 1L) {
    message(
      "Correct avoidable findings and rerun. Explain each retained exception by file and reason."
    )
  }
  quit(status = status)
}
