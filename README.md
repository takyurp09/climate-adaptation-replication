# Climate Adaptation in U.S. Agriculture

### A Reproducibility and Robustness Study

[![quality](https://github.com/takyurp09/climate-adaptation-replication/actions/workflows/quality.yml/badge.svg)](https://github.com/takyurp09/climate-adaptation-replication/actions/workflows/quality.yml)
[![R](https://img.shields.io/badge/R-%3E%3D%204.3-276DC3?logo=r)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/code-MIT-green.svg)](LICENSE)
[![Reproducibility](https://img.shields.io/badge/audit-machine--readable-0F766E)](output/audit/SCORECARD.md)

An independent, portable R reproduction of the central empirical comparison in Burke and Emerick (2016), extended with data provenance, county-panel diagnostics, alternative inference, sample sensitivity, and an auditable result scorecard.

> **Headline result:** the independently coded long-difference estimate on damaging heat recovers **-0.0044007**, compared with the published **-0.0044**, using the exact published sample of **1,531 counties**.

Read the self-contained [v1.0 research report](report/research_report.html) or inspect the [full exhibit scorecard](output/audit/FULL_SCORECARD.md).

![Panel and long-difference temperature responses](output/figures/temperature_response.png)

## Why this project matters

Short-run weather regressions and long-run climate changes answer related but different questions. The annual county panel estimates yield sensitivity to year-to-year weather shocks. The long-difference design asks whether yield responses to multi-decadal climate changes are less damaging, as would be expected under effective adaptation. Reproducing both within one workflow makes the comparison transparent and testable.

This repository demonstrates:

- high-dimensional panel fixed effects and weighted estimation;
- nonlinear temperature and precipitation response functions;
- state-clustered and heteroskedasticity-robust inference;
- long-difference construction and panel-versus-climate comparisons;
- reproducibility engineering: checksums, declared targets, tests, and CI;
- clear separation of published, reproduced, and original results.
- 499-draw state-block bootstrap inference for the panel/long-difference comparison;
- threshold sensitivity from 20C to 35C and leave-one-state-out analysis;
- geographic-block and forward temporal prediction validation;
- an exact `renv.lock` dependency environment.

It also contains an original [Econometric Foundations module](modules/econometric-foundations/) that connects the classical regression methods from ECON 822 to the advanced panel and long-difference methods from ECON 823.

## Econometric progression

| Training layer | Methods demonstrated | Role in this project |
|---|---|---|
| ECON 822: Econometric Theory I | FWL, Wald restrictions, information criteria, diagnostics, stability tests, prediction validation | Establishes and verifies the regression foundations |
| ECON 823: Econometrics II | Panel fixed effects, long differences, nonlinear exposure, clustered inference | Reproduces the climate-adaptation design |
| Original extensions | Reproducibility scorecard, maps, confidence bands, sensitivity analysis, cross-validation | Tests transparency and robustness |

![Frisch-Waugh-Lovell decomposition](modules/econometric-foundations/output/figures/fwl_decomposition.png)

## Evidence at a glance

| Component | Evidence |
|---|---|
| Reproduction | Published targets and independently estimated results in [`output/audit/SCORECARD.md`](output/audit/SCORECARD.md) |
| Core econometrics | Long differences, county/year FE, and county/state-year FE in [`R/02_core_models.R`](R/02_core_models.R) |
| Nonlinearity | Panel and long-difference temperature curves with 95% bands |
| Geographic diagnostics | County map of 1980-2000 temperature changes |
| Robustness | Clustered vs. HC1 inference, weighting, and tail trimming |
| Provenance | Source DOI, licensing, checksums, and authorship boundaries in [`docs/PROVENANCE.md`](docs/PROVENANCE.md) |
| Econometric foundations | FWL, hypothesis tests, diagnostics, stability, and validation in [`modules/econometric-foundations/`](modules/econometric-foundations/) |
| State-block bootstrap | 499 synchronized resamples in `output/tables/bootstrap_summary.csv` |
| Sensitivity | Threshold, influence, and leave-one-state-out analyses |
| Validation | Random-fold, geographic-block, and temporal holdouts with benchmarks |

## Selected outputs

| Geographic variation | Robustness across specifications |
|---|---|
| ![County temperature change map](output/figures/county_temperature_change.png) | ![Robustness forest plot](output/figures/robustness_forest.png) |

The map is an original diagnostic showing where the long-difference design gets identifying variation. The forest plot compares the damaging-heat coefficient under alternative inference, weighting, and sample rules.

## Reproduce the analysis

### Requirements

- R 4.3 or newer
- GNU Make (optional; each script can also be run directly)
- R packages listed in `DESCRIPTION`
- the official Burke-Emerick replication package

### 1. Clone and install

```bash
git clone https://github.com/takyurp09/climate-adaptation-replication.git
cd climate-adaptation-replication
make setup
```

### 2. Obtain the source data

Download version V1 of the [official AEA/openICPSR replication package](https://doi.org/10.3886/E114567V1) and extract its `replication/` directory to `data/raw/replication/`.

Alternatively, point to an existing copy without moving it:

```bash
export BURKE_EMERICK_SOURCE="/absolute/path/to/replication"
```

Raw inputs are never modified and are excluded from Git. The audit records MD5 checksums and dimensions in `output/audit/source_manifest.csv`.

The acquisition command attempts the official versioned download, checks SHA-256, extracts the archive, and validates required files. If openICPSR displays a browser challenge, save the official V1 ZIP at `data/raw/burke_emerick_replication.zip` and rerun `make data`.

### 3. Run everything

```bash
make all
```

Individual stages are available through `make audit`, `make analysis`, and `make test`.

Run only the Econometrics I module with:

```bash
make foundations
```

## Repository structure

```text
R/                  independent analysis pipeline
config/             published targets and declared tolerances
data/raw/            ignored official source package
data/derived/        reproducible intermediate objects
docs/                methods and provenance documentation
output/audit/        scorecard and source manifest
output/figures/      publication-quality diagnostics
output/tables/       machine-readable estimates
modules/             self-contained econometric foundations extension
report/              self-contained research report
tests/               structural and result checks
```

## Interpretation discipline

The panel model uses within-county interannual weather variation; the long-difference model uses within-state variation in multi-decadal county climate trends. Their comparison is informative about adaptation under the assumptions in the original paper. The sensitivity analyses assess stability of the measured association and inference; they do not introduce a new natural experiment.

See [`docs/METHODS.md`](docs/METHODS.md) for the estimands and [`docs/PROVENANCE.md`](docs/PROVENANCE.md) for licensing and the line between source and original contributions.

## Reference

Burke, Marshall, and Kyle Emerick. 2016. “Adaptation to Climate Change: Evidence from US Agriculture.” *American Economic Journal: Economic Policy* 8(3): 106-140. [https://doi.org/10.1257/pol.20130025](https://doi.org/10.1257/pol.20130025)

## Project context

Developed from **ECON 822: Econometric Theory I** and **ECON 823: Econometrics II** coursework at the University of Delaware, then substantially redesigned and extended into a standalone reproducibility project. The public repository is not the authors' replication package and is not affiliated with or endorsed by the original authors, the AEA, or the University of Delaware.
