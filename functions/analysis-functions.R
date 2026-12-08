# Classical ANCOVA, as pre-registered: outcome ~ vegetarian_buffet + fueld_app +
# pre_ffq_meat, fit by OLS with conventional standard errors. Used for both
# continuous and binary outcomes; for binary, follows Gomila (2021, J Exp
# Psychol General) recommending linear regression over logit for causal effects
# of experimental treatments on binary outcomes.
# `baseline_var` is the pre-registered "relevant baseline" covariate: baseline
# meat frequency for the meat-intake outcomes (the default), and baseline liking
# of the same food category for the H3 liking outcomes.
fit_ancova <- function(data, outcome_var, baseline_var = "pre_ffq_meat") {
  formula <- as.formula(paste(outcome_var, "~ vegetarian_buffet + fueld_app +", baseline_var))
  lm(formula, data = data)
}

run_ancova <- function(data, outcome_var, baseline_var = "pre_ffq_meat") {
  fit_ancova(data, outcome_var, baseline_var) |>
    tidy(conf.int = TRUE) |>
    mutate(across(where(is.numeric), ~round(., 5)))
}

# OLS with HC2 robust SEs: outcome ~ vegetarian_buffet + fueld_app + baseline_var.
# Same model as fit_ancova; only the standard errors differ. `baseline_var`
# follows fit_ancova: baseline meat frequency for the meat-intake outcomes, and
# baseline liking of the same food category for the H3 liking outcomes.
# Fit the primary model and return the lm_robust object (used where we need the
# fitted model itself, e.g. glance() for N and R^2 in the regression table).
fit_ols_robust <- function(data, outcome_var, baseline_var = "pre_ffq_meat") {
  formula <- as.formula(paste(outcome_var, "~ vegetarian_buffet + fueld_app +", baseline_var))
  lm_robust(formula, data = data)
}

run_ols_robust <- function(data, outcome_var, baseline_var = "pre_ffq_meat") {
  fit_ols_robust(data, outcome_var, baseline_var) |>
    tidy() |>
    mutate(across(where(is.numeric), ~round(., 5))) |>
    select(-outcome)
}

# Interaction model for the tracking-method moderation check:
# outcome ~ vegetarian_buffet * fueld_app + pre_ffq_meat, classical OLS
run_interaction <- function(data, outcome_var) {
  formula <- as.formula(paste(outcome_var, "~ vegetarian_buffet * fueld_app + pre_ffq_meat"))
  lm(formula, data = data) |>
    tidy(conf.int = TRUE) |>
    mutate(across(where(is.numeric), ~round(., 5)))
}

# Run unadjusted comparison for raw means (no covariates), classical OLS:
# with two groups this is equivalent to a between-group ANOVA / pooled t-test.
run_unadjusted <- function(data, outcome_var) {
  formula <- as.formula(paste(outcome_var, "~ vegetarian_buffet"))
  lm(formula, data = data) |>
    tidy(conf.int = TRUE) |>
    mutate(across(where(is.numeric), ~round(., 5)))
}

# Summarize raw group means by buffet condition
group_means <- function(data, outcome_var) {
  data |>
    group_by(vegetarian_buffet) |>
    summarise(
      n         = n(),
      mean      = round(mean(.data[[outcome_var]], na.rm = TRUE), 2),
      sd        = round(sd(.data[[outcome_var]], na.rm = TRUE), 2),
      n_missing = sum(is.na(.data[[outcome_var]])),
      .groups   = "drop"
    )
}

# Group means with 95% CIs (mean +/- t * SE) by buffet condition, for reporting
# each group's total alongside the treatment effect. Caller passes the already
# filtered / SD-excluded outcome data (as with group_means), so the summary
# matches the model sample. Returns one row per condition (vegetarian_buffet 0/1).
group_means_ci <- function(data, outcome_var) {
  data |>
    filter(!is.na(.data[[outcome_var]])) |>
    group_by(vegetarian_buffet) |>
    summarise(
      n    = n(),
      mean = mean(.data[[outcome_var]]),
      se   = sd(.data[[outcome_var]]) / sqrt(n()),
      .groups = "drop"
    ) |>
    mutate(
      lo = mean - qt(0.975, n - 1) * se,
      hi = mean + qt(0.975, n - 1) * se
    )
}

# Apply pre-reg outlier exclusion: drop obs > n_sd SDs from their group mean
# Groups defined by vegetarian_buffet; applied per outcome as pre-reg specifies
apply_sd_exclusion <- function(data, outcome_var, n_sd = 3) {
  data |>
    group_by(vegetarian_buffet) |>
    mutate(
      .mean = mean(.data[[outcome_var]], na.rm = TRUE),
      .sd   = sd(.data[[outcome_var]], na.rm = TRUE),
      .z    = abs((.data[[outcome_var]] - .mean) / .sd)
    ) |>
    filter(is.na(.data[[outcome_var]]) | .z <= n_sd) |>
    select(-.mean, -.sd, -.z) |>
    ungroup()
}

# Pre-registered H4 test: "Ratings of buffet lunches will be compared between
# groups using t-tests." Welch two-sample t-test, oriented meat-free minus
# meat-inclusive so the sign of the difference matches the ANCOVA tables.
run_ttest <- function(data, outcome_var) {
  d    <- data |> filter(!is.na(.data[[outcome_var]]))
  free <- d[[outcome_var]][d$vegetarian_buffet == 1]
  incl <- d[[outcome_var]][d$vegetarian_buffet == 0]
  tt   <- t.test(free, incl)
  tibble(
    # Named like a tidy model row so format_result() works on it unchanged.
    term      = "vegetarian_buffet",
    n_free    = length(free),
    n_incl    = length(incl),
    mean_free = mean(free),
    mean_incl = mean(incl),
    estimate  = unname(tt$estimate[1] - tt$estimate[2]),
    conf.low  = tt$conf.int[1],
    conf.high = tt$conf.int[2],
    statistic = unname(tt$statistic),
    parameter = unname(tt$parameter),
    p.value   = tt$p.value
  )
}

