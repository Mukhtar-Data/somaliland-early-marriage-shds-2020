# Methodology

## Population and outcome

The population is ever-married women aged 20-49 years residing in Somaliland. Early marriage is first marriage before age 18 years.

## Data management

Stage 1 retains women who are ever-married, aged 20-49 years, and resident in Somaliland. It checks whether reported age at first marriage exceeds current age, constructs the binary outcome, creates grouped or binary predictors, and retains complete cases for the outcome and prespecified predictors.

## Statistical analysis

Stage 2 reports descriptive statistics and outcome prevalence, then fits separate bivariate logistic regressions. Variables meeting the documented *p* < 0.25 screening criterion are candidates for multivariable modelling. Random-intercept multilevel logistic models account for clustering by survey cluster. The workflow also reports information criteria, ICC, VIF diagnostics, cluster-size checks, and a difficult-optimization stability refit.

## Machine learning

The final locked notebook partitions clusters, not individual observations, into 80% training and 20% testing data. One-hot encoding is fitted to training data only. Logistic regression, random forest, SVM, and XGBoost are compared using an independent cluster-held-out test set and five-fold cluster-aware cross-validation. XGBoost is the final locked predictive model. Feature importance and SHAP are interpreted as predictive contributions, not causal effects.

