* -----------------------------------------------------
* Cleaning C18 Round 1 (child)
* -----------------------------------------------------

* Date: Feb 18 2026

* This do-file cleans the Cohort 18 child dataset, Round 1
* keeping comparability with the final keep-list from c13r1 child clean

cls
clear all
set more off


* -----------------------------------------------------
* --------->  Create Paths
* -----------------------------------------------------

if "`c(username)'" == "andrespluas"{
*global PATH "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs"
global RAW "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs/data raw/"
global TEMP "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs/data processed/"
}

* Andres Office PC
if "`c(username)'" == "andres.pluas"{
global PATH "C:\Users\andres.pluas\Dropbox\gender beliefs"
global RAW "$PATH\data raw"
global TEMP "$PATH\data processed"
global OUT "$PATH\output"
}


use "$TEMP/c18r1_child.dta", clear


* ------------------------------------------------------------
* --------->  IDs and basic dates
* ------------------------------------------------------------

rename formulario id_form
label var id_form "ID form"

rename pernro n_person
label var n_person "Person # in the grilla"

* In C18 child file there is no direct ECH person id (2013: numero)

* Date of survey
capture confirm numeric variable fecha_entrevista
if !_rc {
    gen date_survey = fecha_entrevista
}
else {
    gen s_clean = ustrregexra(fecha_entrevista, "[[:Pd:]]", "/")
    replace s_clean = subinstr(s_clean, "Ene", "Jan", .)
    replace s_clean = subinstr(s_clean, "Abr", "Apr", .)
    replace s_clean = subinstr(s_clean, "Ago", "Aug", .)
    replace s_clean = subinstr(s_clean, "Set", "Sep", .)
    replace s_clean = subinstr(s_clean, "Dic", "Dec", .)
    split s_clean, gen(p) parse("/")
    gen int monthnum = .
    replace monthnum = 1  if p2=="Jan"
    replace monthnum = 2  if p2=="Feb"
    replace monthnum = 3  if p2=="Mar"
    replace monthnum = 4  if p2=="Apr"
    replace monthnum = 5  if p2=="May"
    replace monthnum = 6  if p2=="Jun"
    replace monthnum = 7  if p2=="Jul"
    replace monthnum = 8  if p2=="Aug"
    replace monthnum = 9  if p2=="Sep"
    replace monthnum = 10 if p2=="Oct"
    replace monthnum = 11 if p2=="Nov"
    replace monthnum = 12 if p2=="Dec"
    gen date_survey = mdy(monthnum, real(p1), cond(real(p3)<100, 2000 + real(p3), real(p3)))
    drop s_clean p1 p2 p3 monthnum
}
format date_survey %td
label var date_survey "Date of the survey"

* Child birthdate
capture confirm numeric variable fecha_nacimiento
if !_rc {
    gen birthdate_child = fecha_nacimiento
}
else {
    gen s_clean = ustrregexra(fecha_nacimiento, "[[:Pd:]]", "/")
    replace s_clean = subinstr(s_clean, "Ene", "Jan", .)
    replace s_clean = subinstr(s_clean, "Abr", "Apr", .)
    replace s_clean = subinstr(s_clean, "Ago", "Aug", .)
    replace s_clean = subinstr(s_clean, "Set", "Sep", .)
    replace s_clean = subinstr(s_clean, "Dic", "Dec", .)
    split s_clean, gen(p) parse("/")
    gen int monthnum = .
    replace monthnum = 1  if p2=="Jan"
    replace monthnum = 2  if p2=="Feb"
    replace monthnum = 3  if p2=="Mar"
    replace monthnum = 4  if p2=="Apr"
    replace monthnum = 5  if p2=="May"
    replace monthnum = 6  if p2=="Jun"
    replace monthnum = 7  if p2=="Jul"
    replace monthnum = 8  if p2=="Aug"
    replace monthnum = 9  if p2=="Sep"
    replace monthnum = 10 if p2=="Oct"
    replace monthnum = 11 if p2=="Nov"
    replace monthnum = 12 if p2=="Dec"
    gen birthdate_child = mdy(monthnum, real(p1), cond(real(p3)<100, 2000 + real(p3), real(p3)))
    drop s_clean p1 p2 p3 monthnum
}
format birthdate_child %td
label var birthdate_child "Child birthdate"


* -----------------------------------------------------
* --------->  Informant and child demographics
* -----------------------------------------------------

gen infor_relation = 1 if na1==1 & na1<.
replace infor_relation = 2 if na1==2 & na1<.
replace infor_relation = 3 if na1!=1 & na1!=2 & na1<.
label define infor 1 "Mother" 2 "Father" 3 "Other"
label values infor_relation infor
label var infor_relation "Informant relationship with the child"

