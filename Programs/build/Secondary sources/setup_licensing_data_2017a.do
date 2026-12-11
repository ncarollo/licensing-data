* ==============================================================================
* setup_licensing_data_2017a.do
* Setup data from the Institute for Justice (2017)
* Last updated on December 11, 2026
* ==============================================================================

* Read in the main directory data. 
import excel using "$data/Secondary sources/Institute for Justice (2017).xlsx", first clear
rename JobTitle original_title
rename State state_name
replace state_name = "District of Columbia" if state_name=="D C"
tempfile working
save `working', replace

* Expand the list to include all states. 
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
keep original_title state_name statefip
merge 1:m original_title state_name using `working', keep(master matched)
gen regulated=(_merge==3)
drop _merge state_name

* ==============================================================================
* Done
* ==============================================================================