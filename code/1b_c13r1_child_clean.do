
* -----------------------------------------------------
* Cleaning C13 Round 1 (child)
* -----------------------------------------------------

* Date: Sept 18 2025

* This do-file cleans the Cohort 13 child dataset, Round 1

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
 
 
 
use "$TEMP/c13r1_child.dta", clear





* ------------------------------------------------------------
* --------->  Understanding the level of the data and id vars
* ------------------------------------------------------------

codebook numero
codebook formulario
codebook identificacion


* Id form, mother, ECH and person (within HH)
rename formulario id_form
label var id_form "ID form"
rename identificacion id_mother
label var id_mother "ID mother/tutor"
rename numero id_ech
label var id_ech "ID with ECH"
rename persona n_person
label var n_person "Person # in the grilla"




* -----------------------------------------------------
* --------->  Date of the invterview
* -----------------------------------------------------

gen s_clean = ustrregexra(fch_enc, "[[:Pd:]]", "/")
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

gen date_survey = mdy(monthnum, real(p1), 2000 + real(p3))
format date_survey %td
label variable date_survey "Date of the survey"
drop s_clean p1 p2 p3 monthnum




* -----------------------------------------------------
* --------->  Informant
* -----------------------------------------------------

* Informant relationship with the child
gen infor_relation = 1 if na1==1 & na1!=.
replace infor_relation = 2 if na1==2 & na1!=.
replace infor_relation = 3 if na1!=1 & na1!=2  & na1!=.
label define infor 1 "Mother" 2 "Father" 3 "Other"
label values infor_relation infor
label var infor_relation "Informant relationship with the child"
tab infor_relation
* Note: 97% are mothers



gen mother_check = al27==1
label var mother_check "Mother anwsers the form"
* Note: very few inconsistencies with answer below. This a check for the questions of pregnancy




* -----------------------------------------------------
* --------->  Child birthdate
* -----------------------------------------------------


gen s_clean = ustrregexra(fecha_nac, "[[:Pd:]]", "/")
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

gen birthdate_child = mdy(monthnum, real(p1), 2000 + real(p3))
format birthdate_child %td
label variable birthdate_child "Child birthdate"
drop s_clean p1 p2 p3 monthnum




* -----------------------------------------------------
* ---------> HH attributes
* -----------------------------------------------------

* Geographic information
gen montevideo= region_niñez ==1
label var montevideo "Lives in Montevideo department"

gen department = departamento
label define deptlbl 1 "Montevideo" 2 "Artigas" 3 "Canelones" 4 "Cerro Largo" 5 "Colonia" 6 "Durazno" 7 "Flores" 8 "Florida" 9 "Lavalleja" 10 "Maldonado" 11 "Paysandú" 12 "Río Negro" 13 "Rivera" 14 "Rocha" 15 "Salto" 16 "San José" 17 "Soriano" 18 "Tacuarembó" 19 "Treinta y Tres"
label values department deptlbl
label var department "Department"


* Income information
gen quintile_hh = quintil_dinem
label var quintile_hh "HH income quintile"

gen tercile_hh = tercil_dinem
label var tercile_hh "HH income tercile"


* Statistical weight
destring peso1, gen(weight_obs) dpcomma
label var weight_obs "Weight of the obs"




* -----------------------------------------------------
* --------->  Children socio-demog attributes
* -----------------------------------------------------

* Age
gen age_child = meses
label var age_child "Age of child (in months)"

gen days_alive_child = date_survey - birthdate_child if !missing(date_survey, birthdate_child)
replace days_alive_child = . if days_alive_child<0
label var days_alive_child "Age of child in days"

gen age_cat_child = rango_edad
label define age_catchild 1 "< 1 yo" 2 "1 yo" 3 "2 yo" 4 ">= 3 yo"
label values age_cat_child age_catchild
label var age_cat_child "Age of child (category)"


* Sex
gen male_child = sexo==1
label var male_child "Child is male"


* School or childcare attendance
gen school_care_child = ih2 ==1
label var school_care_child "Child attends school or childcare"

gen age_school_care =  ih13
replace age_school_care=. if age_school_care!=. & age_school_care==99
label var age_school_care "Age of first attendance to school/care (months)"


* Expected education level
gen educ_expect_child = 0 if ih17!=. & ih17<=5
replace educ_expect_child =1 if ih17!=. & ih17>=6
replace educ_expect_child =. if ih17!=. & ih17==9
label var educ_expect_child "Caregiver expects that child will have >HS educ"


