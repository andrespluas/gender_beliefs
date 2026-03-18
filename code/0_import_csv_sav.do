
* -----------------------------------------------------
* Importing data (csv to dta)
* -----------------------------------------------------

* Date: Sept 18 2025

* This do-file transforms csv files into dta files

cls
clear all
set more off


* -----------------------------------------------------
* --------->  Create Paths 
* -----------------------------------------------------

 
if "`c(username)'" == "andrespluas"{
*global PATH "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs"
global RAW "/Users/andrespluas/Library/CloudStorage/Dropbox/gender beliefs/data raw/"
global TEMP "/Users/andrespluas/Library/CloudStorage/Dropbox/potent discounts/data processed/"
 }


 * Andres Office PC
 if "`c(username)'" == "andres.pluas"{
global PATH "C:\Users\andres.pluas\Dropbox\gender beliefs"
global RAW "$PATH\data raw"
global TEMP "$PATH\data processed"
global OUT "$PATH\output"
}
 
 
 
 
* -----------------------------------------------------
* --------->  ENDIS Cohort 2013
* -----------------------------------------------------


* Cohort 2013 Round 1
import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-1-datos-y-metadatos\Cohorte 2013 Ronda 1 - Base Informante - DATOS.csv", clear
save "$TEMP/c13r1_informant.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-1-datos-y-metadatos\Cohorte 2013 Ronda 1 - Base Niños - DATOS.csv", clear
save "$TEMP/c13r1_child.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-1-datos-y-metadatos\Cohorte 2013 Ronda 1 - Base Test ASQ-3 - DATOS.csv", clear
save "$TEMP/c13r1_test_asq3.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-1-datos-y-metadatos\Cohorte 2013 Ronda 1 - Base test ASQ-SE - DATOS.csv", clear
save "$TEMP/c13r1_test_asqse.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-1-datos-y-metadatos\Cohorte 2013 Ronda 1 - Base Test CBCL - DATOS.csv", clear
save "$TEMP/c13r1_test_cbcl.dta", replace



* Cohort 2013 Round 2
import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base informante - Ronda 2.csv", clear
save "$TEMP/c13r2_informant.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base niños - Ronda 2.csv", clear
save "$TEMP/c13r2_child.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base personas - Ronda 2.csv", clear
save "$TEMP/c13r2_people.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base test ASQ-3 - Ronda 2.csv", clear
save "$TEMP/c13r2_test_asq3.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base test ASQ-SE - Ronda 2.csv", clear
save "$TEMP/c13r2_test_asqse.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base test CBCL - Ronda 2.csv", clear
save "$TEMP/c13r2_test_cbcl.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-2-datos-y-metadatos\Datos - Base test HOME - Ronda 2.csv", clear
save "$TEMP/c13r2_test_home.dta", replace



* Cohort 2013 Round 3
import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-3-datos-y-metadatos\Datos - Base informante - Ronda 3.csv", clear
save "$TEMP/c13r3_informant.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-3-datos-y-metadatos\Datos - Base Niños - Ronda 3.csv", clear
save "$TEMP/c13r3_child.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-3-datos-y-metadatos\Datos - Base Personas - Ronda 3.csv", clear
save "$TEMP/c13r3_people.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-3-datos-y-metadatos\Datos - Base Test CBCL - Ronda 3.csv", clear
save "$TEMP/c13r3_test_cbcl.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-3-datos-y-metadatos\Datos - Base Test Examiner - Ronda 3.csv", clear
save "$TEMP/c13r3_test_examiner.dta", replace

import delimited "$RAW\ENDIS 2013 cohort\cohorte-2013-ronda-3-datos-y-metadatos\Datos - Base Test WISC V - Ronda 3.csv", clear
save "$TEMP/c13r3_test_wiscv.dta", replace




* -----------------------------------------------------
* --------->  ENDIS Cohort 2018
* -----------------------------------------------------

* Cohort 2018 Round 1
import delimited "$RAW\ENDIS 2018 cohort\cohorte-2018-ronda-1-datos-y-metadatos\Datos - Base Informante - Ronda 1.csv", clear
save "$TEMP/c18r1_informant.dta", replace

import delimited "$RAW\ENDIS 2018 cohort\cohorte-2018-ronda-1-datos-y-metadatos\Datos - Base Niños - Ronda 1.csv", clear
save "$TEMP/c18r1_child.dta", replace

import delimited "$RAW\ENDIS 2018 cohort\cohorte-2018-ronda-1-datos-y-metadatos\Datos - Base Personas - Ronda 1.csv", clear
save "$TEMP/c18r1_people.dta", replace




* -----------------------------------------------------
* --------->  ENDIS Cohort 2023
* -----------------------------------------------------

* Cohort 2023 Round 1
import delimited "$RAW\ENDIS 2023 cohort\datos-y-metadatos-endis-2023\Datos - Base Informante -Ronda 1 2023.csv", clear
save "$TEMP/c123r1_informant.dta", replace

import delimited "$RAW\ENDIS 2023 cohort\datos-y-metadatos-endis-2023\Datos - Base Niños -Ronda 1 2023.csv", clear
save "$TEMP/c23r1_child.dta", replace

import delimited "$RAW\ENDIS 2023 cohort\datos-y-metadatos-endis-2023\Datos - Base Personas - Ronda 1 2023.csv", clear
save "$TEMP/c23r1_people.dta", replace




* -----------------------------------------------------
* --------->  ECH 2012 and 2013: sav to dta 
* -----------------------------------------------------

import spss "$RAW/ECH 2013/2013_SAV/P_2013_Terceros.sav", clear
save "$TEMP/ech13_personas.dta", replace

 
 import spss "$RAW/ECH 2012/2012_SAV/P_2012_Terceros.sav", clear
save "$TEMP/ech12_personas.dta", replace



