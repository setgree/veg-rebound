#!/bin/bash
set -ex

# Run from the project root.
cd "$(dirname "$0")"

# Render the manuscript (reads Lawrence-Green-rebound-effects.bib via the YAML bibliography field)
Rscript -e "rmarkdown::render('./Lawrence-Green-rebound-effects.Rmd', clean = TRUE)"

# Verify every image made it into the docx (3 static images + 5 knitted figures).
expected_images=8
n_images=$(unzip -l ./Lawrence-Green-rebound-effects.docx | grep -c 'word/media/')
if [ "$n_images" -ne "$expected_images" ]; then
  echo "ERROR: docx contains $n_images images, expected $expected_images. Re-run ./run.sh." >&2
  exit 1
fi
echo "docx image check ok: $n_images images"

# Tidy + sort the bibliography. bibtex-tidy is not on PATH, so use npx (needs Node).
# NB: bibtex-tidy v1.14 requires the input file *before* the flags.
npx --yes bibtex-tidy@1.14.0 ./Lawrence-Green-rebound-effects.bib --curly --numeric --tab --align=13 --sort=key --duplicates=key --enclosing-braces=title --no-escape --modify
