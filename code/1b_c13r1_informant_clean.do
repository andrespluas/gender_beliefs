
* -----------------------------------------------------
* Cleaning C13 Round 1 (informant)
* -----------------------------------------------------

* Date: Feb 10 2026

* This do-file cleans the Cohort 13 informant dataset, Round 1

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
 
 
 
use "$TEMP/c13r1_informant.dta", clear



 
* -----------------------------------------------------
* --------->  Understanding the level of the data 
* -----------------------------------------------------

* formulario: ID del Formulario

* numero: ID con ECH (permite el macheo de las bases de la ECH con Entrevistado y Niño)

* identificacion: ID de la Madre o Tutor (permite el macheo de las bases de Niño y Entrevistado)

* nper_Entrev: N° de persona en grilla, de la persona que responde el formulario de niño. Número de persona en grilla (junto con NUMERO, permite el macheo con la base de personas de la ECH. Se debe eliminar "_Entrev")

* nperen: N° de persona en grilla, de la persona que responde el formulario de niño. (=0 La persona no integra el hogar en la ECH ni actualmente)

* infoen: ¿Existe información del responsable de crianza?

* madre: Ordinal del entrevistado adulto al interior del formulario

* mh1: Indica si existe más de una madre en el hogar o si se entrevistó un nuevo hogar distinto al relevado por la ECH (0 una sola madre en el hogar, 1 nuevo hogar, 2 mas de una madre en el hogar)

* infog: ¿Existe información en grilla de personas?

* respan: Respondente anterior

* Conclusions:
* There can be several "madre" within a "formulario"
* formulario + nperen = identificaion
* 2,665 formularios, 2,711 "madre"


codebook identificacion
* ID of the mother or tutor. # ID = # of obs

codebook identificacion if mh1==0
codebook identificacion if mh1==1
codebook identificacion if mh1==2

codebook formulario if mh1==0
codebook formulario if mh1==1
codebook formulario if mh1==2

codebook numero if mh1==0
codebook numero if mh1==1
codebook numero if mh1==2

* Note: very few households have >1 mother/tutor. Identified when mh1==2


* Id form, mother, ECH and person (within HH)
rename formulario id_form
label var id_form "ID form"
rename identificacion id_mother
label var id_mother "ID mother/tutor"
rename numero id_ech
label var id_ech "ID with ECH"
rename nperen n_person
label var n_person "Person # in the grilla"

count if nper_entrev!=n_person
* Raw var nperen has the same info as nper_entrev (now n_person)




* -----------------------------------------------------
* --------->  Caregiver socio-demog attributes
* -----------------------------------------------------

* Age, male, birthdate, is at home, education (for very few)
gen age_endis       = .
gen male_endis      = .
gen birthdate_cg =""
gen athome_cg = .
gen educ_cg =. 
forvalues i = 1/15 {
    replace age_endis       = edad`i' if n_person == `i'
    replace male_endis      = sexo`i' if n_person == `i'
    replace birthdate_cg = nac`i' if n_person == `i'
    replace athome_cg    = id7_`i' if n_person == `i'
}
forvalues i = 16/19 {
    replace age_endis       = edad`i' if n_person == `i' & age_endis==.
    replace male_endis      = sexo`i' if n_person == `i' & male_endis==.
    replace birthdate_cg = nac`i' if n_person == `i' & birthdate_cg==""
    *replace athome_cg    = id7_`i' if n_person == `i' & age_cg==.
	replace educ_cg = edu`i' if n_person == `i' & educ_cg==.
}
* Note: education is reported for these new members, but athome_cg is not


label var age_endis  "Caregiver age (from ENDIS)"
label var male_endis  "Caregiver is male (from ENDIS)"
label var birthdate_cg "Caregiver birthdate"
label var athome_cg  "Caregiver lives in HH"
label var educ_cg "Caregiver education"


* Checking for irrelevant values for cleaning
tab age_endis
* Abdsurd outliers
tab male_endis
* Needs to be edited as dummy
*tab birthdate_cg
* Needs to be edited as Stata format
tab athome_cg
tab educ_cg