* Receives Asignacioens (monetary transfer)
gen asignaciones_child = ih18==1
label var asignaciones_child "Child receives Asignaciones (plan equidad)"


* Was adopted
gen adopted = na3 ==1
label var adopted "Child was adopted"
tab adopted
* Note: less than 0.5%


* Multiple birth
gen multiple_birth = na6==1
label var multiple_birth "Child from a multiple birth"




* -----------------------------------------------------
* --------->  Children health attributes
* -----------------------------------------------------

* Time after birth for first medical check
count if si1a!=. & si1b!=.
count if si1a!=. & si1c!=.
count if si1b!=. & si1c!=.
count if si1a!=. & si1b!=. & si1c!=.
* Note: caregiver only reports one
gen firstcheck_age_sr = .
replace firstcheck_age_sr = si1a / 7 if !missing(si1a) & si1a!=9
replace firstcheck_age_sr = si1b if missing(firstcheck_age_sr) & !missing(si1b) & si1b!=9
replace firstcheck_age_sr = si1c * 4.348 if missing(firstcheck_age_sr) & !missing(si1c) & si1c!=99
replace firstcheck_age_sr = round(firstcheck_age_sr, .01)
label variable firstcheck_age_sr "First health check age (weeks, self-reported)"


* Breastfeedin information: currently bfed and duration of exclusive bfed
gen bfed = si8==1
replace bfed = . if missing(si8)
label var bfed "Child is currently breastfed"

gen bfed_durat = 0 if si6 ==2
* 0 to never breastfed
replace bfed_durat = 0 if si11==1
* 0 if si11 = nunca (exclusive breastfed)
replace bfed_durat = si11a if si11a!=. & bfed_durat==.
* reported duration
replace bfed_durat = 0.5 if si11a!=. & si11a==97
replace bfed_durat = 3 if bfed_durat==. & si11a==. & si11 == 2
replace bfed_durat = 6 if bfed_durat==. & si11a==. & si11 == 3
* Some reported a range but the # of months. I use 3 (for 0-6) and 6 for (>=6months)
* Note: 14 obs have no info (si11 = 9 no sabe)
count if bfed_durat > age_child & bfed_durat!=. & age_child!=.
replace bfed_durat = age_child if bfed_durat > age_child & bfed_durat!=. & age_child!=.
* Note: correcting fews with bfed duration > age
count if bfed_durat > age_child & bfed_durat!=. & age_child!=.
replace bfed_durat = . if age_child < 6 & age_child!=.
* Outcome observed only for children aged >=6 months
replace bfed_durat = . if bfed==1
* Exclude ongoing exclusive breastfeeding (right-censored duration)
label var bfed_durat "Duration of exclusive breastfeeding (months)"
* Small response inconsistencies from source data may remain:
* (i) a few cases with SI11==3 (>6 months) but SI11A reports <6 months.
* These come from reported answers, not from construction logic.


* Prenatal checkups: number and if late
gen prenatal_checks = .
replace prenatal_checks = 0 if em4==2
replace prenatal_checks = em5 if inrange(em5,1,4)
label define prenat_lbl 0 "No prenatal care" 1 "1-3 checks" 2 "4-5 checks" 3 "6-8 checks" 4 "9+ checks"
label values prenatal_checks prenat_lbl
label var prenatal_checks "Prenatal checks"

gen late_prenatal_check = .
replace late_prenatal_check = 0 if inrange(em6,1,5)
replace late_prenatal_check = 1 if inrange(em6,6,10)
label var late_prenatal_check "Child had a late prenatal checkup (>13th weeks)"


* Maternal education
gen maternal_educ = 1 if em21==1
replace maternal_educ =0 if em21==2
label var maternal_educ "Mother received some educ on labor bfed or parenting"


* Cesarean
gen cesarean = em25==2
label var cesarean "Child's delivery was cesarean"


* Duration of pregnancy
gen gest_weeks = em27
replace gest_weeks = . if em27==99
label var gest_weeks "Duration of pregnancy (weeks)"


* Was placed in incubator
gen incubator = 1 if em28==1
replace incubator = 0 if em28==2
label var incubator "Child was placed in incubator after birth"

* Anemia diagnosis
gen anemia_dx_child = .
replace anemia_dx_child = 1 if si24==1
replace anemia_dx_child = 0 if si24==2
label var anemia_dx_child "Child ever diagnosed with anemia"


* Decisions at home (taken mainly by the mother)
gen decision_educ = pc7a==1
replace decision_educ=. if pc7a==9
label var decision_educ "Mother mainly decides on child education"

