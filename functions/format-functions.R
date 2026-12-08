# APA p values. No leading zero (a probability cannot exceed 1); p greater than
# .01 to two decimals; p between .001 and .01 to three; below that, "< .001".
# fmt_p_value returns the bare number for table cells. fmt_p prefixes an
# italicised p for prose — the markdown is emitted into the document, so never
# pass its output to a plot label.
fmt_p_value <- function(p) {
  ifelse(is.na(p), "NA",
         ifelse(p < .001, "< .001",
                ifelse(p > .01,
                       sub("^0", "", sprintf("%.2f", p)),
                       sub("^0", "", sprintf("%.3f", p)))))
}

fmt_p <- function(p) {
  v <- fmt_p_value(p)
  ifelse(substr(v, 1, 1) == "<", paste0("*p* ", v), paste0("*p* = ", v))
}

# Same rule for any statistic bounded by 1 in absolute value (r, rho, R-squared).
fmt_bounded <- function(x, digits = 2) {
  sub("^(-?)0\\.", "\\1.", sprintf(paste0("%.", digits, "f"), x))
}

# Format a single model term as an inline-reportable string.
# unit: label appended to estimate (e.g., "g" for grams, "pp" for percentage points)
# multiply: scale factor applied before rounding (use 100 for binary LPM outcomes -> pp)
format_result <- function(model_tidy, term_name, unit = "g", multiply = 1) {
  row <- model_tidy |> filter(term == term_name)
  est <- round(row$estimate  * multiply, 2)
  lo  <- round(row$conf.low  * multiply, 2)
  hi  <- round(row$conf.high * multiply, 2)
  paste0(est, " ", unit, " (95% CI [", lo, ", ", hi, "], ", fmt_p(row$p.value), ")")
}

# Format an estimate and confidence interval from summary objects, not models.
format_ci_value <- function(estimate, conf.low, conf.high, unit = "", multiply = 1, digits = 2) {
  est <- round(estimate * multiply, digits)
  lo  <- round(conf.low * multiply, digits)
  hi  <- round(conf.high * multiply, digits)
  unit_text <- ifelse(unit == "", "", paste0(" ", unit))
  paste0(est, unit_text, " (95% CI [", lo, ", ", hi, "])")
}

format_pct_ci <- function(estimate, conf.low, conf.high, digits = 0) {
  est <- round(estimate * 100, digits)
  lo  <- round(conf.low * 100, digits)
  hi  <- round(conf.high * 100, digits)
  paste0(est, "% (95% CI [", lo, ", ", hi, "])")
}

format_spearman <- function(rho, n, p, digits = 2) {
  paste0("ρ = ", fmt_bounded(rho, digits), ", *n* = ", n, ", ", fmt_p(p))
}