* Cleaning age
replace age_endis=. if age_endis<15 & age_endis!=.

* Cleaning male var
replace male_endis =0 if male_endis==2

* Cleaning at home var
replace athome_cg = . if (athome_cg==0 | athome_cg==9) & athome_cg!=.
replace athome_cg=0 if athome_cg==2 & athome_cg!=.

* Cleaning education var
replace educ_cg = . if (educ_cg==0 | educ_cg==9) & educ_cg!=.
label define edu_cg 1 "No schooling" 2 "Primary" 3 "Police/Military" 4 "Secondary" 5 "Technical/UTU" 6 "University" 7 "Other tertiary"
label values educ_cg edu_cg




* -----------------------------------------------------
* --------->  Date variables
* -----------------------------------------------------

* Birthdate of caregiver
gen str40 s_clean = ustrregexra(birthdate_cg, "[[:Pd:]]", "/")
replace s_clean = subinstr(s_clean, "Ene", "Jan", .)
replace s_clean = subinstr(s_clean, "Abr", "Apr", .)
replace s_clean = subinstr(s_clean, "Ago", "Aug", .)
replace s_clean = subinstr(s_clean, "Dic", "Dec", .)
replace s_clean = subinstr(s_clean, "Set", "Sep", .)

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

gen int year = cond(real(p3) <= 30, 2000 + real(p3), 1900 + real(p3))

gen double birthdate_cg_num = mdy(monthnum, real(p1), year)
format birthdate_cg_num %td
label variable birthdate_cg_num "Caregiver birthdate"

drop s_clean p1 p2 p3 monthnum year
drop birthdate_cg 
rename birthdate_cg_num birthdate_cg


* Date of interview
gen str40 s_clean = ustrregexra(fecha_enc, "[[:Pd:]]", "/")
replace s_clean = subinstr(s_clean, "Ene", "Jan", .)
replace s_clean = subinstr(s_clean, "Abr", "Apr", .)
replace s_clean = subinstr(s_clean, "Ago", "Aug", .)
replace s_clean = subinstr(s_clean, "Dic", "Dec", .)
replace s_clean = subinstr(s_clean, "Set", "Sep", .)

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

gen int year = cond(real(p3) <= 30, 2000 + real(p3), 1900 + real(p3))

gen double date_interview = mdy(monthnum, real(p1), year)
format date_interview %td
label variable date_interview "Date of interview"

drop s_clean p1 p2 p3 monthnum year


* exit

* -----------------------------------------------------
* --------->  Caregiver labor info
* -----------------------------------------------------

* Is working
gen works_cg = tl1==1
replace works_cg =. if tl1==9
label var works_cg "Caregiver works (at least 1h per week)"


* Hours working
gen hours_work_main_cg = tl8 
replace hours_work_main_cg =. if tl8==99
label var hours_work_main_cg "Hours worked in main activity"

gen hours_work_cg = tl9
replace hours_work_cg =. if tl9==99
label var hours_work_cg "Hours worked in all the activities"




* -----------------------------------------------------
* --------->  Caregiver gender beliefs
* -----------------------------------------------------

gen belief1_cg = 1 if cf11i==1
replace belief1_cg=0 if cf11i==2
label var belief1_cg "Boys need to learn how the lead the HH"

gen belief2_cg = 1 if cf11l==1
replace belief2_cg=0 if cf11l==2
label var belief2_cg "Boys take care of themselves, girls need to be taken care of"

gen belief3_cg = 1 if cf11o==1
replace belief3_cg=0 if cf11o==2
label var belief3_cg "Women's place is at home"


corr belief1_cg belief2_cg
corr belief1_cg belief3_cg
corr belief2_cg belief3_cg


* Has the 3 neg beliefs towards girls
gen belief_and_cg = .
replace belief_and_cg = 1 if belief1_cg==1 & belief2_cg==1 & belief3_cg==1
replace belief_and_cg = 0 if !missing(belief1_cg, belief2_cg, belief3_cg) & belief_and_cg==.
label var belief_and_cg "Has all the neg beliefs towards girls"