* Proxy to 2013 mother_check (no direct AL27 equivalent in C18)
gen mother_check = infor_relation==1 if infor_relation<.
label var mother_check "Mother answers the form"

* Was adopted
gen adopted = na3==1 if na3<.
label var adopted "Child was adopted"

* Multiple birth
gen multiple_birth = cnv_esmult==2 if cnv_esmult<.
label var multiple_birth "Child from a multiple birth"

* Age
gen age_child = edad_meses
label var age_child "Age of child (in months)"

gen days_alive_child = date_survey - birthdate_child if !missing(date_survey, birthdate_child)
replace days_alive_child = . if days_alive_child<0
label var days_alive_child "Age of child in days"

gen age_cat_child = .
replace age_cat_child = 1 if age_child<12 & age_child<.
replace age_cat_child = 2 if age_child>=12 & age_child<24
replace age_cat_child = 3 if age_child>=24 & age_child<36
replace age_cat_child = 4 if age_child>=36 & age_child<.
label define age_catchild 1 "< 1 yo" 2 "1 yo" 3 "2 yo" 4 ">= 3 yo"
label values age_cat_child age_catchild
label var age_cat_child "Age of child (category)"

* Sex
gen male_child = per_sexo==1 if per_sexo<.
label var male_child "Child is male"


* -----------------------------------------------------
* --------->  HH attributes available in C18 child file
* -----------------------------------------------------

* C18 child file has terciles but no household quintile variable comparable to 2013
gen tercile_hh = terciles
label var tercile_hh "HH income tercile"

* Region in C18 child raw: 1 Montevideo, 2 Interior
ds regi*
local region_var : word 1 of `r(varlist)'
gen montevideo_hh = (`region_var'==1) if `region_var'<.
label var montevideo_hh "Lives in Montevideo"

* Statistical weight
destring ponderador, gen(weight_obs) dpcomma
replace weight_obs = . if weight_obs==999 | weight_obs==99999 | weight_obs==999999
label var weight_obs "Weight of the obs"


* -----------------------------------------------------
* --------->  Child socioeconomic and health attributes
* -----------------------------------------------------

* School or childcare attendance (current, comparable to C13 IH2)
gen school_care_child = e238==1 if e238<.
replace school_care_child = 0 if ih1==2
label var school_care_child "Child attends school or childcare"

gen age_school_care = ih13_1
replace age_school_care = . if age_school_care==99
label var age_school_care "Age of first attendance to school/care (months)"

* C18 child file has no strict equivalent to C13 expected education question (IH17).

* First health check date from card (MA10_B)
gen firstcheck_date_card = date(ma10_b, "DMY") if ma10_b!=""
format firstcheck_date_card %td
label var firstcheck_date_card "First health check date (health card)"

gen daysto_firstcheck_card = firstcheck_date_card - birthdate_child if !missing(firstcheck_date_card, birthdate_child)
replace daysto_firstcheck_card = . if daysto_firstcheck_card<0
label var daysto_firstcheck_card "Days from birth to first health check (health card)"

* Breastfeeding: current and duration of exclusive breastfeeding
gen bfed = si8==1 if si8<.
replace bfed = . if si8==99
label var bfed "Child is currently breastfed"

gen bfed_durat = .
replace bfed_durat = 0 if si6==2
replace bfed_durat = si20_ne_1_1 if si20_ne_1==1 & si20_ne_1_1<999 & bfed_durat==.
replace bfed_durat = . if si20_ne_1==99
replace bfed_durat = age_child if bfed_durat>age_child & bfed_durat<. & age_child<.
replace bfed_durat = . if age_child < 6 & age_child!=.
* Outcome observed only for children aged >=6 months
replace bfed_durat = . if si20_ne_1==98
* Exclude ongoing exclusive breastfeeding (right-censored duration)
label var bfed_durat "Duration of exclusive breastfeeding (months)"

* Exclusive breastfeeding duration shorter than 3 months
gen bfed_lt3m = .
replace bfed_lt3m = 1 if !missing(bfed_durat) & bfed_durat < 3
replace bfed_lt3m = 0 if !missing(bfed_durat) & bfed_durat >= 3
replace bfed_lt3m = 0 if si20_ne_1==98 & age_child>=6
label var bfed_lt3m "Exclusive breastfeeding duration <3 months (age>=6)"

