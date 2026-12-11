* ==============================================================================
* setup_licensing_data_1967.do
* Setup data from State Licensing of Health Occupations (1967)
* Last updated on December 11, 2026
* ==============================================================================

* Read in the directory data. 
import excel using "$data/Secondary sources/State Licensing of Health Occupations (1967).xlsx", sheet("Regulations") first clear
rename DirectoryTitle original_title
rename State state_name
rename FirstEnactment enactment
rename NatureofPresent type
drop Chapter
tempfile a
save `a', replace

* Expand the list to include unregulated states. 
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
merge 1:1 state_name original_title using `a', nogen
keep statefip original_title enactment type
gen regulated=(type!="")

* Clean enactment date of regulation. 
replace enactment="-1" if enactment==""
replace enactment="0" if enactment=="..."
destring enactment, replace
rename enactment date
label define date -1 "Unregulated" 0 "Unknown"
label values date date
label variable date "Initial regulation date"
keep original_title statefip date regulated
assert date!=.

* ==============================================================================
* Done
* ==============================================================================