* ==============================================================================
* setup_licensing_data_1952.do
* Setup data from Occupational Licensing Legislation in the States (1952)
* Last updated on December 11, 2026
* ==============================================================================

* Read in and reshape the main directory data. 
import excel using "$data/Secondary sources/Occupational Licensing Legislation in the States (1952).xlsx", sheet("Regulations") clear
drop if A=="Total"
tempfile a
save `a', replace

* Reshape to state-occupation list. 
foreach var of varlist _all { 
	if "`var'"!="A" {
	
		* Paste occupation title down columns. 
		use `a', clear
		keep A `var'
		gen original_title=`var' if _n==1
		replace original_title=original_title[_n-1] if original_title==""
		replace original_title=proper(trim(original_title))
		drop if original_title=="Total"
		drop if _n==1
		
		* Store the regulation type. 		
		rename A state_name
		rename `var' temp
		replace temp=subinstr(temp, " ", "",.)
		replace temp="" if temp=="…"
			
		* Stack occupations.
		if ("`var'"=="B") tempfile working
		if ("`var'"!="B") append using `working'
		save `working', replace		
		
	}
}

* Map state names to FIPS codes. 
merge m:1 state_name using "$data/Crosswalks/states.dta", nogen keep(master matched)
label variable statefip "State FIPS code"
keep statefip original_title temp
tempfile working
save `working', replace

* Read in the supplemental directory data. 
import excel using "$data/Secondary sources/Occupational Licensing Legislation in the States (1952).xlsx", sheet("Supplement") first clear
rename OccupationTitle original_title
rename State state_name
gen temp="*"
tempfile a
save `a', replace

* Expand the supplemental list to include all states. 
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
drop if inlist(state, "AK", "HI", "DC")
keep state_name statefip original_title
merge 1:1 state_name original_title using `a', nogen
keep statefip original_title temp
append using `working'
gen regulated=(temp!="")

* Clean enactment date of regulation. 
replace temp="0" if temp=="*"
replace temp="-1" if temp==""
destring temp, replace
rename temp date
label define date -1 "Unregulated" 0 "Unknown"
label values date date
label variable date "Initial regulation date"
keep original_title statefip date regulated
assert date!=.

* ==============================================================================
* Done
* ==============================================================================