# Builds the journal-submission files in results/submission/:
#   - the manuscript without the Supplementary Materials, figures removed
#     (figure titles and notes stay in the text);
#   - the Supplementary Materials as their own document;
#   - Figures 1-6 as separate image files.
# Run from the project root after ./run.sh: Rscript scripts/make-submission-files.R
# The split itself is done by scripts/submission-split.lua.

out_dir   <- './results/submission'
split_lua <- normalizePath('./scripts/submission-split.lua')
dir.create(file.path(out_dir, 'figures'), recursive = TRUE, showWarnings = FALSE)

parts <- c(main       = 'rebound-reactance-manuscript.docx',
           supplement = 'rebound-reactance-supplementary-materials.docx')

for (part in names(parts)) {
  rmarkdown::render(
    './Lawrence-Green-rebound-effects.Rmd',
    output_file    = parts[[part]],
    output_dir     = out_dir,
    output_options = list(pandoc_args = c(paste0('--lua-filter=', split_lua),
                                          paste0('--metadata=part:', part))),
    envir = new.env(),
    quiet = TRUE
  )
}

# Figures in the order the manuscript numbers them. Figures 1-3 are the static
# images; Figures 4-6 are the 300-dpi files the Rmd saves with ggsave().
figure_sources <- c('./images/recruitment-flow.png',
                    './images/lunch-buffets.jpg',
                    './images/study-procedure.jpg',
                    './results/meat-intake-figure.png',
                    './results/meat-incidence-figure.png',
                    './results/figure-6-catering-attitudes.png')
stopifnot(all(file.exists(figure_sources)))
figure_targets <- file.path(out_dir, 'figures',
                            paste0('Figure-', seq_along(figure_sources), '.',
                                   tools::file_ext(figure_sources)))
stopifnot(all(file.copy(figure_sources, figure_targets, overwrite = TRUE)))

cat('Submission files written to', out_dir, '\n')
