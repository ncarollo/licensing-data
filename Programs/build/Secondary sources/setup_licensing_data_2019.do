* ==============================================================================
* setup_licensing_data_2019.do
* Setup data from the CareerOneStop License Finder (2017)
* Last updated on December 11, 2026
* ==============================================================================

* Get the CareerOneStop licensing database. 
import excel "$data/Secondary sources/CareerOneStop License Finder (2019).xlsx", first clear
rename State state_name
rename JobTitle original_title
gen regulated=1
duplicates drop
tempfile working 
save `working', replace

* Expand list to include non-regulated states.
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
merge 1:m original_title state_name using `working', nogen
keep original_title statefip regulated
replace regulated=0 if regulated==.
label define statefip 0 "Federal", add
drop if statefip>56

* ==============================================================================
* Done
* ==============================================================================