gen decision_health = pc7b==1
replace decision_health=. if pc7b==9
label var decision_health "Mother mainly decides on child health"

gen decision_habits = pc7c==1
replace decision_habits=. if pc7c==9
label var decision_habits "Mother mainly decides on child habits"

gen decision_limits = pc7d==1
replace decision_limits=. if pc7d==9
label var decision_limits "Mother mainly decides on child limits"




* -----------------------------------------------------
* --------->  Weight and height variables
* -----------------------------------------------------

* Weight and height of child
destring ma1a, gen(weight1) dpcomma
label var weight1 "Weight 1 of child (kg)"
destring ma1b, gen(weight2) dpcomma
label var weight2 "Weight 2 of child (kg)"
* Fix likely decimal-scale errors in either replicate (e.g., 120 instead of 12.0)
replace weight1 = weight1/10 if weight1>40 & (missing(weight2) | abs(weight1/10 - weight2) < abs(weight1 - weight2))
replace weight2 = weight2/10 if weight2>40 & (missing(weight1) | abs(weight2/10 - weight1) < abs(weight2 - weight1))
gen dif = weight1-weight2
sum dif, d
drop dif
count if weight1==. & weight2!=.
count if weight1!=. & weight2==.
egen weight_child = rowmean(weight1 weight2)
label var weight_child "Weight of child (kg)"
* Note: mean between weight1 and weight2 was computed

destring ma2a, gen(height1) dpcomma
label var height1 "Height 1 of child (cm)"
destring ma2b, gen(height2) dpcomma
label var height2 "Height 2 of child (cm)"
* Fix likely decimal-scale errors in either replicate (e.g., 850 instead of 85.0)
replace height1 = height1/10 if height1>150 & (missing(height2) | abs(height1/10 - height2) < abs(height1 - height2))
replace height2 = height2/10 if height2>150 & (missing(height1) | abs(height2/10 - height1) < abs(height2 - height1))
gen dif = height1-height2
sum dif, d
drop dif
count if height1==. & height2!=.
count if height1!=. & height2==.
egen height_child = rowmean(height1 height2)
label var height_child "Height of child (cm)"


* Weight and height of child at birth
destring ma10b, gen(height_birth_child) dpcomma
label var height_birth_child "Height at birth"

gen weight_birth_child = ma10c
label var weight_birth_child "Weight at birth"
replace weight_birth_child=weight_birth_child/10 if weight_birth_child!=. & weight_birth_child>10000
* A couple of absurd values, most probably an error with the decimal. Were divided by 10




* -----------------------------------------------------
* --------->  Vaccination decisions (delay)
* -----------------------------------------------------

* Top 4 first doses by valid date coverage in MA6:
* BCG (A), PEN1 (B), POLIO1 (F), NEU1 (L)
*
* Delay rule:
* delay = 1 if first-dose date is after (threshold + grace window)
* delay = 0 if first-dose date is on/before that cutoff
*
* Thresholds:
* BCG  -> 0 months
* PEN1 -> 2 months
* POL1 -> 2 months
* NEU1 -> 2 months
*
* Grace window relaxed to 45 days (instead of 30) because day=15 is assumed.
* 2 months approximated as 61 days.

local grace_days = 45

* Build first-dose dates from card info (MA6* month/year). Day set to 15.
gen vax_date_bcg1 = .
replace vax_date_bcg1 = mdy(ma6a1, 15, ma6a2) if inrange(ma6a1,1,12) & ma6a2>1980 & ma6a2<.
format vax_date_bcg1 %td

gen vax_date_pen1 = .
replace vax_date_pen1 = mdy(ma6b1, 15, ma6b2) if inrange(ma6b1,1,12) & ma6b2>1980 & ma6b2<.
format vax_date_pen1 %td

gen vax_date_polio1 = .
replace vax_date_polio1 = mdy(ma6f1, 15, ma6f2) if inrange(ma6f1,1,12) & ma6f2>1980 & ma6f2<.
format vax_date_polio1 %td

gen vax_date_neu1 = .
replace vax_date_neu1 = mdy(ma6l1, 15, ma6l2) if inrange(ma6l1,1,12) & ma6l2>1980 & ma6l2<.
format vax_date_neu1 %td

* Date observed flags (valid month/year on card).
gen vax_rec_bcg1 = !missing(vax_date_bcg1)
gen vax_rec_pen1 = !missing(vax_date_pen1)
gen vax_rec_polio1 = !missing(vax_date_polio1)
gen vax_rec_neu1 = !missing(vax_date_neu1)