* Has at least 1 neg belief towards girls
gen belief_or_cg = .
replace belief_or_cg = 1 if belief1_cg==1 | belief2_cg==1 | belief3_cg==1
replace belief_or_cg = 0 if !missing(belief1_cg, belief2_cg, belief3_cg) & belief_or_cg==.
label var belief_or_cg "Has at least one neg belief towards girls"




* -----------------------------------------------------
* --------->  Caregiver religion
* -----------------------------------------------------

* Religion raised in
gen religion_raised_cat_cg = ap1
label var religion_raised_cat_cg "Religion raised in"
label define religion_cg 1 "None" 2 "Roman Catholic" 3 "Protestant" 4 "Evangelical" 5 "Jewish" 6 "Umbanda" 7 "Other"
label values religion_raised_cat_cg religion_cg
replace religion_raised_cat_cg = . if religion_raised_cat_cg==9

gen religion_raised_cg = 1 if religion_raised_cat_cg!=. & religion_raised_cat_cg>1
replace religion_raised_cg = 0  if religion_raised_cat_cg!=. & religion_raised_cat_cg==1
label var religion_raised_cg "Was raised with a religion"

gen catholic_raised_cg = religion_raised_cat_cg==2 if religion_raised_cat_cg!=.
label var catholic_raised_cg "Was raised as catholic"

gen prot_evang_raised_cg = inlist(religion_raised_cat_cg, 3, 4) if religion_raised_cat_cg!=.
label var prot_evang_raised_cg "Was raised as Protestant or Evangelical"


* Current religion
gen religion_cat_cg = ap2
replace religion_cat_cg = . if ap2==0 | ap2==9
label values religion_cat_cg religion_cg
label var religion_cat_cg "Current religion"

gen religion_cg = 1 if religion_cat_cg!=. & religion_cat_cg>1
replace religion_cg = 0  if religion_cat_cg!=. & religion_cat_cg==1
label var religion_cg "Has a religion today"

gen catholic_cg = religion_cat_cg==2 if religion_cat_cg!=.
label var catholic_cg "Is catholic today"

gen prot_evang_cg = inlist(religion_cat_cg, 3, 4) if religion_cat_cg!=.
label var prot_evang_cg "Is Protestant or Evangelical today"




* -----------------------------------------------------
* --------->  Income perception
* -----------------------------------------------------

* (Relative) income perception: 1=poorest, 10=richest
gen income_perc_cg = ap3 
replace income_perc_cg=. if ap3==99
label var income_perc_cg "Income perception scale (10=richest)"




* -----------------------------------------------------
* --------->  Anthropometric measures
* -----------------------------------------------------

* Height
gen height_cg = ms6
replace height_cg = . if ms6==999
label var height_cg "Caregiver's height (cm)"


* Weight
gen weight_cg = ms7
replace weight_cg = . if ms7==999
label var weight_cg "Caregiver's weight (kg)"




* -----------------------------------------------------
* --------->  Fertility
* -----------------------------------------------------

* Number of live-born children the caregiver has had
gen lbchildren_n_cg = rs6
label var lbchildren_n_cg "Number of live-born children the caregiver has had"


* Mother (respondent) is pregnant
* Harmonized coding:
* 1=Yes, 2=No, 9=NS/NC (missing), and missing rs9 among male caregivers -> 0
gen pregnant_cg = .
replace pregnant_cg = 1 if rs9==1
replace pregnant_cg = 0 if rs9==2
replace pregnant_cg = 0 if missing(rs9) & male_endis==1
replace pregnant_cg = . if inlist(rs9, 0, 3, 9)
label var pregnant_cg "Mother is pregnant"


* Desired number of live-born children the caregiver has had
gen desired_lbchildren_n_cg = rs18
replace desired_lbchildren_n_cg = . if rs18 ==99
label var desired_lbchildren_n_cg "Number of live-born children"




* -----------------------------------------------------
* --------->  HH attributes
* -----------------------------------------------------

