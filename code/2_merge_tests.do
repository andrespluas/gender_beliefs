
* -----------------------------------------------------
* Merge/Append data and Tests
* -----------------------------------------------------

* Date: Feb 26 2026

cls
clear all
set more off



* -----------------------------------------------------
* --------->  Create Paths 
* -----------------------------------------------------

 
if "`c(username)'" == "andrespluas"{
*global PATH "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs"
global RAW "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs/data raw"
global TEMP "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs/data processed"
 }


 * Andres Office PC
 if "`c(username)'" == "andres.pluas"{
global PATH "C:\Users\andres.pluas\Dropbox\gender beliefs"
global RAW "$PATH\data raw"
global TEMP "$PATH\data processed"
global OUT "$PATH\output"
}
 
 

* -----------------------------------------------------
* Append Children 2013 and 2018
* Merge Children - Caregiver and some edits
* -----------------------------------------------------

* 1) Append child cohorts
use "$TEMP/c13r1_child_cleaned.dta", clear
append using "$TEMP/c18r1_child_cleaned.dta"

tempfile child_all child13 child18 child13_m child18_m
save `child_all'

* 2) Merge C13 children with C13 informant
preserve
    keep if year == 2013
    save `child13'
restore

use `child13', clear
* Keep Montevideo from C13 informant source (ECH-based), not from child append artifact
drop montevideo_hh
merge m:1 id_form id_mother using "$TEMP/c13r1_informant_cleaned.dta", keep(master match) gen(_merge_child_cg13)
tab _merge_child_cg13
drop _merge_child_cg13
drop asq3_c asq3_mg asq3_mf asq3_r asq3_s asqse_risk rpt rpint rpext rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes weight_obs_tests
merge 1:1 id_form id_ech n_person using "$TEMP/c13r1_tests_cleaned.dta", keep(master match) gen(_merge_c13_tests)
tab _merge_c13_tests
drop _merge_c13_tests
save `child13_m'

* 3) Merge C18 children with C18 informant
use `child_all', clear
keep if year == 2018
save `child18'

use `child18', clear
merge m:1 id_form using "$TEMP/c18r1_informant_cleaned.dta", keep(master match) gen(_merge_child_cg18)
tab _merge_child_cg18
drop _merge_child_cg18
save `child18_m'

* Back to pooled child-caregiver file
use `child13_m', clear
append using `child18_m'

* Child attendance variable is harmonized as school_care_child in cohort-specific cleaning

* Harmonize labels after append (avoid C13-specific labels carrying over)
label var male_cg "Caregiver is male"
label var age_cg "Caregiver age (years)"
label var age_cg_cat "Caregiver age category"
label var relation_hhh_cg "Caregiver relation with household head"
label var is_hhh_cg "Informant is household head"
label var educ_mother_cg "Informant's mother max education (C18 only)"
label var educ_father_cg "Informant's father max education (C18 only)"
label var mom_age_firstchild_cg "Age when informant's mother had first child (C18 only)"
label define mom_age_firstchild_cg_lbl 1 "<15" 2 "15-19" 3 "20-24" 4 "25-29" 5 "30-34" 6 "35-39" 7 "40-49", replace
label values mom_age_firstchild_cg mom_age_firstchild_cg_lbl
label var college_hhh "Household head reached college-level studies (complete/incomplete)"
label var color_cg "Caregiver color status (1=color, 0=non-color)"
label var highschool_cg "Caregiver high school max level (complete/incomplete)"
label var technical_cg "Caregiver technical education max level (complete/incomplete)"
label var college_cg "Caregiver reached college-level studies (complete/incomplete)"
label var spouse_in_hh "Caregiver lives with spouse/partner"
label var montevideo_hh "Lives in Montevideo"
label var works_cg "Caregiver working"
label var children_4yo_n_hh "Number of children <4 in household"
label var adults_4yo_n_hh "Number of persons >=4 in household"
label var adults_15yo_n_hh "Number of persons >=15 in household"
label var adults_18yo_n_hh "Number of persons >=18 in household"
label var perc_wm_15yo_hh "Share of women among persons >=15 in household"
label var perc_wm_18yo_hh "Share of women among persons >=18 in household"
label var members_n_hh "Number of household members"

