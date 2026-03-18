
* -----------------------------------------------------
* Cleaning C13 Round 1 (tests)
* -----------------------------------------------------

* Date: Feb 24 2026

* This do-file cleans the Cohort 13 test datasets, Round 1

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
* --------->  Clean ASQ-3
* -----------------------------------------------------

use "$TEMP/c13r1_test_asq3.dta", clear

rename formulario id_form
label var id_form "ID form"
rename numero id_ech
label var id_ech "ID with ECH"
rename nper n_person
label var n_person "Person # in the grilla"
rename ponderador weight_obs_tests
label var weight_obs_tests "Observation weight (tests)"

rename asq_3 asq3_applied
label var asq3_applied "ASQ-3 applied"
label define asq3_applied_lbl 1 "Has ASQ-3", replace
label values asq3_applied asq3_applied_lbl

label var asq3_c "ASQ-3 communication category"
label var asq3_mg "ASQ-3 gross motor category"
label var asq3_mf "ASQ-3 fine motor category"
label var asq3_r "ASQ-3 problem solving category"
label var asq3_s "ASQ-3 socio-individual category"
label define asq3_cat_lbl 1 "Risk" 2 "Monitoring zone" 3 "Normal", replace
label values asq3_c asq3_cat_lbl
label values asq3_mg asq3_cat_lbl
label values asq3_mf asq3_cat_lbl
label values asq3_r asq3_cat_lbl
label values asq3_s asq3_cat_lbl

tempfile asq3
save `asq3'


* -----------------------------------------------------
* --------->  Clean ASQ-SE
* -----------------------------------------------------

use "$TEMP/c13r1_test_asqse.dta", clear

rename formulario id_form
label var id_form "ID form"
rename numero id_ech
label var id_ech "ID with ECH"
rename nper n_person
label var n_person "Person # in the grilla"

rename riesgo_asqse asqse_risk
label var asqse_risk "ASQ-SE risk population"
label define asqse_risk_lbl 0 "Normal" 1 "Risk", replace
label values asqse_risk asqse_risk_lbl

tempfile asqse
save `asqse'


* -----------------------------------------------------
* --------->  Clean CBCL
* -----------------------------------------------------

use "$TEMP/c13r1_test_cbcl.dta", clear

rename formulario id_form
label var id_form "ID form"
rename numero id_ech
label var id_ech "ID with ECH"
rename nper n_person
label var n_person "Person # in the grilla"

label var cbcl "Has CBCL"
label define cbcl_applied_lbl 1 "Has CBCL", replace
label values cbcl cbcl_applied_lbl

label var rpt "CBCL total problems"
label var rpint "CBCL internalizing problems"
label var rpext "CBCL externalizing problems"
label var rer "CBCL emotionally reactive"
label var rad "CBCL anxious/depressed"
label var rqs "CBCL somatic complaints"
label var rra "CBCL withdrawn"
label var rpd "CBCL sleep problems"
label var rpa "CBCL attention problems"
label var rca "CBCL aggressive behavior"
label var restres "CBCL stress"
label var rdsmaf "CBCL affective problems"
label var rdsman "CBCL anxiety problems"
label var rdsmgen "CBCL generalized developmental problems"
label var rdsmdefat "CBCL attention deficit/hyperactivity problems"
label var rdsmopsdes "CBCL oppositional defiant problems"
label define cbcl_cat_lbl 1 "Normal" 2 "Borderline" 3 "Clinical", replace
label values rpt cbcl_cat_lbl
label values rpint cbcl_cat_lbl
label values rpext cbcl_cat_lbl
label values rer cbcl_cat_lbl
label values rad cbcl_cat_lbl
label values rqs cbcl_cat_lbl
label values rra cbcl_cat_lbl
label values rpd cbcl_cat_lbl
label values rpa cbcl_cat_lbl
label values rca cbcl_cat_lbl
label values restres cbcl_cat_lbl
label values rdsmaf cbcl_cat_lbl
label values rdsman cbcl_cat_lbl
label values rdsmgen cbcl_cat_lbl
label values rdsmdefat cbcl_cat_lbl
label values rdsmopsdes cbcl_cat_lbl

tempfile cbcl
save `cbcl'


* -----------------------------------------------------
* --------->  Merge tests (one row per child)
* -----------------------------------------------------

use `asq3', clear
merge 1:1 id_form id_ech n_person using `asqse', keep(master match using) nogen
merge 1:1 id_form id_ech n_person using `cbcl', keep(master match using) nogen

* ASQ_3 raw flag is 100% equal to 1 in its source file; drop for no variation.
drop asq3_applied
* CBCL raw flag is 100% equal to 1 in its source file; drop for no variation.
drop cbcl

order id_form id_ech n_person weight_obs_tests asq3_c asq3_mg asq3_mf asq3_r asq3_s asqse_risk rpt rpint rpext rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes

save "$TEMP/c13r1_tests_cleaned.dta", replace

