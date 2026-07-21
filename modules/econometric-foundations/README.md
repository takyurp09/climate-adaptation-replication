# Econometric Foundations

This module demonstrates the Econometrics I foundations underlying the repository's advanced panel and long-difference analysis. It applies classical regression tools to the same Burke-Emerick climate-agriculture setting, preserving one coherent research narrative.

The module was motivated by **ECON 822: Econometric Theory I**, taught by **Professor Siyan Wang** at the University of Delaware in Fall 2022. No lecture notes, assignments, solutions, instructor code, or restricted course materials are included. All public code is newly written for this project.

## Questions answered

1. Does a manual Frisch-Waugh-Lovell decomposition recover the full-model extreme-heat coefficient?
2. Can the data reject equal temperature slopes below and above 29C?
3. Which temperature functional form performs best under AIC, BIC, and held-out prediction?
4. Are conclusions driven by influential counties or unstable residual behavior?
5. Is the extreme-heat coefficient stable across historical periods and baseline climates?

## Methods and evidence

| Econometric concept | Climate application | Output |
|---|---|---|
| Frisch-Waugh-Lovell theorem | Partial out precipitation, moderate heat, and state effects | `fwl_verification.csv` |
| Wald restrictions | Test nonlinear heat and precipitation responses | `hypothesis_tests.csv` |
| Information criteria | Compare linear, quadratic, and piecewise temperature models | `functional_form_comparison.csv` |
| Regression diagnostics | Residuals, leverage, and Cook's distance | `influential_counties.csv` |
| Parameter stability | Compare 1960-1980 and 1980-2000 heat coefficients | `parameter_stability.csv` |
| Prediction validation | Five-fold, within-state-stratified validation | `cross_validation_summary.csv` |

## Run

From the repository root, after configuring the official source package:

```bash
Rscript modules/econometric-foundations/R/run_module.R
```

The script fails if the FWL coefficient does not match the full-model coefficient to numerical precision.

## Results

- The FWL residual regression recovers **-0.0044007203**, differing from the full-model coefficient by only **1.8e-17**.
- The hypothesis that temperature slopes are equal below and above 29C is rejected (**chi-squared = 28.66, p < 0.001**).
- Among the tested in-sample specifications, a **28C piecewise GDD threshold** has the lowest AIC; the published 29C threshold is close with a delta AIC of 2.76.
- Piecewise GDD also has the lowest mean held-out RMSE (**0.0853**) compared with quadratic (**0.0876**) and linear (**0.0876**) temperature models.
- The extreme-heat coefficient is negative in both 1960-1980 and 1980-2000, but the earlier estimate is less precise.

These model comparisons describe fit and stability. They do not create a new source of causal identification.

| FWL verification | Functional-form comparison |
|---|---|
| ![FWL decomposition](output/figures/fwl_decomposition.png) | ![Functional-form comparison](output/figures/functional_form_comparison.png) |

| Influence diagnostics | Held-out prediction |
|---|---|
| ![Residual influence](output/figures/residual_influence.png) | ![Cross-validation](output/figures/cross_validation.png) |