* -----------------------------------------------------
* Comment 1: C13-C18 comparability (quick guide)
* -----------------------------------------------------
* Equivalent (same or very close concept):
* infor_relation date_survey birthdate_child age_child days_alive_child age_cat_child male_child girl_child
* school_care_child age_school_care firstcheck_date_card daysto_firstcheck_card
* adopted multiple_birth weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted
* underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child lbw macrosomia weight_obs
* asq3_c asq3_mg asq3_mf asq3_r asq3_s asqse_risk rpt rpint rpext rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes weight_obs_tests
* male_cg age_cg age_cg_cat birthdate_cg spouse_in_hh
* belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg
* religion_raised_cat_cg religion_raised_cg catholic_raised_cg prot_evang_raised_cg
* religion_cat_cg religion_cg catholic_cg prot_evang_cg
* lbchildren_n_cg pregnant_cg desired_lbchildren_n_cg tercile_hh
*
* Approximate (related but not identical source/wording):
* mother_check bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks anemia_dx_child
* relation_hhh_cg color_cg highschool_cg technical_cg college_cg works_cg
* children_4yo_n_hh adults_4yo_n_hh adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh members_n_hh montevideo_hh college_hhh tarjeta_alim_hh
*
* Only C13:
* id_ech id_mother quintile_hh educ_expect_child asignaciones_child firstcheck_age_sr
* daysto_firstcheck_sr late_firstcheck_sr incubator decision_educ decision_health decision_habits decision_limits
* vax_rec_bcg1 vax_rec_pen1 vax_rec_polio1 vax_rec_neu1
* vax_delay_bcg1 vax_delay_pen1 vax_delay_polio1 vax_delay_neu1 vax_delay_any height_birth_child
* athome_cg income_perc_cg rooms_n_hh bedrooms_n_hh department_hh strata_hh region_hh poor_hh
* crececontigo_hh cercanias_hh ech_source
*
* Only C18:
* educ_mother_cg educ_father_cg mom_age_firstchild_cg educ_mother_tc_cg



* -----------------------------------------------------
* Some post append-merge edits and checks
* -----------------------------------------------------

* Child sex dummy for easier coefficient reading
gen girl_child = (male_child == 0) if !missing(male_child)
replace girl_child = 0 if missing(girl_child)
label var girl_child "Child is girl"

* Gestational-age transformations for regression use
gen preterm_child = .
replace preterm_child = 1 if gest_weeks < 37 & gest_weeks < .
replace preterm_child = 0 if gest_weeks >= 37 & gest_weeks < .
label var preterm_child "Preterm birth (<37 weeks)"

gen gest_cat_child = .
replace gest_cat_child = 1 if gest_weeks < 37 & gest_weeks < .
replace gest_cat_child = 2 if inrange(gest_weeks, 37, 40)
replace gest_cat_child = 3 if gest_weeks >= 41 & gest_weeks < .
label define gest_cat_child_lbl 1 "Preterm (<37)" 2 "Term (37-40)" 3 "Late/post-term (41+)", replace
label values gest_cat_child gest_cat_child_lbl
label var gest_cat_child "Gestational age category"

gen age_child_sq = age_child^2 if age_child < .
label var age_child_sq "Age of child squared (_sq)"

gen age_cg_sq = age_cg^2 if age_cg < .
label var age_cg_sq "Caregiver age squared (_sq)"

gen year_18 = year==2018
label var year_18 "Year/cohort 2018"

egen long id_hh = group(year id_form)
label var id_hh "Household ID (group of year and id_form)"

gen technical_or_college_cg = .
replace technical_or_college_cg = 1 if technical_cg==1 | college_cg==1
replace technical_or_college_cg = 0 if inlist(technical_cg,0,1) & inlist(college_cg,0,1) & technical_or_college_cg==.
label var technical_or_college_cg "Caregiver reached technical or college level"

* Informant's mother education (C18): 1 if technical/college, 0 otherwise
gen educ_mother_tc_cg = .
replace educ_mother_tc_cg = 1 if inlist(educ_mother_cg, 4, 5)
replace educ_mother_tc_cg = 0 if inlist(educ_mother_cg, 1, 2, 3, 6, 7, 8)
label var educ_mother_tc_cg "Informant's mother reached technical/college (C18 only)"

gen mom_age_firstchild_teen_cg = .
replace mom_age_firstchild_teen_cg = 1 if inlist(mom_age_firstchild_cg, 1, 2)
replace mom_age_firstchild_teen_cg = 0 if inrange(mom_age_firstchild_cg, 3, 7)
label var mom_age_firstchild_teen_cg "Informant's mother was <=19 at first child (C18 only)"