# OLS with standard errors clustered by lunch session: same model as
# fit_ancova, CR2 (bias-reduced) cluster-robust variance with Satterthwaite
# degrees of freedom, which estimatr uses by default for CR2 and which is the
# recommended small-sample correction when there are few clusters (Pustejovsky
# & Tipton, 2018). Rows without a session are dropped.
run_ols_clustered <- function(data, outcome_var, baseline_var = "pre_ffq_meat",
                              cluster_var = "session") {
  rhs <- if (is.null(baseline_var)) "vegetarian_buffet" else
    paste("vegetarian_buffet + fueld_app +", baseline_var)
  formula <- as.formula(paste(outcome_var, "~", rhs))
  d <- data |> filter(!is.na(.data[[cluster_var]]))
  d <- d[complete.cases(d[, all.vars(formula)]), ]
  lm_robust(formula, data = d, clusters = d[[cluster_var]], se_type = "CR2") |>
    tidy() |>
    mutate(across(where(is.numeric), ~round(., 5))) |>
    select(-outcome) |>
    mutate(n = nrow(d), n_clusters = n_distinct(d[[cluster_var]]))
}

# One-way ANOVA intraclass correlation, ICC(1), of an outcome within sessions:
# how much of the variance sits between lunches. Uses the unequal-cluster-size
# k0 of Donner (1986). Bounded below at zero.
icc_oneway <- function(data, outcome_var, cluster_var = "session") {
  d  <- data |> filter(!is.na(.data[[cluster_var]]), !is.na(.data[[outcome_var]]))
  g  <- factor(d[[cluster_var]]); y <- d[[outcome_var]]
  a  <- anova(lm(y ~ g))
  msb <- a[["Mean Sq"]][1]; msw <- a[["Mean Sq"]][2]
  n_g <- as.numeric(table(g)); N <- sum(n_g); k <- length(n_g)
  k0  <- (N - sum(n_g^2) / N) / (k - 1)
  max(0, (msb - msw) / (msb + (k0 - 1) * msw))
}

# BIC approximation to the Bayes factor for the null (Wagenmakers, 2007):
# BF01 = exp((BIC_alt - BIC_null) / 2), where the alternative is the reported
# model and the null is the same model with the buffet term removed. This is
# identical to bayestestR::bic_to_bf(BIC_null, denominator = BIC_alt); computed
# directly to avoid a dependency. Implies a unit-information prior on the
# buffet effect. `baseline_var = NULL` gives the two-group comparison behind the
# H4 t-tests (outcome ~ buffet vs. intercept only).
bic_bf01 <- function(data, outcome_var, baseline_var = "pre_ffq_meat") {
  covs <- if (is.null(baseline_var)) "1" else paste("fueld_app +", baseline_var)
  f_alt  <- as.formula(paste(outcome_var, "~ vegetarian_buffet +", covs))
  f_null <- as.formula(paste(outcome_var, "~", covs))
  d    <- data[complete.cases(data[, all.vars(f_alt)]), ]
  alt  <- lm(f_alt,  data = d)
  null <- lm(f_null, data = d)
  bf01 <- exp((BIC(alt) - BIC(null)) / 2)
  tibble(n = nrow(d), bic_null = BIC(null), bic_alt = BIC(alt),
         bf01 = bf01, bf10 = 1 / bf01, jeffreys = jeffreys_label(bf01))
}

# Jeffreys (1961) verbal labels for BF01. Reported
# alongside the continuous BF, not instead of it: the labels reproduce the
# thresholding problem that Bayes factors were meant to escape.
jeffreys_label <- function(bf01) {
  dplyr::case_when(
    bf01 < 1  ~ "favours alternative",
    bf01 < 3  ~ "anecdotal for null",
    bf01 < 10 ~ "moderate for null",
    bf01 < 30 ~ "strong for null",
    TRUE      ~ "very strong for null"
  )
}

# Two-way random-effects intraclass correlation for absolute agreement, single
# rater: ICC(2,1) in Shrout & Fleiss (1979), ICC(A,1) in McGraw & Wong (1996).
# `ratings` is an n x k matrix, one row per rated object (here a meal), one column
# per rater (here Fueld and the nutritionist). Unlike a correlation, it is pulled
# down by a systematic difference between raters (the MSC term). Computed from
# the two-way ANOVA mean squares to avoid a dependency; matches
# irr::icc(model = "twoway", type = "agreement", unit = "single").
icc_agreement <- function(ratings) {
  ratings <- as.matrix(ratings)
  n <- nrow(ratings); k <- ncol(ratings)
  grand <- mean(ratings)
  ms_rows <- k * sum((rowMeans(ratings) - grand)^2) / (n - 1)
  ms_cols <- n * sum((colMeans(ratings) - grand)^2) / (k - 1)
  resid   <- ratings - outer(rowMeans(ratings), rep(1, k)) -
             outer(rep(1, n), colMeans(ratings)) + grand
  ms_err  <- sum(resid^2) / ((n - 1) * (k - 1))
  (ms_rows - ms_err) / (ms_rows + (k - 1) * ms_err + k * (ms_cols - ms_err) / n)
}
