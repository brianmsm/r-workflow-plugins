# Applied analysis roadmap

See the [source map](../README.md) for implemented scope. The following acceptance cases guide maintenance. Method instructions live in the skills.

## Missing data

- Known sets of scalar estimates/variances reproduce manual pooling and documented df/intervals.
- A small synthetic incomplete-data analysis runs from explicit imputation settings through native estimates and pooled output.
- A binary-model case preserves the log/odds distinction and df/SE through extraction.
- A case with structural missingness or a substantive interaction exposes an inappropriate blanket-imputation recipe.
- A fresh agent task preserves model locality and does not stack/average imputed datasets for inference.

## Mixed models

- A synthetic random-intercept linear model checks native/extracted fixed effects, uncertainty and variance components; an ICC calculation agrees with its explicit definition.
- A same-sample fixed-effect comparison verifies ML/REML handling and declares its df/test procedure.
- A singular or weakly identified case is reported accurately without automatic deletion.
- A binary mixed-model case distinguishes conditional, zero-random-effect and integrated predictions, including the chosen new-cluster target.
- A fresh agent task preserves separate native model blocks and avoids replacing a complex sampling design with random effects.

## Later or separate work

Negative-binomial models need class-specific examples and extraction checks. Zero-inflated/hurdle systems, survival, advanced causal/predictive models, spatial/small-area inference and survey-plus-MI-plus-multilevel/latent combinations remain outside the initial support claim. Cross-plugin composition and host discovery should be sampled at integration without repeating unrelated historical release gates.