* -----------------------------------------------------
* ASQ-3 and CBCL dummies
* -----------------------------------------------------

gen asq3_c_rimo = .
replace asq3_c_rimo = 1 if inlist(asq3_c, 1, 2)
replace asq3_c_rimo = 0 if asq3_c==3
label var asq3_c_rimo "ASQ3 communication: risk/monitoring=1"

gen asq3_mg_rimo = .
replace asq3_mg_rimo = 1 if inlist(asq3_mg, 1, 2)
replace asq3_mg_rimo = 0 if asq3_mg==3
label var asq3_mg_rimo "ASQ3 gross motor: risk/monitoring=1"

gen asq3_mf_rimo = .
replace asq3_mf_rimo = 1 if inlist(asq3_mf, 1, 2)
replace asq3_mf_rimo = 0 if asq3_mf==3
label var asq3_mf_rimo "ASQ3 fine motor: risk/monitoring=1"

gen asq3_r_rimo = .
replace asq3_r_rimo = 1 if inlist(asq3_r, 1, 2)
replace asq3_r_rimo = 0 if asq3_r==3
label var asq3_r_rimo "ASQ3 problem solving: risk/monitoring=1"

gen asq3_s_rimo = .
replace asq3_s_rimo = 1 if inlist(asq3_s, 1, 2)
replace asq3_s_rimo = 0 if asq3_s==3
label var asq3_s_rimo "ASQ3 socio-individual: risk/monitoring=1"

gen rpt_bc = .
replace rpt_bc = 1 if inlist(rpt, 2, 3)
replace rpt_bc = 0 if rpt==1
label var rpt_bc "CBCL total: borderline/clinical=1"

gen rpint_bc = .
replace rpint_bc = 1 if inlist(rpint, 2, 3)
replace rpint_bc = 0 if rpint==1
label var rpint_bc "CBCL internalizing: borderline/clinical=1"

gen rpext_bc = .
replace rpext_bc = 1 if inlist(rpext, 2, 3)
replace rpext_bc = 0 if rpext==1
label var rpext_bc "CBCL externalizing: borderline/clinical=1"




* -----------------------------------------------------
* Order
* -----------------------------------------------------

* Order variables: IDs/year/date, caregiver, child, household
local ids_block "id_hh id_form id_mother n_person id_ech year date_survey"
local cg_block "male_cg age_cg age_cg_sq age_cg_cat birthdate_cg relation_hhh_cg is_hhh_cg color_cg highschool_cg technical_cg college_cg technical_or_college_cg spouse_in_hh educ_mother_cg educ_mother_tc_cg educ_father_cg mom_age_firstchild_cg mom_age_firstchild_teen_cg belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg religion_raised_cat_cg religion_raised_cg catholic_raised_cg prot_evang_raised_cg religion_cat_cg religion_cg catholic_cg prot_evang_cg works_cg height_cg weight_cg lbchildren_n_cg pregnant_cg desired_lbchildren_n_cg"
local child_block "infor_relation mother_check birthdate_child age_child age_child_sq days_alive_child age_cat_child male_child girl_child adopted multiple_birth school_care_child age_school_care educ_expect_child asignaciones_child firstcheck_age_sr firstcheck_date_card daysto_firstcheck_card daysto_firstcheck_sr late_firstcheck_sr bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks preterm_child gest_cat_child incubator anemia_dx_child decision_educ decision_health decision_habits decision_limits vax_rec_bcg1 vax_rec_pen1 vax_rec_polio1 vax_rec_neu1 vax_delay_bcg1 vax_delay_pen1 vax_delay_polio1 vax_delay_neu1 vax_delay_any weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child height_birth_child lbw macrosomia"
local hh_block "tercile_hh quintile_hh children_4yo_n_hh adults_4yo_n_hh adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh members_n_hh rooms_n_hh bedrooms_n_hh department_hh montevideo_hh college_hhh strata_hh region_hh poor_hh crececontigo_hh cercanias_hh tarjeta_alim_hh income_perc_cg weight_obs ech_source"
local tests_block "asq3_c asq3_mg asq3_mf asq3_r asq3_s asq3_c_rimo asq3_mg_rimo asq3_mf_rimo asq3_r_rimo asq3_s_rimo asqse_risk rpt rpint rpext rpt_bc rpint_bc rpext_bc rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes weight_obs_tests"
order `ids_block' `cg_block' `child_block' `hh_block' `tests_block'




