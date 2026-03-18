
* -----------------------------------------------------
* Model estimation
* -----------------------------------------------------

* Date: Feb 26 2026

cls
clear all
set more off

set linesize 160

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
* --------->  Open merged appended data 
* -----------------------------------------------------

use "$TEMP/merged_fortests_cleaned.dta", clear

* Optional sample selector: all / 2013 / 2018
local sample_year "all"
if "`sample_year'" == "2013" keep if year == 2013
if "`sample_year'" == "2018" keep if year == 2018


drop if mother_check==0
drop if age_cg>45
drop if age_cg<18




* -----------------------------------------------------
* --------->  CFA setup
* -----------------------------------------------------

* Exogenous covariates (ordered as requested)
local X_cg "age_cg age_cg_sq highschool_cg technical_or_college_cg"
local X_cg_raw "age_cg age_cg_sq highschool_cg technical_or_college_cg"
* color_cg

local X_child "girl_child age_child age_child_sq school_care_child preterm_child"
local X_child_raw "girl_child age_child age_child_sq school_care_child preterm_child"

local X_hh "i.tercile_hh montevideo_hh spouse_in_hh year_18"
local X_hh_raw "tercile_hh montevideo_hh spouse_in_hh year_18"


* Excluded instruments
local Z_cg "prot_evang_raised_cg mom_age_firstchild_teen_cg"
local Z_cg "prot_evang_raised_cg"
local Z_cg_raw "`Z_cg'"


* Outcomes
local outcomes_main "bfed_lt3m anemia_dx_child vax_delay_any stunted underweight wasted overweight obese lbw macrosomia"
local outcomes_tests "asq3_c_rimo asq3_mg_rimo asq3_mf_rimo asq3_r_rimo asq3_s_rimo asqse_risk rpt_bc rpint_bc rpext_bc"
local outcomes "`outcomes_main' `outcomes_tests'"


* Weights of obs
local w_main "weight_obs"
local w_tests "weight_obs_tests"


* Endogenous variable and structural interaction
local y1 "belief_and_cg"

gen double girl_x_belief = girl_child*`y1' if !missing(girl_child, `y1')
label var girl_x_belief "Girl x selected belief"


* Choose belief terms in second stage (uncomment one option)
local belief_terms "girl_x_belief"
local belief_terms "`y1' girl_x_belief"


* CF terms toggle:
* Default (recommended): include both CF and CF x Girl
local cf_terms "cf cf_x_girl"
local cf_keep "cf cf_x_girl"
local cf_labs `"cf "CF" cf_x_girl "CF x Girl""'
*
* If you want ONLY interaction as CF term, change the 3 lines above to:
 *local cf_terms "cf_x_girl"
 *local cf_keep "cf_x_girl"
 *local cf_labs `"cf_x_girl "CF x Girl""'

 * If you want ONLY CF term, change the 3 lines above to:
 *local cf_terms "cf"
 *local cf_keep "cf"
 *local cf_labs `"cf "CF""'

gen double cf = .
gen double cf_x_girl = .


local keep_terms "girl_child `belief_terms' `cf_keep'"



* -----------------------------------------------------
* CFA estimation
* -----------------------------------------------------

eststo clear
local estimated_models
local first_stage_models

foreach y of local outcomes_main {
    tempvar touse xb1 Phi1 phi1 Phi1_b
    qui gen byte `touse' = 1
    qui markout `touse' `y' `y1' `w_main' `X_cg_raw' `X_child_raw' `X_hh_raw' `Z_cg_raw'
    qui count if `touse'
    if r(N)==0 {
        di as txt "Skipping `y': no observations in selected sample"
        continue
    }
    qui probit `y1' `X_cg' `X_hh' `Z_cg' [pw=`w_main'] if `touse', vce(cluster id_hh)
    eststo fs_`y'
    local first_stage_models `first_stage_models' fs_`y'

    qui predict double `xb1' if e(sample), xb
    qui gen double `Phi1' = normal(`xb1') if e(sample)
    qui gen double `phi1' = normalden(`xb1') if e(sample)
    qui gen double `Phi1_b' = min(max(`Phi1', 1e-8), 1 - 1e-8) if e(sample)

    qui replace cf = .
    qui replace cf_x_girl = .
    qui replace cf =  `phi1'/`Phi1_b'      if e(sample) & `y1' == 1
    qui replace cf = -`phi1'/(1-`Phi1_b')  if e(sample) & `y1' == 0
    qui replace cf_x_girl = cf*girl_child if e(sample) & !missing(cf, girl_child)

    qui probit `y' `belief_terms' `X_child' `X_cg' `X_hh' `cf_terms' [pw=`w_main'] if `touse', vce(cluster id_hh)
    eststo `y'
    local estimated_models `estimated_models' `y'
}