* Number of children (<4) in HH
gen children_4yo_n_hh = men
replace children_4yo_n_hh = . if men == 0
label var children_4yo_n_hh "Number of children <4 in HH"

* Number of persons (>=4) in HH
gen adults_4yo_n_hh = may
replace adults_4yo_n_hh = . if may == 0
label var adults_4yo_n_hh "Number of persons >=4 in HH"

* Number of persons >=15 and >=18, and women shares at HH level
gen adults_15yo_n_hh = 0
gen adults_18yo_n_hh = 0
gen __women_15yo_n_hh = 0
gen __women_18yo_n_hh = 0

forvalues i = 1/40 {
    capture confirm numeric variable edad`i'
    if !_rc {
        replace adults_15yo_n_hh = adults_15yo_n_hh + (inrange(edad`i', 15, 120))
        replace adults_18yo_n_hh = adults_18yo_n_hh + (inrange(edad`i', 18, 120))
        capture confirm numeric variable sexo`i'
        if !_rc {
            replace __women_15yo_n_hh = __women_15yo_n_hh + (sexo`i' == 2 & inrange(edad`i', 15, 120))
            replace __women_18yo_n_hh = __women_18yo_n_hh + (sexo`i' == 2 & inrange(edad`i', 18, 120))
        }
    }
}

gen perc_wm_15yo_hh = .
replace perc_wm_15yo_hh = __women_15yo_n_hh / adults_15yo_n_hh if adults_15yo_n_hh > 0
gen perc_wm_18yo_hh = .
replace perc_wm_18yo_hh = __women_18yo_n_hh / adults_18yo_n_hh if adults_18yo_n_hh > 0
drop __women_15yo_n_hh __women_18yo_n_hh

label var adults_15yo_n_hh "Number of persons >=15 in HH"
label var adults_18yo_n_hh "Number of persons >=18 in HH"
label var perc_wm_15yo_hh "Share of women among persons >=15 in HH"
label var perc_wm_18yo_hh "Share of women among persons >=18 in HH"

* Number of members in HH
gen members_n_hh = tot
replace members_n_hh=. if tot==0
label var members_n_hh "Number of members in HH"


* Number of rooms and bedrooms of the house
gen rooms_n_hh = oc1
replace rooms_n_hh=. if oc1==99
label var rooms_n_hh "Number of rooms in the house"

gen bedrooms_n_hh = oc2
replace bedrooms_n_hh=. if oc2==99
label var bedrooms_n_hh "Number of bedrooms in the house"


* HH receives or had received Uruguay Crece Contigo
gen crececontigo_hh = oc3==1
replace crececontigo_hh = . if oc3==9
label var crececontigo_hh "Is or has been beneficiary of Uru Crece Contigo"


* HH receives or had received Cercanias of MIDES
gen cercanias_hh = oc4==1
replace cercanias_hh = . if oc4==9
label var cercanias_hh "Is or has been beneficiary of Cercanias"


* HH receives or had received Tarjeta Alimentaria from INDA/MIDES
gen tarjeta_alim_hh = oc5==1
replace tarjeta_alim_hh = . if oc5==9
label var tarjeta_alim_hh "Is or has been beneficiary of Tarjeta Alimentaria"




* -----------------------------------------------------
* --------->  Merge witch ECH data
* -----------------------------------------------------

capture confirm numeric variable id_ech
if _rc == 0 {
    tostring id_ech, replace format(%10.0f)
    replace id_ech = strtrim(id_ech)
}

merge m:1 id_ech n_person using "$TEMP/ech13_personas_cleaned.dta", keep(master match) gen(_merge13)

tempfile matched13 rem13 merged_rem

preserve
    keep if _merge13 == 3
    save `matched13'
restore

keep if _merge13 == 1
save `rem13'

drop _merge13
drop highschool_cg technical_cg college_cg college_hhh department_hh montevideo_hh strata_hh region_hh male_ech age_ech ///
    color_ech spouse_in_hh relation_hhh_ech poor_hh unemp_cg underemp_cg
merge m:1 id_ech n_person using "$TEMP/ech12_personas_cleaned.dta", keep(master match) gen(_merge12)
save `merged_rem'

use `matched13', clear
append using `merged_rem'

gen ech_source = .
replace ech_source = 2013 if _merge13 == 3
replace ech_source = 2012 if _merge12 == 3
label var ech_source "ECH source used in merge"

drop _merge13 _merge12


* Post-merge cleaning and edits

rename relation_hhh_ech relation_hhh_cg
label var relation_hhh_cg "Caregiver relation with the HHH (from ECH)"

gen is_hhh_cg = .
replace is_hhh_cg = 1 if relation_hhh_cg == 1
replace is_hhh_cg = 0 if !missing(relation_hhh_cg) & relation_hhh_cg != 1
label var is_hhh_cg "Informant is household head"
label var college_hhh "HHH reached college-level studies (complete/incomplete)"

gen byte male_cg = male_ech
replace male_cg = male_endis if missing(male_cg) & !missing(male_endis)
label var male_cg "Male (ECH first, ENDIS fallback)"

gen age_cg = age_ech
replace age_cg = age_endis if missing(age_cg) & !missing(age_endis)
replace age_cg = . if age_cg < 15 & age_cg != .
label var age_cg "Age (ECH first, ENDIS fallback)"

gen age_cg_cat = .
replace age_cg_cat = 1 if !missing(age_cg) & age_cg <= 20
replace age_cg_cat = 2 if !missing(age_cg) & inrange(age_cg, 21, 35)
replace age_cg_cat = 3 if !missing(age_cg) & age_cg > 35
label define age_cg_cat_lbl 1 "<=20" 2 "21-35" 3 ">35", replace
label values age_cg_cat age_cg_cat_lbl
label var age_cg_cat "Age category (using age_cg)"

gen byte color_cg = color_ech
label var color_cg "Person of color (from ECH multiple race responses)"

* Merge household-level weights (sum of child observation weights by id_form)
merge m:1 id_form using "$TEMP/weights_obs_by_idform.dta", keep(master match) gen(_merge_w)
drop _merge_w


order id_form id_ech id_mother n_person ///
    age_endis male_endis athome_cg relation_hhh_cg is_hhh_cg birthdate_cg ///
    date_interview works_cg hours_work_main_cg hours_work_cg belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg religion_raised_cat_cg religion_raised_cg catholic_raised_cg ///
    prot_evang_raised_cg religion_cat_cg religion_cg catholic_cg prot_evang_cg income_perc_cg height_cg weight_cg lbchildren_n_cg ///
    pregnant_cg desired_lbchildren_n_cg children_4yo_n_hh adults_4yo_n_hh adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh members_n_hh rooms_n_hh ///
    bedrooms_n_hh crececontigo_hh cercanias_hh tarjeta_alim_hh ///
    highschool_cg technical_cg college_cg college_hhh department_hh montevideo_hh strata_hh region_hh male_ech age_ech ///
    color_ech spouse_in_hh poor_hh ech_source weight_obs ///
    male_cg age_cg age_cg_cat color_cg montevideo_hh






* -----------------------------------------------------
* --------->  Final save
* -----------------------------------------------------

keep id_form id_mother athome_cg relation_hhh_cg is_hhh_cg birthdate_cg ///
      works_cg   belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg religion_raised_cat_cg religion_raised_cg catholic_raised_cg prot_evang_raised_cg religion_cat_cg religion_cg catholic_cg prot_evang_cg income_perc_cg height_cg weight_cg lbchildren_n_cg ///
    pregnant_cg desired_lbchildren_n_cg children_4yo_n_hh adults_4yo_n_hh adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh members_n_hh rooms_n_hh ///
    bedrooms_n_hh crececontigo_hh cercanias_hh tarjeta_alim_hh ///
    highschool_cg technical_cg college_cg college_hhh department_hh montevideo_hh strata_hh region_hh ///
     spouse_in_hh poor_hh ech_source age_cg age_cg_cat color_cg montevideo_hh male_cg


save "$TEMP/c13r1_informant_cleaned.dta", replace
