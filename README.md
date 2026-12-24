This repository reproduces every quantitative claim, table and figure in Lawrence, N. S., Myers, E., Lowe, C., & Green, S. A. *[No evidence of rebound effects or reactance after a meat-free buffet lunch](https://www.psyarxiv.org/preprint/7vzsj/v1)* (manuscript submitted for publication). The study was pre-registered on AsPredicted (#200227). This repository is archived on Zenodo: https://doi.org/10.5281/zenodo.25097339.

## Main files
  * `Lawrence-Green-rebound-effects.Rmd` is the paper and its Supplementary Materials. The end of the file holds a code-only supplement (standard errors clustered by lunch session, and BIC-approximated Bayes factors) that runs on every knit but does not print.
  * `functions/analysis-functions.R` has the model helpers (ANCOVA, robust and clustered standard errors, Welch tests, the pre-registered 3-SD exclusion).
  * `functions/format-functions.R` has the helpers that format estimates, confidence intervals and *p* values in APA style for inline reporting.
  * `Lawrence-Green-rebound-effects.bib` holds the references, rendered with `references/apa.csl`.
  * `images/` holds the three static figures (recruitment flow, the two buffets, study procedure).
  * `run.sh` rebuilds the manuscript.
  * `scripts/make-submission-files.R` builds the journal-submission files in `results/submission/`: the manuscript without figures, the Supplementary Materials as a separate document, and Figures 1-6 as image files. It uses `scripts/submission-split.lua`. Run it after `run.sh`.
  * `scripts/make-preprint.py` restyles the knitted docx as the preprint PDF in `results/preprint/` (styling only; needs python-docx and LibreOffice). Run it after `run.sh`.
  * `scripts/graphical-abstract-candidate.R` draws a candidate graphical abstract.

## Data
  * `data/rebound-data.csv` is the de-identified participant-level data: one row per participant, the columns the analysis uses, and the lunch session each person attended. Study IDs are replaced by a sequential number.
  * `data/lunch-sessions.csv` has the date and attendance of each of the 15 lunch sessions.
  * `data/meat-weight-validation.csv` is the supplement's meat-weight check: for 50 randomly chosen meat-containing meals, the grams of meat Fueld estimated and the grams a nutritionist (EM) estimated.
  * `data/data-dictionary.md` describes every variable.
  * Knitting writes `data/cleaned-dat.csv` (the analysis dataset); it is not tracked.

## To reproduce the paper locally
1. Clone this repository and open `Lawrence-Green-rebound-effects.Rproj` (all paths are relative to its directory).
2. Install the R packages loaded in the Rmd's setup chunk: broom, dplyr, estimatr, ggplot2, kableExtra, knitr, nlme, stringr and tidyr, plus rmarkdown, tibble and xfun.
3. Run `./run.sh`. It renders `Lawrence-Green-rebound-effects.docx`, checks that all eight figures made it into the docx, and tidies the `.bib` (this last step needs Node, for `npx bibtex-tidy`).

## Versions
Last built with R 4.5.2 and pandoc 3.14 on macOS, with broom 1.0.13, dplyr 1.2.1, estimatr 2.0.1, ggplot2 4.0.4, kableExtra 1.4.1, knitr 1.52, nlme 3.1.172, rmarkdown 2.32, stringr 1.6.0, tibble 3.3.1, tidyr 1.3.2 and xfun 0.62.
