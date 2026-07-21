.PHONY: setup data audit analysis foundations test all clean

setup:
	Rscript -e 'install.packages(c("haven","data.table","dplyr","fixest","ggplot2","scales","sf","testthat"), repos="https://cloud.r-project.org")'

data:
	Rscript R/00_acquire_data.R

audit:
	Rscript R/01_data_audit.R

analysis:
	Rscript R/02_core_models.R
	Rscript R/02b_temperature_response.R
	Rscript R/03_diagnostics_maps.R
	Rscript R/04_robustness.R
	Rscript R/05_scorecard.R

foundations:
	Rscript modules/econometric-foundations/R/run_module.R

test:
	Rscript tests/run_tests.R

all: audit analysis foundations test

clean:
	Rscript -e 'unlink("data/derived", recursive=TRUE); unlink("output", recursive=TRUE)'
