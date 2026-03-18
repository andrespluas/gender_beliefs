
* -----------------------------------------------------
* Cleaning ECH 2012
* -----------------------------------------------------

* Date: Feb 12 2026

* This do-file cleans the ECH 2012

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
 
 

use "$TEMP/ech12_personas.dta"




* -----------------------------------------------------
* --------->  Demographics and socioeconomic variables
* -----------------------------------------------------

* College-level reached (complete/incomplete) using three paths:
* 1) completed level, 2) currently attends or attended, 3) approved years >0
gen byte college_cg = 0
replace college_cg = 1 if e215_1 == 1 | e218_1 == 1 | e221_1 == 1 | e224_1 == 1
replace college_cg = 1 if inlist(e215, 1, 2) | inlist(e218, 1, 2) | inlist(e221, 1, 2) | inlist(e224, 1, 2)
replace college_cg = 1 if e51_8 > 0 | e51_9 > 0 | e51_10 > 0 | e51_11 > 0

* Technical (UTU/similar) reached as max level (complete/incomplete),
* excluding college-level reached.
gen byte technical_cg = 0
replace technical_cg = 1 if college_cg == 0 & (inlist(e212, 1, 2) | e212_1 == 1 | e51_7 > 0)

* High school (media superior) reached as max level (complete/incomplete),
* excluding college and technical.
* Paths restricted to media superior evidence:
* completed level or approved years >0 in media superior (4to a 6to).
gen byte highschool_cg = 0
replace highschool_cg = 1 if college_cg == 0 & technical_cg == 0 & (e201_1 == 1 | e51_5 > 0)
replace highschool_cg = 0 if missing(highschool_cg)
* Conservative residual correction: media superior tecnologica years
replace highschool_cg = 1 if highschool_cg == 0 & technical_cg == 0 & college_cg == 0 & e51_6 > 0

label variable highschool_cg "High school max level (complete/incomplete) (from ECH)"
label variable technical_cg "Technical max level (complete/incomplete) (from ECH)"
label variable college_cg "Reached college-level studies (complete/incomplete) (from ECH)"


gen byte department_hh = dpto
label define department_en ///
    1 "Montevideo" ///
    2 "Artigas" ///
    3 "Canelones" ///
    4 "Cerro Largo" ///
    5 "Colonia" ///
    6 "Durazno" ///
    7 "Flores" ///
    8 "Florida" ///
    9 "Lavalleja" ///
    10 "Maldonado" ///
    11 "Paysandu" ///
    12 "Rio Negro" ///
    13 "Rivera" ///
    14 "Rocha" ///
    15 "Salto" ///
    16 "San Jose" ///
    17 "Soriano" ///
    18 "Tacuarembo" ///
    19 "Treinta y Tres", replace
label values department_hh department_en
label variable department_hh "Department (from ECH)"

gen byte montevideo_hh = (dpto == 1) if !missing(dpto)
replace montevideo_hh = 0 if missing(montevideo_hh)
label variable montevideo_hh "Lives in Montevideo (from ECH)"

gen byte strata_hh = estratogeo
label define strata_en ///
    1 "Montevideo Low" ///
    2 "Montevideo Lower-Middle" ///
    3 "Montevideo Middle" ///
    4 "Montevideo Upper-Middle" ///
    5 "Montevideo High" ///
    6 "Metropolitan Area" ///
    7 "North" ///
    8 "East Coast" ///
    9 "North Littoral" ///
    10 "South Littoral" ///
    11 "North Central" ///
    12 "South Central", replace
label values strata_hh strata_en
label variable strata_hh "Strata (from ECH)"

gen byte region_hh = region_3
label define region_en ///
    1 "Montevideo" ///
    2 "Interior 5000+" ///
    3 "Interior < 5000 and rural", replace
label values region_hh region_en
label variable region_hh "Region (from ECH)"

gen byte male_ech = (e26 == 1) if !missing(e26)
replace male_ech = 0 if missing(male_ech)
label variable male_ech "Male (from ECH)"

gen age_ech = e27
label variable age_ech "Age (years) (from ECH)"

gen byte color_ech = .
replace color_ech = 1 if e29_1 == 1 | e29_2 == 1 | e29_4 == 1 | e29_5 == 1
replace color_ech = 0 if e29_3 == 1 & e29_1 == 2 & e29_2 == 2 & e29_4 == 2 & e29_5 == 2
label variable color_ech "Person of color (from ECH multiple race responses)"

gen byte spouse_in_hh = (e33 == 1) if !missing(e33)
replace spouse_in_hh = 0 if missing(spouse_in_hh)
label variable spouse_in_hh "Lives with spouse/partner in household (from ECH)"

gen byte relation_hhh_ech = e30
label variable relation_hhh_ech "Relation with household head (from ECH)"

* HHH college-level reached (complete/incomplete) at household level
gen __college_hhh_aux = college_cg if relation_hhh_ech == 1
bys numero: egen college_hhh = max(__college_hhh_aux)
gen __hhh_flag = relation_hhh_ech == 1 if relation_hhh_ech < .
bys numero: egen __has_hhh = max(__hhh_flag)
replace college_hhh = . if __has_hhh != 1
drop __college_hhh_aux __hhh_flag __has_hhh
label variable college_hhh "HHH reached college-level studies (complete/incomplete) (from ECH)"

gen byte poor_hh = (pobre06 == 1) if !missing(pobre06)
replace poor_hh = 0 if missing(poor_hh)
label variable poor_hh "Poor (from ECH)"

gen byte unemp_cg = inlist(pobpcoac, 3, 4, 5) if !missing(pobpcoac)
replace unemp_cg = 0 if missing(unemp_cg)
label variable unemp_cg "Unemployed (from ECH)"

gen byte underemp_cg = (subempleo == 1) if !missing(subempleo)
replace underemp_cg = 0 if missing(underemp_cg)
label variable underemp_cg "Underemployed (from ECH)"


* -----------------------------------------------------
* --------->  Save cleaned output
* -----------------------------------------------------

rename numero id_ech
rename nper n_person

keep id_ech n_person highschool_cg technical_cg college_cg college_hhh department_hh montevideo_hh strata_hh region_hh male_ech age_ech ///
    color_ech spouse_in_hh relation_hhh_ech poor_hh unemp_cg underemp_cg

save "$TEMP/ech12_personas_cleaned.dta", replace
