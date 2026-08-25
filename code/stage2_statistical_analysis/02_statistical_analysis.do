clear all
set maxvar 6000

*================================================================*
* STAGE 2: MAIN ANALYSIS
*================================================================*

* Place the restricted derived Stage 1 file in data/derived locally; it is intentionally excluded from Git.
use ///
"../../data/derived/SLDHS_early_marriage_clean_stage1.dta", clear


*--------------------------------------------------------------*
* STEP 1: VERIFY ANALYTICAL DATASET AND CLUSTER ID
*--------------------------------------------------------------*

count

tab early_marriage, missing

describe cluster_id

egen tag_cluster = tag(cluster_id)
count if tag_cluster == 1
drop tag_cluster

bysort cluster_id: gen cluster_size = _N
summarize cluster_size, detail
drop cluster_size


*--------------------------------------------------------------*
* STEP 2: DESCRIPTIVE STATISTICS
*--------------------------------------------------------------*

tab age_group
tab education
tab employment
tab wealth
tab residence
tab region

tab children_group
tab births5_group
tab desire_group

tab radio_group
tab television_group
tab mobile_ownership
tab financial_account
tab internet_use

tab decision_health_bin
tab decision_purchases_bin
tab decision_visits_bin
tab decision_husband_money_bin

tab house_ownership_bin
tab land_ownership_bin


*--------------------------------------------------------------*
* STEP 3: OUTCOME PREVALENCE
*--------------------------------------------------------------*

proportion early_marriage
tab early_marriage, missing


*--------------------------------------------------------------*
* STEP 4: BIVARIATE LOGISTIC REGRESSION
*--------------------------------------------------------------*

logistic early_marriage i.age_group
logistic early_marriage i.education
logistic early_marriage i.employment
logistic early_marriage i.wealth
logistic early_marriage i.residence
logistic early_marriage i.region

logistic early_marriage i.children_group
logistic early_marriage i.births5_group
logistic early_marriage i.desire_group

logistic early_marriage i.radio_group
logistic early_marriage i.television_group
logistic early_marriage i.mobile_ownership
logistic early_marriage i.financial_account
logistic early_marriage i.internet_use

logistic early_marriage i.decision_health_bin
logistic early_marriage i.decision_purchases_bin
logistic early_marriage i.decision_visits_bin
logistic early_marriage i.decision_husband_money_bin

logistic early_marriage i.house_ownership_bin
logistic early_marriage i.land_ownership_bin


*--------------------------------------------------------------*
* STEP 5: CANDIDATES FOR MULTIVARIABLE MODEL
*--------------------------------------------------------------*
* Candidate criterion: p < 0.25 in bivariate analysis
*--------------------------------------------------------------*

display "Candidates: age_group education wealth residence region"
display "           children_group births5_group desire_group"
display "           mobile_ownership decision_husband_money_bin"
display "           house_ownership_bin"


*--------------------------------------------------------------*
* STEP 6: MULTIVARIABLE LOGISTIC REGRESSION
*--------------------------------------------------------------*

logistic early_marriage ///
    i.age_group ///
    i.education ///
    i.wealth ///
    i.residence ///
    i.region ///
    i.children_group ///
    i.births5_group ///
    i.desire_group ///
    i.mobile_ownership ///
    i.decision_husband_money_bin ///
    i.house_ownership_bin


*--------------------------------------------------------------*
* STEP 7: MULTILEVEL NULL MODEL
*--------------------------------------------------------------*

melogit early_marriage ///
    || cluster_id:

estimates store null_model

estat ic


*--------------------------------------------------------------*
* STEP 8: INDIVIDUAL-LEVEL MULTILEVEL MODEL
*--------------------------------------------------------------*

melogit early_marriage ///
    i.age_group ///
    i.education ///
    i.wealth ///
    i.residence ///
    i.children_group ///
    i.births5_group ///
    i.desire_group ///
    i.mobile_ownership ///
    i.decision_husband_money_bin ///
    i.house_ownership_bin ///
    || cluster_id:

estimates store individual_model

estat ic


*--------------------------------------------------------------*
* STEP 9: COMMUNITY-LEVEL MULTILEVEL MODEL
*--------------------------------------------------------------*

melogit early_marriage ///
    i.region ///
    || cluster_id:

estimates store community_model

estat ic


*--------------------------------------------------------------*
* STEP 10: COMBINED MULTILEVEL MODEL
*--------------------------------------------------------------*

melogit early_marriage ///
    i.age_group ///
    i.education ///
    i.wealth ///
    i.residence ///
    i.children_group ///
    i.births5_group ///
    i.desire_group ///
    i.mobile_ownership ///
    i.decision_husband_money_bin ///
    i.house_ownership_bin ///
    i.region ///
    || cluster_id:

estimates store combined_model

estat ic


*--------------------------------------------------------------*
* STEP 11: ICC / RANDOM-EFFECTS ASSESSMENT
*--------------------------------------------------------------*

estimates restore null_model
estat icc

estimates restore individual_model
estat icc

estimates restore community_model
estat icc

estimates restore combined_model
estat icc


*--------------------------------------------------------------*
* STEP 12: MODEL COMPARISON
*--------------------------------------------------------------*

estimates stats ///
    null_model ///
    individual_model ///
    community_model ///
    combined_model


*--------------------------------------------------------------*
* STEP 13: MULTICOLLINEARITY DIAGNOSTICS
*--------------------------------------------------------------*

regress early_marriage ///
    i.age_group ///
    i.education ///
    i.wealth ///
    i.residence ///
    i.children_group ///
    i.births5_group ///
    i.desire_group ///
    i.mobile_ownership ///
    i.decision_husband_money_bin ///
    i.house_ownership_bin ///
    i.region

estat vif


*--------------------------------------------------------------*
* STEP 14: FINAL ADJUSTED MULTILEVEL MODEL
*--------------------------------------------------------------*

melogit early_marriage ///
    i.age_group ///
    i.education ///
    i.wealth ///
    i.residence ///
    i.children_group ///
    i.births5_group ///
    i.desire_group ///
    i.mobile_ownership ///
    i.decision_husband_money_bin ///
    i.house_ownership_bin ///
    i.region ///
    || cluster_id:

estimates store final_model

estat ic
estat icc


*--------------------------------------------------------------*
* STEP 15A: CLUSTER SIZE / SENSITIVITY CHECK
*--------------------------------------------------------------*

bysort cluster_id: gen cluster_n = _N

summarize cluster_n, detail
tab cluster_n if cluster_n <= 5

drop cluster_n


*--------------------------------------------------------------*
* STEP 15B: FINAL MODEL STABILITY / CONVERGENCE
*--------------------------------------------------------------*

melogit early_marriage ///
    i.age_group ///
    i.education ///
    i.wealth ///
    i.residence ///
    i.children_group ///
    i.births5_group ///
    i.desire_group ///
    i.mobile_ownership ///
    i.decision_husband_money_bin ///
    i.house_ownership_bin ///
    i.region ///
    || cluster_id:, difficult

estimates store final_stability

estat ic
estat icc


*--------------------------------------------------------------*
* FINAL: SAVE STAGE 2 ANALYTICAL DATASET
*--------------------------------------------------------------*

compress

save ///
"../../data/derived/SLDHS_early_marriage_stage2_analysis.dta", replace


*================================================================*
* END OF STAGE 2
*================================================================*
