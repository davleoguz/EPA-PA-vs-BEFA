# Factor Retention Methods: A Simulation Study

This repository contains the R code for the simulation study titled:

**Comparison between Bayesian Exploratory Factor Analysis
and Classical Exploratory Factor Analysis in the Identification of the 
Internal Structure of Ordinal Scales in Small-Sample Contexts: A Simulation Study**

Two factor retention methods are evaluated across a broad range of factorial
structures using ordinal polytomous data (5 categories):

- **Parallel Analysis (PA)** based on polychoric correlations (`psych`)
- **Bayesian Exploratory Factor Analysis (BEFA)** with non-informative priors (`BayesFM`)

---

## Repository structure

The `EPA-PA vs BEFA` repository is organized as follows:

- The **top-level directory** contains:
  - `README.md` — general project documentation.
  - `R/` — folder with all scripts.
- The **`R/helpers/`** subfolder holds four auxiliary functions:
  - `generate_loadings.R` — samples loadings by magnitude.
  - `factor_corr_matrix.R` — builds the inter-factor correlation matrix.
  - `simulate_ordinal.R` — simulates one ordinal dataset for a given scenario.
  - `parallel_analysis.R` — serves as a Parallel Analysis wrapper.
- The **main scripts** in `R/` follow a numbered sequential workflow:
  - `01_simulate_data.R` — generates and saves all datasets.
  - `02_run_pa.R` — runs Parallel Analysis across all scenarios.
  - `03_run_befa.R` — runs BEFA across all scenarios.

---

## Simulation Design

| Design factor       | Levels                                                                 |
|---------------------|------------------------------------------------------------------------|
| Number of factors   | 2, 4, 5                                                             |
| Number of items     | 5 or 10 per factor                   |
| Sample size         | 5 levels per scenario, from *n* = 11 up to *n* = 500                    |
| Loading magnitude   | Low (0.35–0.50), Medium (0.55–0.70), High (0.75–0.90)                  |
| Factor correlations | Orthogonal, Oblique (r = 0.30), Oblique (r = 0.60)                     |
| Replications        | 200 per scenario                                                           |


---

## Usage

Each script contains a `TEST_MODE` flag at the top.

### Quick check (recommended first run)

`TEST_MODE <- TRUE` is the default. It runs a minimal subset
(5 replications, a few scenarios, shorter MCMC chains) so you can
verify everything works in a few minutes.


### Full study

Set `TEST_MODE <- FALSE` in each script and run in order:

```r
source("R/01_simulate_data.R")   # creates data/ordinal_datasets.rds
source("R/02_run_pa.R")          # writes results_pa.csv
source("R/03_run_befa.R")        # writes results_befa.xlsx
```


> Adjust `workers` in `plan(multisession, workers = ...)` to suit your hardware.

---

## Reproducibility

All scripts set random seeds. Running the workflow from scratch will reproduce
the exact datasets and results reported in the article.
