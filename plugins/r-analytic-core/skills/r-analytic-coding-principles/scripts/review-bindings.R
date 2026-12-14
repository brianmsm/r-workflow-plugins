# Run once per standalone script in a disposable Rscript --vanilla process.
# Only trusted package startup code runs. Never evaluate expressions from the file.
attach_literal <- function(expr) {
  args <- as.list(match.call(base::library, expr))[-1]
  pkg <- args[["package"]]
  if (
    is.symbol(pkg) &&
      (is.null(args[["character.only"]]) ||
        identical(args[["character.only"]], FALSE))
  ) {
    pkg <- as.character(pkg)
  }
  if (
    !is.character(pkg) ||
      length(pkg) != 1L ||
      !grepl("^[A-Za-z][A-Za-z0-9.]*$", pkg)
  ) {
    return(FALSE)
  }
  args[["package"]] <- pkg
  for (key in setdiff(names(args), "package")) {
    arg <- args[[key]]
    if (key %in% c("exclude", "include.only")) {
      if (!is.character(arg)) return(FALSE)
    } else if (
      !key %in% c("character.only", "quietly", "warn.conflicts", "verbose") ||
        !is.logical(arg) ||
        is.na(arg)
    ) {
      return(FALSE)
    }
  }
  args[["character.only"]] <- TRUE
  suppressPackageStartupMessages(do.call(base::library, args))
  TRUE
}

review_bindings <- function(path) {
  tree <- parse(file = path, keep.source = TRUE, encoding = "UTF-8")
  tokens <- getParseData(tree)
  if (!any(tokens$token == "NS_GET")) {
    return(0L)
  }
  roots <- tokens$id[tokens$parent == 0L & !tokens$terminal]
  children <- split(seq_len(nrow(tokens)), tokens$parent)
  child <- function(id) tokens[children[[as.character(id)]], ]
  parent <- function(id) tokens$parent[match(id, tokens$id)]
  refs <- tokens[tokens$token == "NS_GET", ]
  # Only direct calls, objects, assignment values and pipe stages have a
  # predictable lookup context. Arguments may be evaluated in a data mask.
  refs$root <- refs$parent
  refs$nested <- FALSE
  for (j in seq_len(nrow(refs))) {
    id <- refs$parent[j]
    while (parent(id) != 0L) {
      outer <- child(parent(id))
      outer <- outer[outer$token != "COMMENT", ]
      simple <- outer$token[2] %in%
        c("LEFT_ASSIGN", "EQ_ASSIGN", "PIPE") ||
        outer$text[2] == "%>%" ||
        (outer$token[2] == "'('" && outer$id[1] == id)
      if (!isTRUE(simple)) {
        refs$nested[j] <- TRUE
      }
      id <- parent(id)
    }
    refs$root[j] <- id
  }

  status <- 0L
  shadowed <- character()
  # Once setup depends on user code the simulated search path cannot recover.
  changes_lookup <- c(
    "library",
    "require",
    "attach",
    "detach",
    "source",
    "sys.source",
    "conflictRules",
    "conflicts_prefer",
    "conflict_prefer",
    "assign",
    "load",
    "eval",
    "list2env",
    "<<-",
    "for",
    "data",
    "local"
  )
  uncertain <- FALSE
  for (i in seq_len(max(match(refs$root, roots)))) {
    expr <- tree[[i]]
    if (!is.call(expr)) {
      next
    }
    if (
      length(expr) == 2L &&
        (identical(expr[[1]], quote(suppressPackageStartupMessages)) ||
          identical(expr[[1]], quote(base::suppressPackageStartupMessages)))
    ) {
      expr <- expr[[2]]
    }
    if (!is.call(expr)) {
      next
    }
    if (
      identical(expr[[1]], quote(library)) ||
        identical(expr[[1]], quote(base::library))
    ) {
      if (!uncertain) {
        uncertain <- !attach_literal(expr)
      }
      next
    }
    symbols <- all.names(expr)
    if (any(symbols %in% changes_lookup)) {
      uncertain <- TRUE
    }
    assigned <- is.symbol(expr[[1]]) &&
      as.character(expr[[1]]) %in% c("<-", "=")
    if (sum(symbols %in% c("<-", "=")) > as.integer(assigned)) {
      uncertain <- TRUE
    }

    for (j in which(refs$root == roots[i])) {
      parts <- child(refs$parent[j])
      parts <- parts[parts$token != "COMMENT", ]
      pkg <- parts$text[1]
      name <- parts$text[3]
      label <- paste0(pkg, "::", name)
      rule <- "manual"
      if (
        !uncertain &&
          !name %in% shadowed &&
          parts$token[1] == "SYMBOL_PACKAGE" &&
          name == make.names(name)
      ) {
        where <- utils::find(name)
        if (!length(where)) {
          next
        }
        provider <- where[1]
        if (
          startsWith(provider, "package:") &&
            pkg %in% loadedNamespaces() &&
            !bindingIsActive(name, as.environment(provider))
        ) {
          visible <- get(
            name,
            envir = as.environment(provider),
            inherits = FALSE
          )
          exported <- getExportedValue(pkg, name)
          rule <- if (identical(visible, exported)) "same" else "different"
          if (refs$nested[j]) {
            label <- sprintf("%s (nested, %s on search path)", label, rule)
            rule <- "manual"
          }
          label <- paste(label, "via", provider)
        }
      }
      cat(sprintf("%s:%d [%s] %s\n", path, refs$line1[j], rule, label))
      if (rule != "different") status <- 1L
    }
    if (assigned && is.symbol(expr[[2]])) {
      shadowed <- c(shadowed, as.character(expr[[2]]))
    }
  }
  status
}

if (sys.nframe() == 0L) {
  quit(
    status = tryCatch(
      {
        paths <- commandArgs(TRUE)
        if (length(paths) != 1L || !grepl("\\.[Rr]$", paths)) {
          stop(
            "Supply one standalone .R file per fresh Rscript --vanilla process"
          )
        }
        review_bindings(paths)
      },
      error = function(e) {
        message("Binding review incomplete: ", conditionMessage(e))
        2L
      }
    )
  )
}
