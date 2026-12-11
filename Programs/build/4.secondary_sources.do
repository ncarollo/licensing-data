* ==============================================================================
* secondary_sources.do
* Build data from secondary sources
* Last updated on December 11, 2026
* ==============================================================================

* Get a list of code to process the secondary sources.
import excel "$data//Historical Regulation File Layout.xlsx", sheet("Publications") first clear
levelsof Year, local(file_list)
tempfile working
save `working', replace

foreach file in `file_list' {

  * Run setup code.
  do "$programs/build/Secondary sources/setup_licensing_data_`file'.do"
  gen Year = "`file'"
  if ("`file'"=="1937") tempfile a
  if ("`file'"!="1937") append using `a'
  qui save `a', replace

}

* Merge with file names and clean up. 
merge m:1 Year using `working', nogen assert(3)
replace original_title = stritrim(trim(lower(original_title)))
destring Year, ignore("a" "b") gen(year)
replace date = 0 if missing(date)
keep FileName ShortCitation original_title statefip year regulated date
tempfile working
save `working', replace

* ------------------------------------------------------------------------------
* Apply federal policies to all states 
* ------------------------------------------------------------------------------

* Get any federal policies that appear in the directories.
use if statefip==0 using `working', clear
egen temp=max(regulated), by(original_title year)
drop if temp==0
drop temp statefip
gen federal=1

* Expand federal regulations to cover all states.
cross using "$data/Crosswalks/states.dta"
drop state_name state region division
append using `working'
label var statefip "State FIPS code"
drop if statefip==0

* Clean up indicator for federal policies. 
replace federal=0 if federal==.
label define federal 0 "No" 1 "Yes"
label var federal "Federal requirement"
label values federal federal
duplicates drop
tempfile working
save `working', replace

* ------------------------------------------------------------------------------
* Merge with job title crosswalk
* ------------------------------------------------------------------------------

* Get a list of files for the secondary sources.
import excel "$data/Historical Regulation File Layout.xlsx", sheet("Publications") first clear
levelsof FileName, local(file_list)

* Read in the raw data and stack files. 
foreach file in `file_list' {

  import excel "$data/Secondary sources/`file'.xlsx", sheet("Crosswalk") first clear
  gen FileName = "`file'"
  if ("`file'"=="Book of the States (1982)") tempfile a
  if ("`file'"!="Book of the States (1982)") append using `a'
  qui save `a', replace

}

* Clean up variables.
rename JobTitle original_title
rename OccupationTitle occupation
rename Code code
duplicates drop
compress 

* Set aside. 
order FileName code occupation original_title
sort FileName code
tempfile crosswalk
save `crosswalk', replace

* Confirm that all occupations appear on crosswalk. 
merge m:1 occupation code using "$data/Build/occupation_metadata.dta", keep(master matched)
drop if substr(code, 1, 7)=="99-9999"
assert _merge==3

* ------------------------------------------------------------------------------
* Flag confirmed inaccuracies
* ------------------------------------------------------------------------------

* Get a list of files for the secondary sources.
import excel "$data/Historical Regulation File Layout.xlsx", sheet("Publications") first clear
levelsof FileName, local(file_list)

* Read in the raw data and stack files. 
foreach file in `file_list' {
  
  import excel "$data/Secondary sources/`file'.xlsx", sheet("Errata") first clear
  gen FileName = "`file'"
  if ("`file'"=="Book of the States (1982)") tempfile a
  if ("`file'"!="Book of the States (1982)") append using `a'
  qui save `a', replace

}

* Clean up variables.
rename Code code
rename OccupationTitle occupation
rename State state_name
drop if missing(code)
duplicates drop
compress

* Set aside.
gen reconciled = 1
merge m:1 state_name using "$data/Crosswalks/states.dta", nogen keep(master matched) keepusing(statefip) assert(3)
keep FileName code occupation statefip reconciled
sort FileName code statefip
tempfile errata
save `errata', replace

* Confirm that all occupations appear on crosswalk. 
merge m:1 occupation code using "$data/Build/occupation_metadata.dta", keep(master matched)
drop if substr(code, 1, 7)=="99-9999"
assert _merge==3

* ------------------------------------------------------------------------------
* Assemble data and save
* ------------------------------------------------------------------------------

* Merge in crosswalk and errata files. 
use `working', clear
joinby FileName original_title using `crosswalk', unmatched(master)
merge m:1 FileName occupation code statefip using `errata', nogen keep(master matched) assert(1 3)
rename ShortCitation data_source
assert _merge==3
drop _merge

* Format regulated indicator. 
label define regulated 0 "No" 1 "Yes"
label values regulated regulated

* Format data flag. 
replace reconciled = 0 if missing(reconciled)
label define reconciled 0 "No" 1 "Yes"
label values reconciled reconciled

* Variable labels.
label var code           "Occupation code"
label var occupation     "Occupation title"
label var original_title "Original occupation title"
label var data_source    "Data source"
label var year           "Reference year"
label var regulated      "Any occupational regulation"
label var federal        "Federal requirement"
label var date           "Enactment date"
label var reconciled     "Reconciled discrepancy in publication"
compress 

* Clean up and save.
format original_title %50s
keep data_source code occupation original_title statefip year regulated federal date reconciled
order data_source code occupation original_title statefip year regulated federal date reconciled
sort year code original_title statefip 
save "$data/Build/secondary_sources.dta", replace

* ==============================================================================
* Done
* ============================================================================== 