* -----------------------------------------------------
* Cleaning C18 Round 1 (informant)
* -----------------------------------------------------

* Date: Feb 19 2026

* This do-file cleans the Cohort 18 informant dataset, Round 1
* maximizing comparability with the final keep-list from c13r1 informant clean.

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


use "$TEMP/c18r1_informant.dta", clear


* -----------------------------------------------------
* --------->  Harmonize raw types
* -----------------------------------------------------

clonevar per_fechanac_raw = per_fechanac

foreach v in formulario pernro per_sexo e27 e33 as3 as4 as5 rs1 rs1_1 rs9 rs18 rs18_1 ap1 ap2 pc1_9 pc1_12 pc1_16 mam1_1 mam1_2 mam1_3 mam2_1 mam2_2 mam2_3 {
    destring `v', replace force dpcomma
}


* -----------------------------------------------------
* --------->  IDs and caregiver basic demographics
* -----------------------------------------------------

rename formulario id_form
label var id_form "ID form"

rename pernro n_person
label var n_person "Person # in the grilla"

* Caregiver sex and age
gen male_cg = per_sexo==1 if per_sexo<.
label var male_cg "Male (from ENDIS)"

gen age_cg = e27
replace age_cg = . if age_cg<15 & age_cg!=.
replace age_cg = . if inlist(age_cg, 98, 99)
label var age_cg "Age (from ENDIS)"

gen age_cg_cat = .
replace age_cg_cat = 1 if !missing(age_cg) & age_cg <= 20
replace age_cg_cat = 2 if !missing(age_cg) & inrange(age_cg, 21, 35)
replace age_cg_cat = 3 if !missing(age_cg) & age_cg > 35
label define age_cg_cat_lbl 1 "<=20" 2 "21-35" 3 ">35", replace
label values age_cg_cat age_cg_cat_lbl
label var age_cg_cat "Age category"

* Birthdate caregiver
gen birthdate_cg = .
capture confirm string variable per_fechanac_raw
if !_rc {
    replace birthdate_cg = date(per_fechanac_raw, "DMY") if missing(birthdate_cg)
    replace birthdate_cg = date(per_fechanac_raw, "YMD") if missing(birthdate_cg)
}
else {
    replace birthdate_cg = per_fechanac_raw if per_fechanac_raw<.
}
format birthdate_cg %td
replace birthdate_cg = . if birthdate_cg < td(01jan1940) | birthdate_cg > td(31dec2018)
label var birthdate_cg "Caregiver birthdate"

* Spouse/partner in household
gen spouse_in_hh = e33==1 if e33<.
replace spouse_in_hh = . if e33==9
label var spouse_in_hh "Lives with spouse/partner"

* C18-only family background
gen educ_mother_cg = as4
replace educ_mother_cg = . if inlist(educ_mother_cg, 0, 9, 99)
label define educ_parent_cg_lbl 1 "Primary" 2 "Lower secondary" 3 "Upper secondary" 4 "Technical (UTU)" 5 "College/tertiary" 6 "Police/military" 7 "No schooling" 8 "Did not know parent", replace
label values educ_mother_cg educ_parent_cg_lbl
label var educ_mother_cg "Informant's mother max education (C18 only)"

gen educ_father_cg = as3
replace educ_father_cg = . if inlist(educ_father_cg, 0, 9, 99)
label values educ_father_cg educ_parent_cg_lbl
label var educ_father_cg "Informant's father max education (C18 only)"

gen mom_age_firstchild_cg = as5
replace mom_age_firstchild_cg = . if inlist(mom_age_firstchild_cg, 0, 9, 99)
label define mom_age_firstchild_cg_lbl 1 "<15" 2 "15-19" 3 "20-24" 4 "25-29" 5 "30-34" 6 "35-39" 7 "40-49", replace
label values mom_age_firstchild_cg mom_age_firstchild_cg_lbl
label var mom_age_firstchild_cg "Age when informant's mother had first child (C18 only)"


* -----------------------------------------------------
* --------->  Gender beliefs (C18 equivalent)
* -----------------------------------------------------

* C18 PC1 items match the C13 CF11 wording for gender beliefs.
* 1 = yes (endorses statement), 2 = no.
gen belief1_cg = .
replace belief1_cg = 1 if pc1_9==1
replace belief1_cg = 0 if pc1_9==2
label var belief1_cg "Boys need to learn how to lead HH"

gen belief2_cg = .
replace belief2_cg = 1 if pc1_12==1
replace belief2_cg = 0 if pc1_12==2
label var belief2_cg "Boys take care of themselves, girls need care"

gen belief3_cg = .
replace belief3_cg = 1 if pc1_16==1
replace belief3_cg = 0 if pc1_16==2
label var belief3_cg "Women's place is at home"

* Belief aggregates
gen belief_and_cg = .
replace belief_and_cg = 1 if belief1_cg==1 & belief2_cg==1 & belief3_cg==1
replace belief_and_cg = 0 if !missing(belief1_cg, belief2_cg, belief3_cg) & belief_and_cg==.
label var belief_and_cg "Has all the neg beliefs towards girls"

gen belief_or_cg = .
replace belief_or_cg = 1 if belief1_cg==1 | belief2_cg==1 | belief3_cg==1
replace belief_or_cg = 0 if !missing(belief1_cg, belief2_cg, belief3_cg) & belief_or_cg==.
label var belief_or_cg "Has at least one neg belief towards girls"


* -----------------------------------------------------
* --------->  Religion
* -----------------------------------------------------

gen religion_raised_cat_cg = ap1
replace religion_raised_cat_cg = . if inlist(religion_raised_cat_cg,0,9,99)
label define religion_cg 1 "None" 2 "Roman Catholic" 3 "Protestant" 4 "Evangelical" 5 "Jewish" 6 "Umbanda" 7 "Other", replace
label values religion_raised_cat_cg religion_cg
label var religion_raised_cat_cg "Religion raised in"

gen religion_raised_cg = .
replace religion_raised_cg = 1 if religion_raised_cat_cg>1 & religion_raised_cat_cg<.
replace religion_raised_cg = 0 if religion_raised_cat_cg==1
label var religion_raised_cg "Was raised with a religion"

gen catholic_raised_cg = religion_raised_cat_cg==2 if religion_raised_cat_cg<.
label var catholic_raised_cg "Was raised as catholic"

gen prot_evang_raised_cg = inlist(religion_raised_cat_cg,3,4) if religion_raised_cat_cg<.
label var prot_evang_raised_cg "Was raised as Protestant or Evangelical"

* Current religion
gen religion_cat_cg = ap2
replace religion_cat_cg = . if inlist(religion_cat_cg,0,9,99)
label values religion_cat_cg religion_cg
label var religion_cat_cg "Current religion"

gen religion_cg = .
replace religion_cg = 1 if religion_cat_cg>1 & religion_cat_cg<.
replace religion_cg = 0 if religion_cat_cg==1
label var religion_cg "Has a religion today"

gen catholic_cg = religion_cat_cg==2 if religion_cat_cg<.
label var catholic_cg "Is catholic today"

gen prot_evang_cg = inlist(religion_cat_cg,3,4) if religion_cat_cg<.
label var prot_evang_cg "Is Protestant or Evangelical today"


* -----------------------------------------------------
* --------->  Anthropometric measures
* -----------------------------------------------------

* Weight from MAM1 replicates
gen w1 = mam1_1
replace w1 = . if w1<=0 | w1>=999

gen w2 = mam1_2
replace w2 = . if w2<=0 | w2>=999

gen w3 = mam1_3
replace w3 = . if w3<=0 | w3>=999

egen weight_cg = rowmean(w1 w2 w3)
label var weight_cg "Caregiver's weight (kg)"

* Height from MAM2 replicates
gen h1 = mam2_1
replace h1 = . if h1<=0 | h1>=999

gen h2 = mam2_2
replace h2 = . if h2<=0 | h2>=999

gen h3 = mam2_3
replace h3 = . if h3<=0 | h3>=999

egen height_cg = rowmean(h1 h2 h3)
label var height_cg "Caregiver's height (cm)"

drop w1 w2 w3 h1 h2 h3 per_fechanac_raw


* -----------------------------------------------------
* --------->  Fertility
* -----------------------------------------------------

gen lbchildren_n_cg = .
replace lbchildren_n_cg = 0 if rs1==0
replace lbchildren_n_cg = rs1_1 if rs1==1 & rs1_1<.
replace lbchildren_n_cg = . if rs1==99 | rs1_1==99
label var lbchildren_n_cg "Number of live-born children the caregiver has had"

* Harmonized coding:
* 1=Yes, 2=No, 3=Not sure (missing), and missing rs9 among male caregivers -> 0
gen pregnant_cg = .
replace pregnant_cg = 1 if rs9==1
replace pregnant_cg = 0 if rs9==2
replace pregnant_cg = 0 if missing(rs9) & male_cg==1
replace pregnant_cg = . if inlist(rs9, 0, 3, 9)
label var pregnant_cg "Mother is pregnant"

gen desired_lbchildren_n_cg = .
replace desired_lbchildren_n_cg = 0 if rs18==0
replace desired_lbchildren_n_cg = rs18_1 if rs18==1 & rs18_1<.
replace desired_lbchildren_n_cg = . if rs18==99 | rs18_1==99
label var desired_lbchildren_n_cg "Desired number of live-born children"


* -----------------------------------------------------
* --------->  Final checks and save
* -----------------------------------------------------

order id_form n_person birthdate_cg age_cg age_cg_cat male_cg spouse_in_hh ///
      educ_mother_cg educ_father_cg mom_age_firstchild_cg ///
      belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg ///
      religion_raised_cat_cg religion_raised_cg catholic_raised_cg prot_evang_raised_cg ///
      religion_cat_cg religion_cg catholic_cg prot_evang_cg ///
      height_cg weight_cg lbchildren_n_cg pregnant_cg desired_lbchildren_n_cg

sum id_form n_person birthdate_cg age_cg age_cg_cat male_cg spouse_in_hh ///
    educ_mother_cg educ_father_cg mom_age_firstchild_cg ///
    belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg ///
    religion_raised_cat_cg religion_raised_cg catholic_raised_cg prot_evang_raised_cg ///
    religion_cat_cg religion_cg catholic_cg prot_evang_cg ///
    height_cg weight_cg lbchildren_n_cg pregnant_cg desired_lbchildren_n_cg

keep id_form n_person birthdate_cg age_cg age_cg_cat male_cg spouse_in_hh ///
     educ_mother_cg educ_father_cg mom_age_firstchild_cg ///
     belief1_cg belief2_cg belief3_cg belief_and_cg belief_or_cg ///
     religion_raised_cat_cg religion_raised_cg catholic_raised_cg prot_evang_raised_cg ///
     religion_cat_cg religion_cg catholic_cg prot_evang_cg ///
     height_cg weight_cg lbchildren_n_cg pregnant_cg desired_lbchildren_n_cg


* Bring cleaned person-level socio-demographic variables for the same informant
* using the roster person identifier within form (id_form, n_person).
merge 1:1 id_form n_person using "$TEMP/c18r1_people_cleaned.dta", keep(master match) nogen

* Keep informant-native cg vars when duplicates exist
drop male_people age_people birthdate_people

* Harmonize person-derived variables to cg suffix (except HH attributes)
rename color_people color_cg
rename highschool_people highschool_cg
rename technical_people technical_cg
rename college_people college_cg
rename works_people works_cg
drop not_working_people

gen is_hhh_cg = .
replace is_hhh_cg = 1 if relation_hhh_cg == 1
replace is_hhh_cg = 0 if !missing(relation_hhh_cg) & relation_hhh_cg != 1
label var is_hhh_cg "Informant is household head"
label var college_hhh "HHH reached college-level studies (complete/incomplete)"



save "$TEMP/c18r1_informant_cleaned.dta", replace


* -----------------------------------------------------
* --------->  Mapping notes: C13 keep-list vs C18 informant
* -----------------------------------------------------
*
* Variables from C13 keep-list recreated in C18 informant:
* id_form, n_person, birthdate_cg,
* age_cg, age_cg_cat, male_cg, spouse_in_hh,
* belief1_cg, belief2_cg, belief3_cg, belief_and_cg, belief_or_cg,
* religion_raised_cat_cg, religion_raised_cg, catholic_raised_cg, prot_evang_raised_cg,
* religion_cat_cg, religion_cg, catholic_cg, prot_evang_cg,
* height_cg, weight_cg,
* lbchildren_n_cg, pregnant_cg, desired_lbchildren_n_cg.
*
* C13 keep-list variables not recreated in C18 informant (from this file alone):
* id_mother, athome_cg, educ_cg,
* income_perc_cg,
* rooms_n_hh, bedrooms_n_hh,
* crececontigo_hh, cercanias_hh,
* department_hh, montevideo_hh, strata_hh, region_hh,
* poor_hh, ech_source.
*
* Variables added from people merge in this C18 informant cleaned output:
* relation_hhh_cg, is_hhh_cg, college_hhh, color_cg,
* highschool_cg, technical_cg, college_cg,
* works_cg, tarjeta_alim_hh,
* children_4yo_n_hh, adults_4yo_n_hh, adults_15yo_n_hh, adults_18yo_n_hh,
* perc_wm_15yo_hh, perc_wm_18yo_hh, members_n_hh.
*
* C18-only informant background variables created here:
* educ_mother_cg, educ_father_cg, mom_age_firstchild_cg.
*
* Important comparability note:
* C13 beliefs use CF11i/CF11l/CF11o and C18 beliefs use PC1_9/PC1_12/PC1_16.
* The wording is directly comparable across cohorts.
*
* Mini mapping table (C13 -> C18 informant)
* Variable(s)                          | C18 source                    | Status
* -------------------------------------|-------------------------------|---------------------------
* id_form n_person                     | Informant roster ids          | Equivalent
* birthdate_cg age_cg male_cg          | Informant (per_fechanac/e27/sexo) | Equivalent
* spouse_in_hh                         | Informant (e33)               | Equivalent
* belief1_cg belief2_cg belief3_cg     | Informant (PC1_9/12/16)       | Equivalent (same wording)
* belief_and_cg belief_or_cg           | Built from beliefs            | Equivalent
* religion_*_cg catholic_* prot_evang* | Informant (AP1/AP2)           | Equivalent
* height_cg weight_cg                  | Informant MAM replicates      | Equivalent
* lbchildren_n_cg pregnant_cg desired* | Informant (RS block)          | Equivalent
* educ_mother_cg educ_father_cg        | Informant (AS4/AS3)           | Only C18
* mom_age_firstchild_cg                | Informant (AS5 age-group)     | Only C18
* relation_hhh_cg                      | Merged from people cleaned (E30) | Equivalent (same coding as C13 ECH e30; distribution differs by cohort)
* is_hhh_cg                            | Built from relation_hhh_cg        | Equivalent
* college_hhh                          | Merged from people cleaned        | Approx. equivalent (same target level; different raw modules/rules)
* color_cg                             | Merged from people cleaned    | Approx. equivalent (C18 none/NSNC set to non-color)
* highschool_cg                        | Merged from people cleaned    | Approx. equivalent (same target level; different raw modules/rules)
* technical_cg                         | Merged from people cleaned    | Approx. equivalent (same target level; different raw modules/rules)
* college_cg                           | Merged from people cleaned    | Approx. equivalent (same target level; different raw modules/rules)
*                                      |                               | C13: ECH levels + assistance/finalization/years
*                                      |                               | C18: P3_NE (max level) + fallback from P2_NE (current attendance)
*                                      |                               | C13 highschool residual correction includes e51_6 when triple-zero
* works_cg                             | Merged from people cleaned    | Approx. equivalent
* tarjeta_alim_hh                      | Merged from people cleaned (E560/E560_1/E560_2) | Approx. equivalent
* children_4yo_n_hh adults_4yo_n_hh members_n_hh | Collapsed from people roster | Equivalent concept
* adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh | Collapsed from people roster | Added HH composition controls
* id_mother athome_cg educ_cg          | Not available in C18 informant| Not recreated
* income_perc_cg                       | Not available in C18 informant| Not recreated
* rooms_n_hh bedrooms_n_hh             | Not in current C18 keep/mapping | Not recreated
* crececontigo_hh cercanias_hh        | Not available in this C18 build | Not recreated
* department_hh montevideo_hh strata_hh region_hh poor_hh ech_source | ECH-based in C13 workflow | Not recreated