* -----------------------------------------------------
* First tests
* -----------------------------------------------------

local X_child "girl_child i.age_cat_child school_care_child preterm_child"

local X_cg "age_cg age_cg_sq color_cg highschool_cg technical_cg college_cg"

local X_hh "i.tercile_hh montevideo_hh spouse_in_hh year_18"
local Z_cg "prot_evang_raised_cg perc_wm_15yo_hh"

local outcomes_main "bfed_lt3m anemia_dx_child vax_delay_any stunted underweight wasted overweight obese lbw macrosomia"
local outcomes_tests "asq3_c_rimo asq3_mg_rimo asq3_mf_rimo asq3_r_rimo asq3_s_rimo asqse_risk rpt_bc rpint_bc rpext_bc"
local outcomes "`outcomes_main' `outcomes_tests'"

local int "c.girl_child#c.belief3_cg"


local int_coef "`int'"
local girl_coef "girl_child"
local keep_terms "`int_coef' `girl_coef'"
local coef_labs `"`int_coef' "Girl x Belief" `girl_coef' "Girl child""'

sum `X_child'
sum `X_hh'
sum `X_cg'
sum `Z_cg'
sum `outcomes'



* -----------------------------------------------------
* Probits: naive first tests
* -----------------------------------------------------

* Unweighted

eststo clear
local estimated_models_unw

foreach y of local outcomes {
    qui probit `y' `int' `X_child' `X_cg' `X_hh' `Z_cg', vce(cluster id_hh)
    eststo `y'
    local estimated_models_unw `estimated_models_unw' `y'
}

local n_estimated_unw : word count `estimated_models_unw'
local panel = 1
forvalues s = 1(6)`n_estimated_unw' {
    local e = `s' + 5
    if `e' > `n_estimated_unw' local e = `n_estimated_unw'
    local panel_models
    local panel_titles
    forvalues j = `s'/`e' {
        local m : word `j' of `estimated_models_unw'
        local panel_models `panel_models' `m'
        local panel_titles `"`panel_titles' "`m'""'
    }
    di as txt " "
    di as txt "Interaction table (UNWEIGHTED) panel `panel' (outcomes `s'-`e')"
    esttab `panel_models', keep(`keep_terms') coeflabels(`coef_labs') b(%9.4f) se(%9.4f) star(* 0.10 ** 0.05 *** 0.01) mtitles(`panel_titles') compress nonumbers
    local panel = `panel' + 1
}



* Weighted (main outcomes use weight_obs; test outcomes use weight_obs_tests)
eststo clear
local estimated_models_w

foreach y of local outcomes_main {
    qui probit `y' `int' `X_child' `X_cg' `X_hh' `Z_cg' [pw=weight_obs], vce(cluster id_hh)
    eststo `y'_w
    local estimated_models_w `estimated_models_w' `y'_w
}
foreach y of local outcomes_tests {
    qui probit `y' `int' `X_child' `X_cg' `X_hh' `Z_cg' [pw=weight_obs_tests], vce(cluster id_hh)
    eststo `y'_w
    local estimated_models_w `estimated_models_w' `y'_w
}

local n_estimated_w : word count `estimated_models_w'
local panel_w = 1
forvalues s = 1(6)`n_estimated_w' {
    local e = `s' + 5
    if `e' > `n_estimated_w' local e = `n_estimated_w'
    local panel_models_w
    local panel_titles_w
    forvalues j = `s'/`e' {
        local m : word `j' of `estimated_models_w'
        local panel_models_w `panel_models_w' `m'
        local m_clean = subinstr("`m'","_w","",.)
        local panel_titles_w `"`panel_titles_w' "`m_clean'""'
    }
    di as txt " "
    di as txt "Interaction table (WEIGHTED) panel `panel_w' (outcomes `s'-`e')"
    esttab `panel_models_w', keep(`keep_terms') coeflabels(`coef_labs') b(%9.4f) se(%9.4f) star(* 0.10 ** 0.05 *** 0.01) mtitles(`panel_titles_w') compress nonumbers
    local panel_w = `panel_w' + 1
}


eststo clear



* -----------------------------------------------------
* Final save
* -----------------------------------------------------


save "$TEMP/merged_fortests_cleaned.dta", replace
