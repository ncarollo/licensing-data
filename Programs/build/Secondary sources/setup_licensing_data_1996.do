* ==============================================================================
* setup_licensing_data_1996.do
* Setup data from Professional and Occupational Licensing Directory (1996)
* Last updated on December 11, 2026
* ==============================================================================

* Read in the main directory data. 
import excel "$data/Secondary sources/Professional and Occupational Licensing Directory (1996).xlsx", sheet("Regulations") first clear
rename DirectoryTitle original_title
rename State state_name
rename Type temp
drop OccupationCategory ID
drop if original_title==""

* Clean up strings. 
replace state_name=trim(state_name)
replace original_title=trim(proper(original_title))
replace temp=trim(proper(temp))
replace temp="L" if temp==""
tempfile working
save `working', replace

* Expand list to include non-regulated states.
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
merge 1:m original_title state_name using `working', nogen
replace statefip=0 if state_name=="Federal"
label define statefip 0 "Federal", add
gen regulated=(temp!="")
keep original_title statefip regulated

* ==============================================================================
* Done
* ==============================================================================