* Prenatal checkups from CNV
gen prenatal_checks = .
replace prenatal_checks = 0 if cnv_totcons==0
replace prenatal_checks = 1 if inrange(cnv_totcons,1,3)
replace prenatal_checks = 2 if inrange(cnv_totcons,4,5)
replace prenatal_checks = 3 if inrange(cnv_totcons,6,8)
replace prenatal_checks = 4 if cnv_totcons>=9 & cnv_totcons<97
label define prenat_lbl 0 "No prenatal care" 1 "1-3 checks" 2 "4-5 checks" 3 "6-8 checks" 4 "9+ checks"
label values prenatal_checks prenat_lbl
label var prenatal_checks "Prenatal checks"

gen late_prenatal_check = .
replace late_prenatal_check = 1 if cnv_semprim>13 & cnv_semprim<97
replace late_prenatal_check = 0 if cnv_semprim<=13 & cnv_semprim<97
label var late_prenatal_check "Child had a late prenatal checkup (>13th weeks)"

* Maternal education on labor, breastfeeding or parenting
gen maternal_educ = .
replace maternal_educ = 1 if em22==1
replace maternal_educ = 0 if em22==2
label var maternal_educ "Mother received some educ on labor bfed or parenting"

* Cesarean from CNV type of delivery
gen cesarean = cnv_cesopar==2 if cnv_cesopar<.
label var cesarean "Child's delivery was cesarean"

* Duration of pregnancy
gen gest_weeks = cnv_semgest
replace gest_weeks = . if gest_weeks==99
label var gest_weeks "Duration of pregnancy (weeks)"

* Anemia diagnosis
gen anemia_dx_child = .
replace anemia_dx_child = 1 if si43==1 & si24==1
replace anemia_dx_child = 0 if si43==2
replace anemia_dx_child = 0 if si43==1 & si24==2
label var anemia_dx_child "Child ever diagnosed with anemia"



* -----------------------------------------------------
* --------->  Weight and height variables
* -----------------------------------------------------

destring ma1_1, gen(weight1) dpcomma
label var weight1 "Weight 1 of child (kg)"
destring ma1_2, gen(weight2) dpcomma
label var weight2 "Weight 2 of child (kg)"
destring ma1_3, gen(weight3) dpcomma
label var weight3 "Weight 3 of child (kg)"

replace weight1 = weight1/10 if weight1>40 & (missing(weight2) | abs(weight1/10 - weight2) < abs(weight1 - weight2))
replace weight2 = weight2/10 if weight2>40 & (missing(weight1) | abs(weight2/10 - weight1) < abs(weight2 - weight1))
replace weight3 = weight3/10 if weight3>40 & (missing(weight1) | abs(weight3/10 - weight1) < abs(weight3 - weight1))
* No changes

egen weight_child = rowmean(weight1 weight2 weight3)
label var weight_child "Weight of child (kg)"

destring ma2_1, gen(height1) dpcomma
label var height1 "Height 1 of child (cm)"
destring ma2_2, gen(height2) dpcomma
label var height2 "Height 2 of child (cm)"
destring ma2_3, gen(height3) dpcomma
label var height3 "Height 3 of child (cm)"

replace height1 = height1/10 if height1>150 & (missing(height2) | abs(height1/10 - height2) < abs(height1 - height2))
replace height2 = height2/10 if height2>150 & (missing(height1) | abs(height2/10 - height1) < abs(height2 - height1))
replace height3 = height3/10 if height3>150 & (missing(height1) | abs(height3/10 - height1) < abs(height3 - height1))
* No changes

egen height_child = rowmean(height1 height2 height3)
label var height_child "Height of child (cm)"

* Birthweight from CNV record
gen weight_birth_child = cnv_peso
replace weight_birth_child = . if weight_birth_child>=9000
label var weight_birth_child "Weight at birth"


* -----------------------------------------------------
* --------->  Child anthropometrics outcomes (WHO 2006)
* -----------------------------------------------------

zscore06, s(male_child) male(1) female(0) a(age_child) h(height_child) w(weight_child)

replace haz06 = . if haz06==99
replace waz06 = . if waz06==99
replace whz06 = . if whz06==99
replace bmiz06 = . if bmiz06==99
label var haz06 "Height-for-age z-score (WHO 2006)"
label var waz06 "Weight-for-age z-score (WHO 2006)"
label var whz06 "Weight-for-height z-score (WHO 2006)"
label var bmiz06 "BMI-for-age z-score (WHO 2006)"

gen stunted = .
replace stunted = 1 if !missing(haz06) & haz06 < -2
replace stunted = 0 if !missing(haz06) & haz06 >= -2
label var stunted "Stunted (HAZ<-2)"