foreach y of local outcomes_tests {
    tempvar touse xb1 Phi1 phi1 Phi1_b
    qui gen byte `touse' = 1
    qui markout `touse' `y' `y1' `w_tests' `X_cg_raw' `X_child_raw' `X_hh_raw' `Z_cg_raw'
    qui count if `touse'
    if r(N)==0 {
        di as txt "Skipping `y': no observations in selected sample"
        continue
    }
    qui probit `y1' `X_cg' `X_hh' `Z_cg' [pw=`w_tests'] if `touse', vce(cluster id_hh)
    eststo fs_`y'
    local first_stage_models `first_stage_models' fs_`y'

    qui predict double `xb1' if e(sample), xb
    qui gen double `Phi1' = normal(`xb1') if e(sample)
    qui gen double `phi1' = normalden(`xb1') if e(sample)
    qui gen double `Phi1_b' = min(max(`Phi1', 1e-8), 1 - 1e-8) if e(sample)

    qui replace cf = .
    qui replace cf_x_girl = .
    qui replace cf =  `phi1'/`Phi1_b'      if e(sample) & `y1' == 1
    qui replace cf = -`phi1'/(1-`Phi1_b')  if e(sample) & `y1' == 0
    qui replace cf_x_girl = cf*girl_child if e(sample) & !missing(cf, girl_child)

    qui probit `y' `belief_terms' `X_child' `X_cg' `X_hh' `cf_terms' [pw=`w_tests'] if `touse', vce(cluster id_hh)
    eststo `y'
    local estimated_models `estimated_models' `y'
}

local n_estimated : word count `estimated_models'
local panel = 1
if `n_estimated'==0 {
    di as err "No estimable outcomes with current sample and variables."
}
else {
    forvalues s = 1(6)`n_estimated' {
        local e = `s' + 5
        if `e' > `n_estimated' local e = `n_estimated'
        local panel_models
        local panel_models_fs
        local panel_titles
        forvalues j = `s'/`e' {
            local m : word `j' of `estimated_models'
            local t = substr("`m'", 1, 10)
            local panel_models `panel_models' `m'
            local panel_models_fs `panel_models_fs' fs_`m'
            local panel_titles `"`panel_titles' "`t'""'
        }
        di as txt " "
        di as txt "CFA table panel `panel' (outcomes `s'-`e')"
        esttab `panel_models', keep(`keep_terms') b(%9.4f) se(%9.4f) star(* 0.10 ** 0.05 *** 0.01) mtitles(`panel_titles') nonumbers noabbrev varwidth(24)
        di as txt "First-stage Z (same outcomes/samples)"
    esttab `panel_models_fs', keep(`Z_cg') b(%9.4f) se(%9.4f) star(* 0.10 ** 0.05 *** 0.01) mtitles(`panel_titles') nonumbers noabbrev varwidth(24)
        local panel = `panel' + 1
    }
}

eststo clear




* -----------------------------------------------------
* Additional detailed output (single outcome)
* -----------------------------------------------------
* Keeps main workflow unchanged; prints first and second stage for selected y.
local y_focus "asq3_c_rimo"
local w_focus "weight_obs_tests"

tempvar touse_focus xb1_focus Phi1_focus phi1_focus Phi1b_focus
gen byte `touse_focus' = 1
markout `touse_focus' `y_focus' `y1' `w_focus' `X_cg_raw' `X_child_raw' `X_hh_raw' `Z_cg_raw'
count if `touse_focus'
di as txt "Detailed CFA output for `y_focus' (N=" r(N) ")"

if r(N)==0 {
    di as txt "Skipping detailed output: no observations in selected sample"
}
else {
    di as txt " "
    di as txt "First stage (`y1') for `y_focus'"
    probit `y1' `X_cg' `X_hh' `Z_cg' [pw=`w_focus'] if `touse_focus', vce(cluster id_hh)
    testparm `Z_cg'

    predict double `xb1_focus' if e(sample), xb
    gen double `Phi1_focus' = normal(`xb1_focus') if e(sample)
    gen double `phi1_focus' = normalden(`xb1_focus') if e(sample)
    gen double `Phi1b_focus' = min(max(`Phi1_focus', 1e-8), 1 - 1e-8) if e(sample)

    replace cf = .
    replace cf_x_girl = .
    replace cf =  `phi1_focus'/`Phi1b_focus'      if e(sample) & `y1' == 1
    replace cf = -`phi1_focus'/(1-`Phi1b_focus')  if e(sample) & `y1' == 0
    replace cf_x_girl = cf*girl_child if e(sample) & !missing(cf, girl_child)

    di as txt " "
    di as txt "Second stage (`y_focus')"
    probit `y_focus' `belief_terms' `X_child' `X_cg' `X_hh' `cf_terms' [pw=`w_focus'] if `touse_focus', vce(cluster id_hh)
}

drop `touse_focus' `xb1_focus' `Phi1_focus' `phi1_focus' `Phi1b_focus'
