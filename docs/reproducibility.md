# Reproducibility

## Prerequisites

- Approved access to SHDS 2020 microdata from its custodian
- Stata for Stages 1 and 2
- Python with the packages in `requirements.txt` for Stage 3

## Run order

1. Save the approved source survey file locally as `data/SHDS_2020_women.sav`.
2. In Stata, run `code/stage1_cleaning/01_cleaning.do` from its own directory. It writes the cleaned Stage 1 data to `data/derived/`.
3. In Stata, run `code/stage2_statistical_analysis/02_statistical_analysis.do` from its own directory.
4. Open and run `code/stage3_machine_learning/ML_STAGE_3_FINAL_LOCKED.ipynb` from its own directory.

## Important notes

- All data paths in the public code are relative paths. No personal Windows paths are retained.
- The locked Stage 3 notebook uses seed 42, a cluster-aware 80/20 split, and cluster-aware five-fold cross-validation.
- `ML_STAGE_3_FINAL_LOCKED.ipynb` is the final analytical version. `ML_STAGE_3_exploratory.ipynb` is included only to preserve the supplied analytical history.
- The supplied materials do not document exact software-package versions; `requirements.txt` therefore lists package names without fabricated version pins.