* Deadlines (threshold + relaxed grace), using child birthdate only.
gen vax_deadline_bcg1 = birthdate_child + `grace_days'
gen vax_deadline_pen1 = birthdate_child + 61 + `grace_days'
gen vax_deadline_polio1 = birthdate_child + 61 + `grace_days'
gen vax_deadline_neu1 = birthdate_child + 61 + `grace_days'
format vax_deadline_bcg1 %td
format vax_deadline_pen1 %td
format vax_deadline_polio1 %td
format vax_deadline_neu1 %td
label var vax_deadline_bcg1 "BCG first-dose delay cutoff date"
label var vax_deadline_pen1 "PEN1 first-dose delay cutoff date"
label var vax_deadline_polio1 "POL1 first-dose delay cutoff date"
label var vax_deadline_neu1 "NEU1 first-dose delay cutoff date"

* Vaccine-specific delay dummies (only when first-dose date is observed).
gen vax_delay_bcg1 = .
replace vax_delay_bcg1 = (vax_date_bcg1 > vax_deadline_bcg1) if !missing(vax_date_bcg1, vax_deadline_bcg1)

gen vax_delay_pen1 = .
replace vax_delay_pen1 = (vax_date_pen1 > vax_deadline_pen1) if !missing(vax_date_pen1, vax_deadline_pen1)

gen vax_delay_polio1 = .
replace vax_delay_polio1 = (vax_date_polio1 > vax_deadline_polio1) if !missing(vax_date_polio1, vax_deadline_polio1)

gen vax_delay_neu1 = .
replace vax_delay_neu1 = (vax_date_neu1 > vax_deadline_neu1) if !missing(vax_date_neu1, vax_deadline_neu1)

* Child-level dummy: at least one delayed vaccine among the 4.
gen vax_delay_any = .
replace vax_delay_any = 1 if vax_delay_bcg1==1 | vax_delay_pen1==1 | vax_delay_polio1==1 | vax_delay_neu1==1
replace vax_delay_any = 0 if vax_delay_any==. & (vax_delay_bcg1==0 | vax_delay_pen1==0 | vax_delay_polio1==0 | vax_delay_neu1==0)

label var vax_rec_bcg1 "BCG first-dose date"
label var vax_rec_pen1 "PEN1 first-dose date"
label var vax_rec_polio1 "POL1 first-dose date"
label var vax_rec_neu1 "NEU1 first-dose date"
label var vax_delay_bcg1 "BCG first dose delayed"
label var vax_delay_pen1 "PEN1 first dose delayed"
label var vax_delay_polio1 "POL1 first dose delayed"
label var vax_delay_neu1 "NEU1 first dose delayed"
label var vax_delay_any "Any delay in top-4 first-dose vaccines"




* -----------------------------------------------------
* --------->  Health checkups
* -----------------------------------------------------

* First health check date from card (MA10D)
gen firstcheck_date_card = .
capture confirm string variable ma10d
if !_rc {
    gen s_clean = ustrregexra(ma10d, "[[:Pd:]]", "/")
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

    replace firstcheck_date_card = mdy(monthnum, real(p1), 2000 + real(p3))
    drop s_clean p1 p2 p3 monthnum
}
else {
    replace firstcheck_date_card = ma10d if ma10d<.
}
format firstcheck_date_card %td
label var firstcheck_date_card "First health check date (health card)"

gen daysto_firstcheck_card = firstcheck_date_card - birthdate_child if !missing(firstcheck_date_card, birthdate_child)
replace daysto_firstcheck_card = . if daysto_firstcheck_card<0
label var daysto_firstcheck_card "Days from birth to first health check (health card)"

* Self-reported timing to first checkup (SI1*), converted to days
gen daysto_firstcheck_sr = .
replace daysto_firstcheck_sr = si1a if !missing(si1a)
replace daysto_firstcheck_sr = si1b * 7 if missing(daysto_firstcheck_sr) & !missing(si1b)
replace daysto_firstcheck_sr = si1c * 30 if missing(daysto_firstcheck_sr) & !missing(si1c)
label var daysto_firstcheck_sr "Days from birth to first health check (self-reported)"

* Late first checkup from self-reports, only among visits for routine control
* Note: cases where first visit was due to illness (si2==1) are excluded.
gen late_firstcheck_sr = .
replace late_firstcheck_sr = 1 if si2!=1 & !missing(daysto_firstcheck_sr) & daysto_firstcheck_sr>=14
replace late_firstcheck_sr = 0 if si2!=1 & !missing(daysto_firstcheck_sr) & daysto_firstcheck_sr<14
replace late_firstcheck_sr = 1 if si1d==98 & !missing(days_alive_child) & days_alive_child>14
label var late_firstcheck_sr "Late first health check >=14 days (self-reported, routine controls)"




