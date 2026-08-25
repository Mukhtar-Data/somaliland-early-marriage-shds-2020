clear all
set maxvar 6000

*================================================================*
* STAGE 1: DATA CLEANING AND FINAL ANALYTICAL DATASET
*================================================================*

*--------------------------------------------------------------*
* 1. IMPORT AND SELECT VARIABLES
*--------------------------------------------------------------*

* Place the restricted SHDS source file in data/ locally; it is intentionally excluded from Git.
import spss using ///
"../../data/SHDS_2020_women.sav", clear

keep ///
    V001 /// Cluster ID
    V511 V012 V501 V502 ///
    V101 V102 V013 V106 V714 V190 ///
    V743A V743B V743D V743F V745A V745B ///
    V201 V208 V209 V605 ///
    V158 V159 V169A V170 V171

*--------------------------------------------------------------*
* 2. DEFINE ANALYTICAL POPULATION
*--------------------------------------------------------------*

keep if inlist(V502,1,2)
keep if inrange(V012,20,49)
keep if inrange(V101,11,15)

*--------------------------------------------------------------*
* 3. VALIDATE AGE AT FIRST MARRIAGE
*--------------------------------------------------------------*

gen v511_inconsistent = (V511 > V012) if !missing(V511,V012)

label define incons ///
    0 "Consistent" ///
    1 "V511 > current age"

label values v511_inconsistent incons

*--------------------------------------------------------------*
* 4. DEFINE OUTCOME
*--------------------------------------------------------------*

gen early_marriage = (V511 < 18) if !missing(V511)

label variable early_marriage "Marriage before age 18"

label define earlymar ///
    0 "Marriage at age 18 or older" ///
    1 "Marriage before age 18"

label values early_marriage earlymar

*--------------------------------------------------------------*
* 5. RENAME FINAL PREDICTORS
*--------------------------------------------------------------*

rename V001 cluster_id

rename V013 age_group
rename V106 education
rename V714 employment
rename V190 wealth
rename V102 residence
rename V101 region

rename V201 children_ever_born
rename V208 births_last5
rename V605 desire_more_children

rename V158 radio
rename V159 television
rename V169A mobile_ownership
rename V170 financial_account
rename V171 internet_use

rename V743A decision_health
rename V743B decision_purchases
rename V743D decision_visits
rename V743F decision_husband_money

rename V745A house_ownership
rename V745B land_ownership

*--------------------------------------------------------------*
* 6. GROUP CATEGORIES
*--------------------------------------------------------------*

* Children ever born
recode children_ever_born ///
    (0/2 = 1) ///
    (3/5 = 2) ///
    (6/max = 3), gen(children_group)

label define children_lbl ///
    1 "0–2 children" ///
    2 "3–5 children" ///
    3 "6+ children"

label values children_group children_lbl


* Births in last 5 years
recode births_last5 ///
    (0 = 0) ///
    (1 = 1) ///
    (2 = 2) ///
    (3/max = 3), gen(births5_group)

label define births5_lbl ///
    0 "0 births" ///
    1 "1 birth" ///
    2 "2 births" ///
    3 "3+ births"

label values births5_group births5_lbl


* Desire for more children
gen desire_group = .

replace desire_group = 1 if inlist(desire_more_children,1,2)
replace desire_group = 2 if desire_more_children == 4
replace desire_group = 3 if desire_more_children == 5
replace desire_group = 4 if desire_more_children == 6

label define desire_lbl ///
    1 "Wants another child" ///
    2 "Undecided" ///
    3 "Wants no more" ///
    4 "Declared infecund"

label values desire_group desire_lbl


* Radio
gen radio_group = .
replace radio_group = 1 if inlist(radio,1,2)
replace radio_group = 2 if radio == 3

label define media_lbl ///
    1 "Any exposure" ///
    2 "No exposure"

label values radio_group media_lbl


* Television
gen television_group = .
replace television_group = 1 if inlist(television,1,2)
replace television_group = 2 if television == 3

label values television_group media_lbl


* Women's decision-making
label define autonomy_lbl ///
    0 "Others decide" ///
    1 "Respondent participates"

gen decision_health_bin = .
replace decision_health_bin = 1 if inlist(decision_health,1,3)
replace decision_health_bin = 0 if inlist(decision_health,2,4,5,6)
label values decision_health_bin autonomy_lbl

gen decision_purchases_bin = .
replace decision_purchases_bin = 1 if inlist(decision_purchases,1,3)
replace decision_purchases_bin = 0 if inlist(decision_purchases,2,4,5,6)
label values decision_purchases_bin autonomy_lbl

gen decision_visits_bin = .
replace decision_visits_bin = 1 if inlist(decision_visits,1,3)
replace decision_visits_bin = 0 if inlist(decision_visits,2,4,5,6)
label values decision_visits_bin autonomy_lbl

gen decision_husband_money_bin = .
replace decision_husband_money_bin = 1 if inlist(decision_husband_money,1,3)
replace decision_husband_money_bin = 0 if inlist(decision_husband_money,2,4,5,6)
label values decision_husband_money_bin autonomy_lbl


* House ownership
gen house_ownership_bin = .
replace house_ownership_bin = 1 if inlist(house_ownership,1,2,3)
replace house_ownership_bin = 0 if house_ownership == 4

label define ownership_lbl ///
    0 "Does not own" ///
    1 "Owns"

label values house_ownership_bin ownership_lbl


* Land ownership
gen land_ownership_bin = .
replace land_ownership_bin = 1 if inlist(land_ownership,1,2,3)
replace land_ownership_bin = 0 if land_ownership == 4

label values land_ownership_bin ownership_lbl

*--------------------------------------------------------------*
* 7. COMPLETE-CASE SAMPLE
*--------------------------------------------------------------*

egen n_missing = rowmiss( ///
    early_marriage ///
    age_group education employment wealth residence region ///
    children_group births5_group desire_group ///
    radio_group television_group ///
    mobile_ownership financial_account internet_use ///
    decision_health_bin decision_purchases_bin ///
    decision_visits_bin decision_husband_money_bin ///
    house_ownership_bin land_ownership_bin)

keep if n_missing == 0

drop n_missing v511_inconsistent

*--------------------------------------------------------------*
* 8. KEEP FINAL ANALYTICAL VARIABLES
*--------------------------------------------------------------*

keep ///
    cluster_id ///
    early_marriage ///
    age_group education employment wealth residence region ///
    children_group births5_group desire_group ///
    radio_group television_group ///
    mobile_ownership financial_account internet_use ///
    decision_health_bin decision_purchases_bin ///
    decision_visits_bin decision_husband_money_bin ///
    house_ownership_bin land_ownership_bin

compress

*--------------------------------------------------------------*
* 9. FINAL SAMPLE CHECK
*--------------------------------------------------------------*

count
tab early_marriage
egen tag_cluster = tag(cluster_id)
count if tag_cluster == 1
drop tag_cluster

*--------------------------------------------------------------*
* 10. SAVE FINAL STAGE 1 DATASET
*--------------------------------------------------------------*

save ///
"../../data/derived/SLDHS_early_marriage_clean_stage1.dta", replace

*================================================================*
* END OF STAGE 1
*================================================================*
