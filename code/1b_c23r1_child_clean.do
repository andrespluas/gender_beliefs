* -----------------------------------------------------
* Cleaning C23 Round 1 (child)
* -----------------------------------------------------

* Date: Feb 19 2026

* This do-file cleans the Cohort 23 child dataset, Round 1
* keeping comparability with the final keep-list from c13r1 child clean

* Note: cleaning was paused here because the C23 informant base does not include
* the question needed to construct the caregiver gender-belief variable.

* Note: anthropometric outcomes have a high share of missing observations.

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


use "$TEMP/c23r1_child.dta", clear


* -----------------------------------------------------
* --------->  Harmonize raw types (known C23 vars)
* -----------------------------------------------------

clonevar ma10_b_raw = ma10_b
clonevar cnv_peso_raw = cnv_peso_recod
clonevar cnv_cesopar_raw = cnv_cesopar_recod
clonevar cnv_semgest_raw = cnv_semgest_recod

foreach v in na1 na3 peredadmeses per_sexo tercil_ysvl w ih1 ih13 ih13_1 si8 si20_ne_1 si20_ne_1_1 em4 em4_1 em22 si43 si24 ma1_1 ma1_2 ma1_3 ma2_1 ma2_2 ma2_3 {
    destring `v', replace force dpcomma
}


* ------------------------------------------------------------
* --------->  IDs and basic dates
* ------------------------------------------------------------

rename numero id_form
label var id_form "ID form"

rename pernro n_person
label var n_person "Person # in the grilla"


* -----------------------------------------------------
* --------->  Informant and child demographics
* -----------------------------------------------------

gen infor_relation = .
replace infor_relation = 1 if na1==1 & na1<.
replace infor_relation = 2 if na1==2 & na1<.
replace infor_relation = 3 if na1!=1 & na1!=2 & na1<.
label define infor 1 "Mother" 2 "Father" 3 "Other", replace
label values infor_relation infor
label var infor_relation "Informant relationship with the child"

gen mother_check = infor_relation==1 if infor_relation<.
label var mother_check "Mother answers the form"

gen adopted = na3==1 if na3<.
label var adopted "Child was adopted"

gen age_child = peredadmeses
label var age_child "Age of child (in months)"

gen age_cat_child = .
replace age_cat_child = 1 if age_child<12 & age_child<.
replace age_cat_child = 2 if age_child>=12 & age_child<24
replace age_cat_child = 3 if age_child>=24 & age_child<36
replace age_cat_child = 4 if age_child>=36 & age_child<.
label define age_catchild 1 "< 1 yo" 2 "1 yo" 3 "2 yo" 4 ">= 3 yo", replace
label values age_cat_child age_catchild
label var age_cat_child "Age of child (category)"

gen male_child = per_sexo==1 if per_sexo<.
label var male_child "Child is male"


* -----------------------------------------------------
* --------->  HH attributes available in C23 child file
* -----------------------------------------------------

gen tercile_hh = tercil_ysvl
label var tercile_hh "HH income tercile"

gen weight_obs = w
label var weight_obs "Weight of the obs"


* -----------------------------------------------------
* --------->  Child socioeconomic and health attributes
* -----------------------------------------------------

gen school_care = ih1==1 if ih1<.
label var school_care "Child attends school or childcare"

gen age_school_care = ih13_1
replace age_school_care = ih13 if missing(age_school_care) & ih13<.
replace age_school_care = . if age_school_care==99
label var age_school_care "Age of first attendance to school/care (months)"

gen first_check_date = date(ma10_b_raw, "DMY") if ma10_b_raw!=""
format first_check_date %td
label var first_check_date "Date of first health check (card)"

gen bfed = si8==1 if si8<.
replace bfed = . if inlist(si8, 9, 99)
label var bfed "Child is currently breastfed"

gen bfed_durat = si20_ne_1_1 if si20_ne_1_1<999
replace bfed_durat = age_child if bfed_durat>age_child & bfed_durat<. & age_child<.
replace bfed_durat = . if age_child < 6 & age_child<.
replace bfed_durat = . if si20_ne_1==98
replace bfed_durat = . if bfed==1
label var bfed_durat "Duration of exclusive breastfeeding (months)"

gen bfed_lt3m = .
replace bfed_lt3m = 1 if !missing(bfed_durat) & bfed_durat < 3
replace bfed_lt3m = 0 if !missing(bfed_durat) & bfed_durat >= 3
replace bfed_lt3m = 0 if si20_ne_1==98 & age_child>=6
replace bfed_lt3m = 0 if bfed==1 & age_child>=6
label var bfed_lt3m "Exclusive breastfeeding duration <3 months (age>=6)"

* Late first prenatal check from EM4_1: weeks of pregnancy at first control
gen late_prenatal_check = .
replace late_prenatal_check = 1 if em4_1>13 & em4_1<.
replace late_prenatal_check = 0 if em4_1<=13 & em4_1<.
label var late_prenatal_check "Child had a late prenatal checkup (>13th weeks)"

gen maternal_educ = .
replace maternal_educ = 1 if em22==1
replace maternal_educ = 0 if em22==2
label var maternal_educ "Mother received some educ on labor bfed or parenting"

gen cesarean = .
replace cesarean = 1 if strpos(lower(cnv_cesopar_raw), "ces")>0
replace cesarean = 0 if strpos(lower(cnv_cesopar_raw), "vag")>0
label var cesarean "Child's delivery was cesarean"

* Categorical gestation-age groups from CNV recode
gen gest_weeks_cat = .
replace gest_weeks_cat = 1 if strpos(lower(cnv_semgest_raw), "extremos")>0
replace gest_weeks_cat = 2 if strpos(lower(cnv_semgest_raw), "28 a 31")>0
replace gest_weeks_cat = 3 if strpos(lower(cnv_semgest_raw), "32 a 34")>0
replace gest_weeks_cat = 4 if strpos(lower(cnv_semgest_raw), "35 a 36")>0
replace gest_weeks_cat = 5 if strpos(lower(cnv_semgest_raw), "37 sem")>0
label define gestw_cat_lbl 1 "Extremely preterm (<28w)" 2 "Very preterm (28-31w)" 3 "Moderate preterm (32-34w)" 4 "Late preterm (35-36w)" 5 "Term (>=37w)", replace
label values gest_weeks_cat gestw_cat_lbl
label var gest_weeks_cat "Gestational age category (CNV recode)"

* Categorical timing of first prenatal check from EM4/EM4_1
gen prenatal_first_check_cat = .
replace prenatal_first_check_cat = 3 if em4==0
replace prenatal_first_check_cat = 1 if em4==1 & em4_1<=13 & em4_1<.
replace prenatal_first_check_cat = 2 if em4==1 & em4_1>13 & em4_1<.
label define prenfirst_cat_lbl 1 "Early (<=13 weeks)" 2 "Late (>13 weeks)" 3 "No prenatal care", replace
label values prenatal_first_check_cat prenfirst_cat_lbl
label var prenatal_first_check_cat "Timing of first prenatal check (category)"

gen anemia_dx_child = .
replace anemia_dx_child = 1 if si43==1 & si24==1
replace anemia_dx_child = 0 if si43==2
replace anemia_dx_child = 0 if si43==1 & si24==2
label var anemia_dx_child "Child ever diagnosed with anemia"


* -----------------------------------------------------
* --------->  Weight and height variables
* -----------------------------------------------------

gen weight1 = ma1_1
gen weight2 = ma1_2
gen weight3 = ma1_3

replace weight1 = . if weight1<=0 | weight1>=999
replace weight2 = . if weight2<=0 | weight2>=999
replace weight3 = . if weight3<=0 | weight3>=999

replace weight1 = weight1/10 if weight1>40 & (missing(weight2) | abs(weight1/10 - weight2) < abs(weight1 - weight2))
replace weight2 = weight2/10 if weight2>40 & (missing(weight1) | abs(weight2/10 - weight1) < abs(weight2 - weight1))
replace weight3 = weight3/10 if weight3>40 & (missing(weight1) | abs(weight3/10 - weight1) < abs(weight3 - weight1))
exit
replace weight1 = . if weight1<=0 | weight1>40
replace weight2 = . if weight2<=0 | weight2>40
replace weight3 = . if weight3<=0 | weight3>40

egen weight_child = rowmean(weight1 weight2 weight3)
label var weight_child "Weight of child (kg)"

gen height1 = ma2_1
gen height2 = ma2_2
gen height3 = ma2_3

replace height1 = . if height1<=0 | height1>=999
replace height2 = . if height2<=0 | height2>=999
replace height3 = . if height3<=0 | height3>=999

replace height1 = height1/10 if height1>150 & (missing(height2) | abs(height1/10 - height2) < abs(height1 - height2))
replace height2 = height2/10 if height2>150 & (missing(height1) | abs(height2/10 - height1) < abs(height2 - height1))
replace height3 = height3/10 if height3>150 & (missing(height1) | abs(height3/10 - height1) < abs(height3 - height1))

replace height1 = . if height1<=30 | height1>130
replace height2 = . if height2<=30 | height2>130
replace height3 = . if height3<=30 | height3>130

egen height_child = rowmean(height1 height2 height3)
label var height_child "Height of child (cm)"

* Categorical birthweight groups from CNV recode
gen birth_weight_cat = .
replace birth_weight_cat = 1 if strpos(lower(cnv_peso_recod), "bajo peso extremo")>0
replace birth_weight_cat = 2 if strpos(lower(cnv_peso_recod), "muy bajo peso")>0
replace birth_weight_cat = 3 if strpos(lower(cnv_peso_recod), "bajo peso (")>0
replace birth_weight_cat = 4 if strpos(lower(cnv_peso_recod), "peso normal")>0
replace birth_weight_cat = 5 if strpos(lower(cnv_peso_recod), "macros")>0
label define bw_cat_lbl 1 "Extremely low (<1000g)" 2 "Very low (1000-1499g)" 3 "Low (1500-2499g)" 4 "Normal (2500-4000g)" 5 "Macrosomic (>4000g)", replace
label values birth_weight_cat bw_cat_lbl
label var birth_weight_cat "Birthweight category (CNV recode)"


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

gen lbw = .
replace lbw = 1 if strpos(lower(cnv_peso_recod), "bajo peso")>0
replace lbw = 1 if strpos(lower(cnv_peso_recod), "muy bajo peso")>0
replace lbw = 1 if strpos(lower(cnv_peso_recod), "bajo peso extremo")>0
replace lbw = 0 if strpos(lower(cnv_peso_recod), "peso normal")>0
replace lbw = 0 if strpos(lower(cnv_peso_recod), "macros")>0
label var lbw "Low birth weight (<2500g)"

gen macrosomia = .
replace macrosomia = 1 if strpos(lower(cnv_peso_recod), "macros")>0
replace macrosomia = 0 if strpos(lower(cnv_peso_recod), "peso normal")>0
replace macrosomia = 0 if strpos(lower(cnv_peso_recod), "bajo peso")>0
replace macrosomia = 0 if strpos(lower(cnv_peso_recod), "muy bajo peso")>0
replace macrosomia = 0 if strpos(lower(cnv_peso_recod), "bajo peso extremo")>0
label var macrosomia "Macrosomia (>=4000g)"


* -----------------------------------------------------
* --------->  Final checks and save
* -----------------------------------------------------

order id_form n_person infor_relation mother_check tercile_hh adopted age_child age_cat_child male_child school_care age_school_care first_check_date bfed bfed_durat bfed_lt3m late_prenatal_check prenatal_first_check_cat maternal_educ cesarean gest_weeks_cat anemia_dx_child weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese birth_weight_cat lbw macrosomia weight_obs

sum id_form n_person infor_relation mother_check tercile_hh adopted age_child age_cat_child male_child school_care age_school_care first_check_date bfed bfed_durat bfed_lt3m late_prenatal_check prenatal_first_check_cat maternal_educ cesarean gest_weeks_cat anemia_dx_child weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese birth_weight_cat lbw macrosomia weight_obs

keep id_form n_person infor_relation mother_check tercile_hh adopted age_child age_cat_child male_child school_care age_school_care first_check_date bfed bfed_durat bfed_lt3m late_prenatal_check prenatal_first_check_cat maternal_educ cesarean gest_weeks_cat anemia_dx_child weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese birth_weight_cat lbw macrosomia weight_obs

save "$TEMP/c23r1_child_cleaned.dta", replace


* -----------------------------------------------------
* --------->  Mapping notes: C13 keep-list vs C23
* -----------------------------------------------------
*
* Variables from C13 keep-list recreated in C23:
* id_form, n_person, infor_relation, mother_check,
* tercile_hh, adopted, age_child, age_cat_child, male_child, school_care,
* age_school_care, first_check_date, bfed, bfed_durat, bfed_lt3m,
* late_prenatal_check, maternal_educ, cesarean, anemia_dx_child,
* weight_child, height_child, haz06, waz06, whz06, bmiz06,
* stunted, severe_stunted, underweight, severe_underweight,
* wasted, severe_wasted, overweight, obese,
* lbw, macrosomia, weight_obs,
* birth_weight_cat, gest_weeks_cat, prenatal_first_check_cat.
*
* C13 keep-list variables not recreated in C23 child (no strict equivalent in C23 child):
* id_ech, id_mother, date_survey, birthdate_child, quintile_hh, asignaciones_child, educ_expect_child,
* multiple_birth, days_alive_child,
* first_check_age, days_to_first_check2, late_first_check2, incubator,
* days_to_first_check, prenatal_checks, gest_weeks, weight_birth_child,
* decision_educ, decision_health, decision_habits, decision_limits,
* vax_rec_bcg1, vax_rec_pen1, vax_rec_polio1, vax_rec_neu1,
* vax_delay_bcg1, vax_delay_pen1, vax_delay_polio1, vax_delay_neu1,
* vax_delay_any, height_birth_child.
