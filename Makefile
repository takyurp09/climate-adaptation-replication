.PHONY: setup data audit analysis bootstrap foundations report test all clean

setup:
	Rscript -e 'renv::restore(prompt=FALSE)'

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
	Rscript R/07_sensitivity_validation.R
	Rscript R/08_full_scorecard.R

bootstrap:
	Rscript R/06_bootstrap_inference.R

report:
	Rscript R/09_build_report.R

foundations:
	Rscript modules/econometric-foundations/R/run_module.R

test:
	Rscript tests/run_tests.R

all: audit analysis bootstrap foundations report test

clean:
	Rscript -e 'unlink("data/derived", recursive=TRUE); unlink("output", recursive=TRUE)'
