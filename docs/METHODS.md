# Empirical design

The study compares two estimands built from county-level U.S. agricultural data.

The annual panel relates log corn yield to growing degree days below and above 29C and piecewise precipitation, absorbing county and year fixed effects. Identification comes from within-county year-to-year weather variation. Standard errors are clustered by state and observations are weighted by mean county corn area over 1978-2002.

The long-difference model relates the 1980-2000 change in five-year smoothed log corn yield to corresponding changes in temperature exposure and precipitation. State fixed effects absorb common state-level changes. Identification comes from within-state differences in multi-decadal county climate trends. The preferred specification weights by smoothed 1980 corn area and clusters inference by state.

Comparing the two coefficients is informative about adaptation only under the maintained comparability assumptions developed in Burke and Emerick (2016). This repository reproduces that comparison; it does not claim that robustness checks create a new source of causal identification.

## Original extensions

- explicit input checksums and dataset dimensions;
- county-level missingness and variation diagnostics;
- a map showing the geographic source of long-difference variation;
- confidence bands for panel and long-difference temperature-response functions;
- alternative HC1, clustered, unweighted, and trimmed-sample estimates;
- machine-readable reproduction status based on declared tolerances.

