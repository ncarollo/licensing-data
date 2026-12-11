* ==============================================================================
* setup_licensing_data_1994.do
* Setup data from The Directory of Professional and Occupational Regulation (1994)
* Last updated on December 11, 2026
* ==============================================================================

* Read in and store the original directory data. 
import excel "$data/Secondary sources/The Directory of Professional and Occupational Regulation (1994).xlsx", sheet("Regulations") clear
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
merge m:1 state_name using "$data/Crosswalks/states.dta", nogen keep(matched)
label variable statefip "State FIPS code"
gen regulated=(inlist(temp, "", "*")==0)
keep statefip original_title regulated

* ==============================================================================
* Done
* ==============================================================================