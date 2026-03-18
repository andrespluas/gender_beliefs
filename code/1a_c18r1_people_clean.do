* -----------------------------------------------------
* Cleaning C18 Round 1 (people)
* -----------------------------------------------------

* Date: Feb 18 2026

* This do-file cleans the Cohort 18 people dataset, Round 1
* keeping comparability with the final keep-list from c13r1 informant clean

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


use "$TEMP/c18r1_people.dta", clear


* -----------------------------------------------------
* --------->  Build HH counts from people roster
* -----------------------------------------------------

gen age_valid = e27 if e27 < . & !inlist(e27, 98, 99)
gen child_u4_hh = age_valid < 4 if age_valid < .
gen adult_ge4_hh = age_valid >= 4 if age_valid < .
gen adult_ge15_hh = age_valid >= 15 if age_valid < .
gen adult_ge18_hh = age_valid >= 18 if age_valid < .
gen woman_ge15_hh = per_sexo == 2 & age_valid >= 15 if age_valid < . & per_sexo < .
gen woman_ge18_hh = per_sexo == 2 & age_valid >= 18 if age_valid < . & per_sexo < .

collapse (sum) children_4yo_n_hh=child_u4_hh adults_4yo_n_hh=adult_ge4_hh adults_15yo_n_hh=adult_ge15_hh adults_18yo_n_hh=adult_ge18_hh women_15yo_n_hh=woman_ge15_hh women_18yo_n_hh=woman_ge18_hh ///
         (count) members_n_hh=pernro, by(formulario)

gen perc_wm_15yo_hh = .
replace perc_wm_15yo_hh = women_15yo_n_hh / adults_15yo_n_hh if adults_15yo_n_hh > 0
gen perc_wm_18yo_hh = .
replace perc_wm_18yo_hh = women_18yo_n_hh / adults_18yo_n_hh if adults_18yo_n_hh > 0
drop women_15yo_n_hh women_18yo_n_hh

tempfile hh_counts
save `hh_counts'


* -----------------------------------------------------
* --------->  Re-open people (person level)
* -----------------------------------------------------

use "$TEMP/c18r1_people.dta", clear

gen id_form = formulario
label var id_form "ID form"

rename pernro n_person
label var n_person "Person # in the grilla"

* Merge HH counts
merge m:1 formulario using `hh_counts', keep(master match) nogen
drop formulario
label var children_4yo_n_hh "Number of children <4 in HH (from ENDIS people)"
label var adults_4yo_n_hh "Number of persons >=4 in HH (from ENDIS people)"
label var adults_15yo_n_hh "Number of persons >=15 in HH (from ENDIS people)"
label var adults_18yo_n_hh "Number of persons >=18 in HH (from ENDIS people)"
label var perc_wm_15yo_hh "Share of women among persons >=15 in HH (from ENDIS people)"
label var perc_wm_18yo_hh "Share of women among persons >=18 in HH (from ENDIS people)"
label var members_n_hh "Number of members in HH (from ENDIS people)"


* -----------------------------------------------------
* --------->  Informant attributes from people base
* -----------------------------------------------------

* Sex and age
gen male_people = per_sexo == 1 if per_sexo < .
label var male_people "Male (from ENDIS people)"

gen age_people = e27
replace age_people = . if age_people < 15 & age_people != .
replace age_people = . if inlist(age_people, 98, 99)
label var age_people "Age (from ENDIS people)"

* Birthdate
gen str40 b_clean = ustrregexra(per_fechanac, "[[:Pd:]]", "/")
replace b_clean = subinstr(b_clean, "Set", "Sep", .)
replace b_clean = subinstr(b_clean, "SET", "Sep", .)
replace b_clean = subinstr(b_clean, "Ene", "Jan", .)
replace b_clean = subinstr(b_clean, "Abr", "Apr", .)
replace b_clean = subinstr(b_clean, "Ago", "Aug", .)
replace b_clean = subinstr(b_clean, "Dic", "Dec", .)

gen birthdate_people = date(b_clean, "DMY")
replace birthdate_people = date(b_clean, "YMD") if missing(birthdate_people)
replace birthdate_people = . if birthdate_people < td(01jan1940) | birthdate_people > td(31dec2018)
format birthdate_people %td
label var birthdate_people "Birthdate (from ENDIS people)"

* Relation with household head
gen relation_hhh_cg = e30
replace relation_hhh_cg = . if relation_hhh_cg == 99
label var relation_hhh_cg "Caregiver relation with HHH (from people)"

* Ethno-racial self-identification
gen p1_black = p1_ne_1 == 1 if p1_ne_1 < .
gen p1_asian = p1_ne_2 == 1 if p1_ne_2 < .
gen p1_white = p1_ne_3 == 1 if p1_ne_3 < .
gen p1_indig = p1_ne_4 == 1 if p1_ne_4 < .
gen p1_none = p1_ne_5 == 1 if p1_ne_5 < .
gen p1_nsnc = p1_ne_9 == 1 if p1_ne_9 < .
replace p1_black = 0 if missing(p1_black)
replace p1_asian = 0 if missing(p1_asian)
replace p1_white = 0 if missing(p1_white)
replace p1_indig = 0 if missing(p1_indig)
replace p1_none = 0 if missing(p1_none)
replace p1_nsnc = 0 if missing(p1_nsnc)
egen race_yes_n = rowtotal(p1_black p1_asian p1_white p1_indig p1_none p1_nsnc)

