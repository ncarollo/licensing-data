* ==============================================================================
* setup_licensing_data_1937.do
* Setup data from Professional and Occupational Restrictions (1939)
* Last updated on December 11, 2026
* ==============================================================================

* Read in and reshape the main directory data. 
import excel using "$data/Secondary sources/Professional and Occupational Restrictions (1939).xlsx", sheet("Regulations") clear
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
gen regulated=(temp!="")

* Clean enactment date of regulation. 
replace temp="0" if temp=="+"
replace temp="-1" if temp==""
destring temp, replace
rename temp date
label define date -1 "Unregulated" 0 "Unknown"
label values date date
label variable date "Initial regulation date"
keep statefip original_title date regulated
assert date!=.

* ==============================================================================
* Done
* ==============================================================================