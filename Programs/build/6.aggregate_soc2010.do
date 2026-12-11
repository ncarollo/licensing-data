* ==============================================================================
* aggregate_regulations_soc2010.do
* Aggregate policy variables to SOC 2010 codes
* Last updated on December 11, 2026
* ==============================================================================

/* This code aggregates a set of binary regulation indicators to SOC 2010 codes.
Doing so requires assumptions on the weights allocated to sub-occupations. These 
are assumed to be proportional to the number of job titles listed in the 2010
Census Classified Index of Occupations. To prevent double counting, regulation
coverage must be de-duplicated prior to aggregation. */

local start 2000
local end   2019

* ------------------------------------------------------------------------------
* Load the state-occupation panel and define regulation indicators
* ------------------------------------------------------------------------------

use "$data/Build/state_regulation_panel.dta", clear

* Main policy indicators (state/federal). 
gen licensed   = (regulation == 4 & inlist(agency, 2, 3, 4))
gen certified  = (regulation == 3 & inlist(agency, 2, 3, 4))
gen registered = (regulation == 2 & inlist(agency, 2, 3, 4))

* Any other regulation.
egen temp = rowmax(licensed certified registered)
gen other = (regulated == 1 & temp == 0)
drop temp

* Save indicators.
keep occupation code statefip year regulated licensed certified registered other
local policy_vars regulated licensed certified registered other 
tempfile policies
save `policies', replace

* ------------------------------------------------------------------------------
* Compute coverage shares by SOC code
* ------------------------------------------------------------------------------

* Get count of Census Index titles by SOC 2010 code. 
import excel "$data/Crosswalks/Census Classified Index of Occupations and Industries (2010).xlsx", first clear
contract SOC2010Code, freq(titles)
rename SOC2010Code soc2010 
destring soc2010, ignore("-") replace 
tempfile census_index
save `census_index', replace

* Get historical regulation crosswalk.
use "$data/Build/crosswalk_soc2010.dta", clear
contract code occupation level soc2010
merge m:1 soc2010 using `census_index', nogen keep(master matched) assert(3 2)
egen total = count(occupation), by(soc2010 level)
assert total <= titles if level == 3

* Compute coverage shares by SOC 2010 code. 
gen weight = .
replace weight = 1        if level == 1
replace weight = 1/total  if level == 2
replace weight = 1/titles if level == 3
assert !missing(weight)

* Save weights.
keep occupation code soc2010 level weight
duplicates drop
tempfile weights
save `weights', replace

* ------------------------------------------------------------------------------
* De-duplicate overlapping coverage at the six-digit level
* ------------------------------------------------------------------------------

* Read in state licensing panel. 
use if inrange(year, `start', `end') using `policies', clear
joinby occupation code using `weights', unmatched(master)
assert _merge == 3
drop _merge

* Define codes for aggregated groups.
gen level1 = substr(code, 1, 4) + "000.00"
gen level2 = substr(code, 1, 6) + "0.00"
gen level3 = substr(code, 1, 7) + ".00"
gen level4 = substr(code, 1, 9) + "00"

* Deduplicate overlapping regulations to prevent double-counting.
foreach xx of varlist `policy_vars' {

  forvalues i = 1/4 {
    
    * Turn lower level "off" if higher level is "on".
    gen temp1 = `xx' if code == level`i' 
    egen temp2 = max(temp1), by(level`i' statefip year)
    replace `xx' = 0 if temp2 == 1 & code != level`i'
    drop temp*

  }

  forvalues i = 1/2 {

    * Codes that are not nested might still map to the same soc2010.
    gen temp1 = `xx' if level == `i'
    egen temp2 = max(temp1), by(soc2010 statefip)
    replace `xx' = 0 if temp2 == 1 & level > `i'
    drop temp*

  }
}

* Aggregate policy variables to soc2010 codes. 
gcollapse (sum) `policy_vars' [pweight = weight], by(soc2010 statefip year) fast
format `policy_vars' %9.2fc

* Check for double-counting.
foreach xx of varlist `policy_vars' {
 assert inrange(round(`xx', 0.01), 0, 1)
}

* Clean up.
order soc2010 statefip year
sort  soc2010 statefip year
compress

* ==============================================================================
* Done
* ==============================================================================