* -----------------------------------------------------
* --------->  Breastfeeding outcomes
* -----------------------------------------------------

* Exclusive breastfeeding duration shorter than 3 months
* =1 if duration <3 months
* =0 if duration >=3 months
* =0 if currently exclusively breastfed and age>=6 months
* =. if age<6 months (outcome not observed yet)
gen bfed_lt3m = .
replace bfed_lt3m = 1 if !missing(bfed_durat) & bfed_durat < 3
replace bfed_lt3m = 0 if !missing(bfed_durat) & bfed_durat >= 3
replace bfed_lt3m = 0 if bfed==1 & age_child>=6
label var bfed_lt3m "Exclusive breastfeeding duration <3 months (age>=6)"
* bfed_lt3m is defined for children aged >=6 months;
* ongoing exclusive breastfeeding is retained as 0 only for age>=6 months.
* Data check (age_child==3 months): N=21; bfed_durat distribution is 0(1), 0.5(1), 1(2), 2(1), 3(16).
* Hence, there is 1 case with bfed_durat==2 at age 3 months (possible recall/rounding noise).




* -----------------------------------------------------
* --------->  Child anthropometrics outcomes (WHO 2006)
* -----------------------------------------------------

* zscore06 requires sex (coded male/female), age in months, and anthropometrics.
* male_child is coded 1=male, 0=female.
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
* --------->  Final checks and save
* -----------------------------------------------------

gen year = 2013
label var year "Survey year"

order year id_ech id_form n_person id_mother date_survey infor_relation mother_check birthdate_child montevideo department quintile_hh tercile_hh adopted multiple_birth age_child days_alive_child age_cat_child male_child school_care_child age_school_care educ_expect_child asignaciones_child firstcheck_age_sr firstcheck_date_card daysto_firstcheck_card daysto_firstcheck_sr late_firstcheck_sr bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks incubator anemia_dx_child decision_educ decision_health decision_habits decision_limits vax_rec_bcg1 vax_rec_pen1 vax_rec_polio1 vax_rec_neu1 vax_delay_bcg1 vax_delay_pen1 vax_delay_polio1 vax_delay_neu1 vax_delay_any weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child height_birth_child lbw macrosomia weight_obs


sum year id_ech id_form n_person id_mother date_survey infor_relation mother_check birthdate_child montevideo department quintile_hh tercile_hh adopted multiple_birth age_child days_alive_child age_cat_child male_child school_care_child age_school_care educ_expect_child asignaciones_child firstcheck_age_sr firstcheck_date_card daysto_firstcheck_card daysto_firstcheck_sr late_firstcheck_sr bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks incubator anemia_dx_child decision_educ decision_health decision_habits decision_limits vax_rec_bcg1 vax_rec_pen1 vax_rec_polio1 vax_rec_neu1 vax_delay_bcg1 vax_delay_pen1 vax_delay_polio1 vax_delay_neu1 vax_delay_any weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child height_birth_child lbw macrosomia weight_obs


keep year id_ech id_form n_person id_mother date_survey infor_relation mother_check birthdate_child quintile_hh tercile_hh adopted multiple_birth age_child days_alive_child age_cat_child male_child school_care_child age_school_care educ_expect_child asignaciones_child firstcheck_age_sr firstcheck_date_card daysto_firstcheck_card daysto_firstcheck_sr late_firstcheck_sr bfed bfed_durat bfed_lt3m prenatal_checks late_prenatal_check maternal_educ cesarean gest_weeks incubator anemia_dx_child decision_educ decision_health decision_habits decision_limits vax_rec_bcg1 vax_rec_pen1 vax_rec_polio1 vax_rec_neu1 vax_delay_bcg1 vax_delay_pen1 vax_delay_polio1 vax_delay_neu1 vax_delay_any weight_child height_child haz06 waz06 whz06 bmiz06 stunted severe_stunted underweight severe_underweight wasted severe_wasted overweight obese weight_birth_child height_birth_child lbw macrosomia weight_obs




save "$TEMP/c13r1_child_cleaned.dta", replace



/*

* -----------------------------------------------------
* --------->  Weights of obs by id_form
* -----------------------------------------------------

keep id_form weight_obs
collapse (sum) weight_obs, by(id_form)
label var weight_obs "Sum of observation weights by id_form"

save "$TEMP/weights_obs_by_idform.dta", replace


*/



