# Early Marriage Among Ever-Married Women in Somaliland, SHDS 2020

## Research title

**Early Marriage Among Ever-Married Women in Somaliland using the 2020 Somali Health and Demographic Survey.**

## Background

This study uses the 2020 Somali Health and Demographic Survey (SHDS) to examine early marriage among ever-married women living in Somaliland. It combines multilevel regression with cluster-aware machine-learning prediction and model interpretation.

## Research objective

To examine characteristics associated with early marriage and to evaluate how well the prespecified study variables predict early marriage.

## Study population

The analytical population comprises ever-married women aged 20-49 years residing in Somaliland. The final complete-case analytical sample contains **3,869 women nested within 140 survey clusters**.

## Data source

Secondary data from the **2020 Somali Health and Demographic Survey (SHDS 2020)**. The manuscript states that access to the microdata is provided by the Somali National Bureau of Statistics microdata repository after registration and approval.

## Outcome definition

Early marriage is first marriage before age 18 years. It is coded as a binary outcome: `1` for marriage before age 18 and `0` for marriage at age 18 or older.

## Predictors

The study includes demographic, socioeconomic, geographic, reproductive, household, media-access, digital-access, and women's decision-making characteristics. The 20 prespecified predictors are listed in [docs/data_dictionary.md](docs/data_dictionary.md).

## Statistical methods

The Stata workflow produces descriptive statistics, bivariate logistic regression, a multivariable logistic model, and random-intercept multilevel logistic models clustered by survey cluster. Candidate variables used a documented bivariate screening criterion of *p* < 0.25. Multicollinearity was assessed with variance inflation factors; model fit, ICC, and stability diagnostics were also examined.

## Machine-learning methods

The locked Python analysis uses a cluster-aware 80/20 train-test split (seed 42), one-hot encoding fitted on the training data, and cluster-aware five-fold cross-validation. It compares logistic regression, random forest, SVM, and XGBoost. The final locked model is XGBoost, interpreted using feature importance and SHAP. Predictive interpretation is not causal interpretation.

## Main findings

Early marriage was reported by 1,389 of 3,869 women (35.9%; 95% CI 34.4-37.4%). The final random-intercept model retained associations with age, education, number of children, births during the preceding five years, mobile-phone ownership, and region. In independent cluster-held-out testing, XGBoost had the strongest overall model performance (AUROC 0.6752; balanced accuracy 0.5862; F1 score 0.3832). The approved numerical results are available in `results/tables/`.

## Reproducibility

Run the stages in order:

1. `code/stage1_cleaning/01_cleaning.do`
2. `code/stage2_statistical_analysis/02_statistical_analysis.do`
3. `code/stage3_machine_learning/ML_STAGE_3_FINAL_LOCKED.ipynb`

Detailed setup notes are in [docs/reproducibility.md](docs/reproducibility.md). The final locked notebook is the authoritative ML version; the exploratory notebook is retained for provenance only.

## Data-access restrictions

No raw or derived survey microdata are included in this repository. This includes `.sav` and `.dta` files. Obtain SHDS 2020 data directly from the data custodian and follow its access conditions. Local relative paths are documented only to support an approved user's reproducible workflow.

## Software used

- Stata (data cleaning and statistical analysis)
- Python (machine learning)
- Python packages used in the locked notebook: NumPy, pandas, scikit-learn, XGBoost, Matplotlib, and SHAP

## Research status

Analysis complete. `ML_STAGE_3_FINAL_LOCKED.ipynb` is the final locked machine-learning workflow. A peer-reviewed publication or DOI is not documented in the supplied project materials.

## Citation

If you use this repository, cite the study title, author, SHDS 2020 data source, and repository URL. See [CITATION.cff](CITATION.cff). Please also cite the original SHDS 2020 data source as required by its custodian.

## Repository map

```text
code/         Reproducible Stata and Python analysis scripts
data/         Data-access guidance only; no microdata
docs/         Study documentation and reproducibility notes
results/      Extracted non-confidential tables and figures
references/   Reference-material inventory; PDFs are not redistributed
manuscript/   Publication-status note; manuscript withheld pending review
```