gen color_people = .
replace color_people = 1 if race_yes_n > 0 & (p1_black == 1 | p1_asian == 1 | p1_indig == 1)
replace color_people = 0 if race_yes_n > 0 & missing(color_people)
label var color_people "Color vs non-color (1=color; 0=non-color, including 'none' and NS/NC)"

* Education dummies in hierarchical order (max level):
* college -> technical -> high school

* 1) College level (tertiary incomplete/complete from P3_NE=5/6)
gen college_people = inlist(p3_ne, 5, 6) if p3_ne < . & !inlist(p3_ne, 0, 9, 99)
* Fallback from current attendance (P2_NE=6/7)
replace college_people = 1 if missing(college_people) & inlist(p2_ne, 6, 7)
replace college_people = 0 if missing(college_people) & inlist(p2_ne, 1, 2, 3, 4, 5)
label var college_people "Reached college-level studies (complete/incomplete) (from ENDIS people)"

* 2) Technical level (P3_NE=4), only if not college
gen technical_people = .
replace technical_people = (p3_ne == 4) if p3_ne < . & !inlist(p3_ne, 0, 9, 99) & college_people != 1
* Fallback from current attendance (P2_NE=5)
replace technical_people = 1 if missing(technical_people) & college_people != 1 & p2_ne == 5
replace technical_people = 0 if missing(technical_people) & college_people != 1 & inlist(p2_ne, 1, 2, 3, 4, 6, 7)
replace technical_people = 0 if college_people == 1
label var technical_people "Technical education max level (complete/incomplete) (from ENDIS people)"

* 3) High school level (P3_NE=3), only if not college/technical
gen highschool_people = .
replace highschool_people = (p3_ne == 3) if p3_ne < . & !inlist(p3_ne, 0, 9, 99) & college_people != 1 & technical_people != 1
* Fallback from current attendance (P2_NE=3/4)
replace highschool_people = 1 if missing(highschool_people) & college_people != 1 & technical_people != 1 & inlist(p2_ne, 3, 4)
replace highschool_people = 0 if missing(highschool_people) & college_people != 1 & technical_people != 1 & inlist(p2_ne, 1, 2)
replace highschool_people = 0 if college_people == 1 | technical_people == 1
label var highschool_people "High school max level (complete/incomplete) (from ENDIS people)"

* HHH college-level reached (complete/incomplete) at household level
gen __college_hhh_aux = college_people if relation_hhh_cg == 1
bys id_form: egen college_hhh = max(__college_hhh_aux)
gen __hhh_flag = relation_hhh_cg == 1 if relation_hhh_cg < .
bys id_form: egen __has_hhh = max(__hhh_flag)
replace college_hhh = . if __has_hhh != 1
drop __college_hhh_aux __hhh_flag __has_hhh
label var college_hhh "HHH reached college-level studies (complete/incomplete) (from ENDIS people)"

* HH receives food card (MIDES/INDA) - aligned with C13 concept
gen tarjeta_alim_hh = .
replace tarjeta_alim_hh = 1 if inlist(e560_1, 1) | inlist(e560_2, 1)
replace tarjeta_alim_hh = 0 if e560 == 2
replace tarjeta_alim_hh = 0 if e560 == 1 & inlist(e560_1, 2, 0) & inlist(e560_2, 2, 0)
label var tarjeta_alim_hh "Is or has been beneficiary of Tarjeta Alimentaria"

* Labor (basic)
gen works_people = .
replace works_people = 1 if inlist(f66, 1) | inlist(f67, 1) | inlist(f68, 1)
replace works_people = 0 if inlist(f66, 2) & inlist(f67, 2) & inlist(f68, 2)
label var works_people "Works (from ENDIS people)"

gen not_working_people = 1 - works_people if works_people < .
label var not_working_people "Not working (from ENDIS people)"


* -----------------------------------------------------
* --------->  Final order and save
* -----------------------------------------------------

order id_form n_person ///
      male_people age_people birthdate_people relation_hhh_cg college_hhh color_people ///
      highschool_people technical_people college_people ///
      works_people not_working_people ///
      children_4yo_n_hh adults_4yo_n_hh adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh members_n_hh tarjeta_alim_hh

keep id_form n_person ///
     male_people age_people birthdate_people relation_hhh_cg college_hhh color_people ///
     highschool_people technical_people college_people ///
     works_people not_working_people ///
     children_4yo_n_hh adults_4yo_n_hh adults_15yo_n_hh adults_18yo_n_hh perc_wm_15yo_hh perc_wm_18yo_hh members_n_hh tarjeta_alim_hh

save "$TEMP/c18r1_people_cleaned.dta", replace
