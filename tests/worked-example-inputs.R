# Recreate the researcher-side inputs for the worked-example agent evaluation.
# Usage: Rscript --vanilla tests/worked-example-inputs.R NEW_DIRECTORY
# Give each agent only its assigned files, task and skill snapshot.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || file.exists(args[1L])) {
  stop("Supply one new directory for the evaluation inputs.")
}
root <- args[1L]
if (!dir.create(root)) stop("Could not create the evaluation directory.")
for (task in c("continuous", "ordinal", "reporting")) dir.create(file.path(root, task))

# Continuous study: seven indicators and a randomized missing-task schedule.
set.seed(71209)
n <- 386L
speed <- rnorm(n)
precision <- 0.38 * speed + sqrt(1 - 0.38^2) * rnorm(n)
loadings <- c(.78, .85, .66, .75, .81, .69, .71)
factors <- cbind(speed, speed, speed, speed, precision, precision, precision)
errors <- sapply(loadings, function(v) rnorm(n, sd = sqrt(1 - v^2)))
items <- as.data.frame(errors + sweep(factors, 2L, loadings, "*"))
names(items) <- c("vel_a", "vel_b", "vel_c", "vel_d", "pre_u", "pre_v", "pre_w")
items$vel_b[sample.int(n, 37)] <- -999
items$pre_w[sample.int(n, 24)] <- -999
survey <- cbind(registro = seq_len(n), lote = rep(1:2, length.out = n), items,
                duracion = rnorm(n, 30, 4))
saveRDS(survey, file.path(root, "continuous", "mediciones.rds"))
writeLines(paste(
  "Individual assessment, one row per volunteer. Speed (vel_a, vel_b, vel_c, vel_d)",
  "and precision (pre_u, pre_v, pre_w) are continuous scores from separate tasks.",
  "The incomplete task schedule was randomized. Unadministered tasks have code -999.",
  "Protocol: one pooled correlated two-factor model with independent item residuals,",
  "marker identification, robust ML, observed-data likelihood. The record ID,",
  "administrative batch and session duration are outside the measurement model."
), file.path(root, "continuous", "ficha.txt"))

# Ordinal study: stored labels and item names differ from those in the recipe.
set.seed(71210)
n <- 456L
initiation <- rnorm(n)
follow_through <- .47 * initiation + sqrt(1 - .47^2) * rnorm(n)
factors <- c(rep(list(initiation), 3), rep(list(follow_through), 4))
labels <- c("Nunca", "A veces", "A menudo", "Siempre")
items <- as.data.frame(lapply(factors, function(z) {
  as.character(cut(.75 * z + rnorm(n, sd = .7), c(-Inf, -.5, .2, .8, Inf),
                   labels = labels))
}))
names(items) <- c("ini_a", "ini_b", "ini_c", "seg_p", "seg_q", "seg_r", "seg_s")
survey <- cbind(registro = sprintf("R%03d", seq_len(n)),
                sede = rep(c("N", "S"), length.out = n), items)
saveRDS(survey, file.path(root, "ordinal", "respuestas.rds"))
writeLines(paste(
  "One independent adult per row. Three frequency items for initiating work (ini_a,",
  "ini_b, ini_c) and four for following through (seg_p, seg_q, seg_r, seg_s).",
  "Response options, in scale order: Nunca, A veces, A menudo, Siempre. Groups are",
  "campuses, not clusters in the sampling design. Protocol: one pooled two-factor",
  "model with unit factor variances, delta parameterization and WLSMV; independent",
  "item residuals. No previously validated equivalence across campuses."
), file.path(root, "ordinal", "ficha.txt"))

# Reporting task: supply the fitted object with its model frame.
set.seed(789)
n <- 178L
datos <- data.frame(
  turno = factor(rep(c("Noche", "Día"), length.out = n), levels = c("Noche", "Día")),
  horas = runif(n, 1, 9)
)
datos$produccion <- 3 + 1.4 * datos$horas +
  (datos$turno == "Noche") * (4 + .6 * datos$horas) + rnorm(n, sd = 1 + .25 * datos$horas)
saveRDS(lm(produccion ~ horas * turno, data = datos), file.path(root, "reporting", "ajuste.rds"))

# New worker study used for the cross-model applied-regression task.
dir.create(file.path(root, "worker-study"))
set.seed(70511)
n <- 184L
workers <- data.frame(
  id = seq_len(n),
  shift = factor(rep(c("night", "day"), length.out = n), levels = c("night", "day")),
  exposure = runif(n, 2, 9)
)
workers$output <- 8 + 1.3 * workers$exposure +
  (workers$shift == "night") * (2 + .65 * workers$exposure) +
  rnorm(n, sd = .5 + .22 * workers$exposure)
workers$output[c(11, 39, 63, 94, 129, 171)] <- -99
write.csv(workers, file.path(root, "worker-study", "records.csv"), row.names = FALSE)
