* ==============================================================================
* setup_licensing_data_1969.do
* Setup data from Occupational Licensing and the Supply of Nonprofessional Manpower (1969)
* Last updated on December 11, 2026
* ==============================================================================

* Read in the main directory data. 
import excel "$data/Secondary sources/Occupational Licensing and the Supply of Nonprofessional Manpower (1969).xlsx", first sheet("Regulations") clear
rename Occupation original_title
rename State state_name
replace original_title = subinstr(original_title, char(10), "", .) 
replace original_title = subinstr(original_title, char(34), "", .)
replace original_title=trim(proper(original_title))
replace state=trim(proper(state))
drop if original_title==""
gen regulated=1
duplicates drop
tempfile working 
save `working', replace

* Expand the list to include all states. 
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
drop if state_name=="District of Columbia"
keep original_title state_name statefip
merge 1:1 original_title state_name using `working', nogen
replace regulated=0 if regulated==.
keep original_title statefip regulated

* ==============================================================================
* Done
* ==============================================================================