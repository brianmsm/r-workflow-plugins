# Run from the repository root with mirt, equateIRT, plink, equate, dplyr and statmod.
source("plugins/r-psychometrics/tests/reference-code.R")
skill <- "plugins/r-psychometrics/skills/r-irt-linking-equating"
examples <- new.env()
run_section <- function(file, section) {
  lines <- reference_code(file.path(skill, file), section)
  eval(parse(text = lines), envir = examples)
}
near <- function(x, y, tol = 1e-7) {
  stopifnot(length(x) == length(y), all(is.finite(x)), max(abs(x - y)) < tol)
}

options(warn = 2)
calibration <- "references/calibrations.md"
conversion <- "references/score-conversion.md"
run_section(calibration, "Two forms")
# Reorder the new form to expose accidental position-based matches.
examples$y <- examples$y[, 20:1]
run_section(calibration, "Separate calibrations")
run_section("SKILL.md", "Choose a route")
run_section(calibration, "Position-based linking")
run_section(calibration, "Concurrent calibration")
run_section(calibration, "Fixed bank parameters")
run_section(conversion, "IRT score conversion")
run_section(conversion, "Observed totals and an internal anchor")

with(examples, {
  stopifnot(
    all(vapply(
      list(fit_x, fit_y, fixed, joint),
      extract.mirt,
      logical(1),
      what = "converged"
    )),
    all(is.finite(extract.mirt(fit_x, "vcov"))),
    all(is.finite(extract.mirt(fit_y, "vcov"))),
    setequal(intersect(names(x), names(y)), c(anchors, "I10")),
    all(is.na(combined[form == "X", setdiff(names(y), names(x))])),
    all(is.na(combined[form == "Y", setdiff(names(x), names(y))]))
  )
  joint_coef <- coef(joint, simplify = TRUE)
  shared <- c(anchors, unique_items)
  near(joint_coef$X$items[shared, ], joint_coef$Y$items[shared, ])
  near(c(joint_coef$X$means, joint_coef$X$cov), c(0, 1))
  stopifnot(
    joint_coef$Y$cov > 0,
    abs(joint_coef$X$items["I10", "d"] - joint_coef$Y$items["I10", "d"]) > 0.001
  )
  fixed_coef <- coef(fixed, simplify = TRUE)
  near(fixed_coef$items[anchors, ], bank[anchors, ])
  stopifnot(
    sum(!values$est & values$name %in% c("a1", "d")) == 2 * length(anchors),
    all(values$est[values$name %in% c("MEAN_1", "COV_11")]),
    fixed_coef$cov > 0
  )

  for (link in list(sl, hb)) {
    stopifnot(
      link$A > 0,
      all(diag(link$varAB) > 0),
      link$nis == length(anchors),
      setequal(
        link$commonitem$common.select,
        c(paste0("Dffclt.", anchors), paste0("Dscrmn.", anchors))
      )
    )
    theta <- seq(-2, 2, by = 0.5)
    tab <- link$tab
    for (id in rownames(px)) {
      a <- tab$X.as.Y[tab$Item == paste0("Dscrmn.", id)]
      b <- tab$X.as.Y[tab$Item == paste0("Dffclt.", id)]
      original <- probtrace(extract.item(fit_x, id), matrix(theta))[, 2]
      near(plogis(a * (link$A * theta + link$B - b)), original)
    }
  }
  constants <- link.con(linked)["Stocking-Lord", ]
  near(link.pars(linked)$Y[, 1:2], py)
  near(link.pars(linked)$X[, 1], px[, "a"] / constants["A"])
  near(link.pars(linked)$X[, 2], px[, "b"] * constants["A"] + constants["B"])
  # Agreement here is specific to these data and the two default grids.
  near(constants, c(sl$A, sl$B), tol = 0.01)

  near(tse$Y, points)
  near(expected.test(fit_y, matrix(tse$theta)), points)
  near(expected.test(fit_x, matrix((tse$theta - sl$B) / sl$A)), tse$X.as.Y)
  stopifnot(all(tse$StdErr > 0), all(ose$StdErr > 0))
  external <- equateIRT::score(
    sl,
    scores = 5,
    anchor.type = "external",
    se = FALSE
  )
  near(
    expected.test(
      fit_y,
      matrix(external$theta),
      which.items = which(!names(y) %in% names(x))
    ),
    5
  )

  # Independently integrate the number-correct distribution on each metric.
  # Polynomial multiplication yields conditional probabilities for 0:20.
  grid <- statmod::gauss.quad.prob(30, dist = "normal")
  total_mass <- function(items, theta) {
    conditional <- vapply(
      theta,
      function(z) {
        p <- plogis(items[, "a"] * (z - items[, "b"]))
        Reduce(
          function(mass, prob) c(mass * (1 - prob), 0) + c(0, mass * prob),
          p,
          init = 1
        )
      },
      numeric(nrow(items) + 1)
    )
    drop(conditional %*% grid$weights)
  }
  for (w in c(0, 0.25, 0.5, 1)) {
    theta_y <- c(grid$nodes, sl$A * grid$nodes + sl$B)
    theta_x <- (theta_y - sl$B) / sl$A
    mix <- function(items, theta) {
      w *
        total_mass(items, head(theta, 30)) +
        (1 - w) * total_mass(items, tail(theta, 30))
    }
    mass_y <- mix(py, theta_y)
    mass_x <- mix(px, theta_x)
    ranks <- (cumsum(mass_y) - mass_y / 2)[points + 1]
    converted <- approx(c(0, cumsum(mass_x)), -0.5 + 0:21, xout = ranks)$y
    result <- if (w == 0.25) {
      ose
    } else {
      equateIRT::score(sl, method = "OSE", scores = points, w = w, se = FALSE)
    }
    near(result$Y, points)
    near(result$X.as.Y, converted)
  }

  stopifnot(sum(fx) == nrow(x), sum(fy) == nrow(y))
  for (result in list(linear, percentile)) {
    near(result$conc$scale, 0:20)
    stopifnot(all(diff(result$conc$yx) > 0), result$ws == 0.25)
  }
  # Tucker adjusts each total to the same synthetic anchor mean.
  vy <- rowSums(y[, anchors])
  vx <- rowSums(x[, anchors])
  target <- 0.25 * mean(vy) + 0.75 * mean(vx)
  adjusted <- function(total, anchor) {
    mean(total) + cov(total, anchor) / var(anchor) * (target - mean(anchor))
  }
  near(
    linear$synthstats[, "mean"],
    c(adjusted(rowSums(y), vy), adjusted(rowSums(x), vx))
  )
  stopifnot(tail(linear$conc$yx, 1) > 20)
  cat(
    "Links, anchor constraints, score direction, population weights and NEAT passed.\n"
  )
})