gen severe_stunted = .
replace severe_stunted = 1 if !missing(haz06) & haz06 < -3
replace severe_stunted = 0 if !missing(haz06) & haz06 >= -3
label var severe_stunted "Severe stunting (HAZ<-3)"

gen underweight = .
replace underweight = 1 if !missing(waz06) & waz06 < -2
replace underweight = 0 if !missing(waz06) & waz06 >= -2
label var underweight "Underweight (WAZ<-2)"

gen severe_underweight = .
replace severe_underweight = 1 if !missing(waz06) & waz06 < -3
replace severe_underweight = 0 if !missing(waz06) & waz06 >= -3
label var severe_underweight "Severe underweight (WAZ<-3)"

gen wasted = .
replace wasted = 1 if !missing(whz06) & whz06 < -2
replace wasted = 0 if !missing(whz06) & whz06 >= -2
label var wasted "Wasted (WHZ<-2)"

gen severe_wasted = .
replace severe_wasted = 1 if !missing(whz06) & whz06 < -3
replace severe_wasted = 0 if !missing(whz06) & whz06 >= -3
label var severe_wasted "Severe wasting (WHZ<-3)"

gen overweight = .
replace overweight = 1 if !missing(bmiz06) & bmiz06 > 2
replace overweight = 0 if !missing(bmiz06) & bmiz06 <= 2
label var overweight "Overweight (BMIZ>2)"

gen obese = .
replace obese = 1 if !missing(bmiz06) & bmiz06 > 3
replace obese = 0 if !missing(bmiz06) & bmiz06 <= 3
label var obese "Obese (BMIZ>3)"

* Birthweight outcomes (WHO thresholds; grams)
gen lbw = .
replace lbw = 1 if weight_birth_child < 2500 & weight_birth_child < .
replace lbw = 0 if weight_birth_child >= 2500 & weight_birth_child < .
label var lbw "Low birth weight (<2500g)"

gen macrosomia = .
replace macrosomia = 1 if weight_birth_child >= 4000 & weight_birth_child < .
replace macrosomia = 0 if weight_birth_child < 4000
label var macrosomia "Macrosomia (>=4000g)"

* -----------------------------------------------------
* --------->  Child tests (ASQ-3, ASQ-SE, CBCL)
* -----------------------------------------------------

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

rename riesgo_asqse asqse_risk
label var asqse_risk "ASQ-SE risk population"
label define asqse_risk_lbl 0 "Normal" 1 "Risk", replace
label values asqse_risk asqse_risk_lbl

rename rpt_2 rpt
rename rpint_2 rpint
rename rpext_2 rpext
rename rer_2 rer
rename rad_2 rad
rename rqs_2 rqs
rename rra_2 rra
rename rpd_2 rpd
rename rpa_2 rpa
rename rca_2 rca
rename restres_2 restres
rename rdsmaf_2 rdsmaf
rename rdsman_2 rdsman
rename rdsmgen_2 rdsmgen
rename rdsmdefat_2 rdsmdefat
rename rdsmopsdes_2 rdsmopsdes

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

destring ponderador, gen(weight_obs_tests) dpcomma
replace weight_obs_tests = . if weight_obs_tests==999 | weight_obs_tests==99999 | weight_obs_tests==999999
label var weight_obs_tests "Observation weight (tests)"


* -----------------------------------------------------
* --------->  Final checks and save
* -----------------------------------------------------

gen year = 2018
label var year "Survey year"

order year id_form n_person date_survey infor_relation mother_check birthdate_child tercile_hh montevideo_hh adopted multiple_birth age_child days_alive_child age_cat_child male_child school_care_child age_school_care firstcheck_date_card daysto_firstcheck_card bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks anemia_dx_child weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child lbw macrosomia asq3_c asq3_mg asq3_mf asq3_r asq3_s asqse_risk rpt rpint rpext rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes weight_obs weight_obs_tests

sum year id_form n_person date_survey infor_relation mother_check birthdate_child tercile_hh montevideo_hh adopted multiple_birth age_child days_alive_child age_cat_child male_child school_care_child age_school_care firstcheck_date_card daysto_firstcheck_card bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks anemia_dx_child weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child lbw macrosomia asq3_c asq3_mg asq3_mf asq3_r asq3_s asqse_risk rpt rpint rpext rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes weight_obs weight_obs_tests

keep year id_form n_person date_survey infor_relation mother_check birthdate_child tercile_hh montevideo_hh adopted multiple_birth age_child days_alive_child age_cat_child male_child school_care_child age_school_care firstcheck_date_card daysto_firstcheck_card bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks anemia_dx_child weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child lbw macrosomia asq3_c asq3_mg asq3_mf asq3_r asq3_s asqse_risk rpt rpint rpext rer rad rqs rra rpd rpa rca restres rdsmaf rdsman rdsmgen rdsmdefat rdsmopsdes weight_obs weight_obs_tests

