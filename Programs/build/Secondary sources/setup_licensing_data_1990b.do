* ==============================================================================
* setup_licensing_data_1990b.do
* Setup data from Occupational and Professional Regulation in the States (1990)
* Last updated on December 11, 2026
* ==============================================================================

* Read in and store the original directory data. 
import excel using "$data/Secondary sources/Occupational and Professional Regulation in the States (1990).xlsx", sheet("Regulations") clear
tempfile a
save `a', replace

* Reshape to state-occupation list. 
foreach var of varlist _all { 
	if "`var'"!="A" {
	
		* Paste occupation title down columns. 
		use `a', clear
		keep A `var'
		gen state=`var' if _n==1
		replace state=state[_n-1] if state==""
		replace state=upper(trim(state))
		drop if _n==1
		
		* Store the regulation type. 		
		rename A original_title
		replace original_title=trim(proper(original_title))
		rename `var' temp
		replace temp=subinstr(temp, " ", "",.)
			
		* Stack occupations.
		if ("`var'"=="B") tempfile working
		if ("`var'"!="B") append using `working'
		save `working', replace
		
	}
}

* Expand the list to include all states. 
keep original_title
duplicates drop 
cross using "$data/Crosswalks/states.dta"
keep original_title state statefip
merge 1:1 original_title state using `working', nogen
gen regulated=(temp!="")
keep original_title regulated statefip

* ==============================================================================
* Done
* ==============================================================================