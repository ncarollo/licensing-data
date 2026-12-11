* ==============================================================================
* setup_licensing_data_2017b.do
* Setup data from the National Conference of State Legislatures (2017)
* Last updated on December 11, 2026
* ==============================================================================

* Read in and store the original directory data. 
import excel "$data/Secondary sources/National Conference of State Legislatures (2017).xlsx", sheet("Regulations") first clear
keep JobName State LicensedRegisteredorCertif
rename JobName original_title
rename State state_name

* Map state names to FIPS codes. 
merge m:1 state_name using "$data/Crosswalks/states.dta", nogen keep(matched)
gen regulated=(LicensedRegisteredorCertifie=="Licensed")
label variable statefip "State FIPS code"
keep statefip original_title regulated

* ==============================================================================
* Done
* ==============================================================================