save "$TEMP/c18r1_child_cleaned.dta", replace


* -----------------------------------------------------
* --------->  Mapping notes: C13 keep-list vs C18
* -----------------------------------------------------
*
* Variables from C13 keep-list recreated in C18:
* id_form, n_person, date_survey, infor_relation, mother_check, birthdate_child,
* tercile_hh, montevideo_hh, adopted, multiple_birth, age_child, days_alive_child, age_cat_child,
* male_child, school_care_child, age_school_care, firstcheck_date_card,
* daysto_firstcheck_card, bfed, bfed_durat, bfed_lt3m, prenatal_checks,
* late_prenatal_check, maternal_educ, cesarean, gest_weeks, anemia_dx_child, weight_child,
* height_child, haz06, waz06, whz06, bmiz06, stunted, severe_stunted, underweight,
* severe_underweight, wasted, severe_wasted, overweight, obese, weight_birth_child,
* lbw, macrosomia, asq3_c, asq3_mg, asq3_mf, asq3_r, asq3_s, asqse_risk,
* rpt, rpint, rpext, rer, rad, rqs, rra, rpd, rpa, rca, restres, rdsmaf,
* rdsman, rdsmgen, rdsmdefat, rdsmopsdes, weight_obs, weight_obs_tests.
*
* C13 keep-list variables not recreated in C18 (no strict equivalent in C18 child):
* id_ech, id_mother, quintile_hh, asignaciones_child, educ_expect_child, firstcheck_age_sr,
* daysto_firstcheck_sr, late_firstcheck_sr, incubator,
* decision_educ, decision_health, decision_habits, decision_limits,
* vax_rec_bcg1, vax_rec_pen1, vax_rec_polio1, vax_rec_neu1,
* vax_delay_bcg1, vax_delay_pen1, vax_delay_polio1, vax_delay_neu1,
* vax_delay_any, height_birth_child.
*
* Important comparability notes:
* 1) mother_check in C18 is proxied as (informant is mother), since AL27 is not available.
* 2) prenatal variables use CNV fields (cnv_totcons, cnv_semprim) instead of EM5/EM6-style C13 items.
* 3) birthweight uses cnv_peso and invalid high codes are set to missing.
* 4) tarjeta_alim_hh is now built in c18 people and merged through c18 informant.
*
* Mini mapping table (C13 -> C18 child)
* Variable(s)                          | C18 source                     | Status
* -------------------------------------|--------------------------------|----------------------------
* year                                 | Constant (=2018)               | Added for pooling
* id_form n_person                     | Child roster IDs               | Equivalent
* date_survey birthdate_child age_*    | Child module dates + roster    | Equivalent
* infor_relation                       | na1                            | Equivalent
* mother_check                         | Proxy from infor_relation==1   | Approx. equivalent
* male_child                           | Child sex                      | Equivalent
* tercile_hh                           | Household welfare tercile      | Equivalent concept
* montevideo_hh                        | Region (1 Montevideo, 2 Interior) | Equivalent concept
* adopted multiple_birth               | na3 / cnv_esmult               | Equivalent concept
* school_care_child age_school_care          | Child care module              | Equivalent concept
* firstcheck_date_card daysto_firstcheck_card | Health check module            | Equivalent concept
* bfed bfed_durat bfed_lt3m            | Breastfeeding module           | Approx. equivalent
* prenatal_checks late_prenatal_check  | CNV prenatal fields            | Approx. equivalent
* maternal_educ                        | Maternal education item        | Equivalent concept
* cesarean gest_weeks anemia_dx_child  | Birth/health module + CNV      | Equivalent concept
* weight_child height_child            | Anthropometry replicates       | Equivalent
* haz06 waz06 whz06 bmiz06             | zscore06                       | Equivalent
* stunted underweight wasted overweight obese | Derived from z-scores    | Equivalent
* severe_stunted severe_underweight severe_wasted | Derived from z-scores | Equivalent
* weight_birth_child lbw macrosomia    | CNV birthweight + thresholds   | Equivalent concept
* weight_obs                           | Survey weight                  | Equivalent
* asq3_* asqse_risk cbcl scores        | Child tests module             | Equivalent concept
* weight_obs_tests                     | Child file ponderador          | Approx. equivalent
* id_ech id_mother quintile_hh         | Not in C18 child cleaned       | Not recreated
* decision_* incubator vax_*           | No strict equivalent in C18    | Not recreated

