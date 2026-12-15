# Historical Data on Occupational Regulation in the United States

This repository contains the main dataset described in the paper "Historical Data on Occupational Regulation in the United States: Construction, Measurement and Interpretation" (Carollo 2026). 

## Data setup

*Important*: This repository stores data in Excel format using [Git Large File Storage](https://git-lfs.com/). To pull the entire dataset, users will need to install Git LFS and clone (rather than download) the repository. Data files for specific occupations can be downloaded without error.

The original policy data collected for this project can be found in `./Data/Policies.` These spreadsheets contain notes on sources and coding decisions that users may wish to review prior to working with the data. 

The file `./Programs/main.do` sets up the policy data in Stata format and also builds a balanced state-occupation panel from 1870 to 2020. Certain variables, including the classification of policies as licensing, certification, or registration requirements are derived from practice and title restrictions recorded in `./Data/Policies.` These derived variables do not appear in the source spreadsheets. 
 
## Revisions and potential errors

The data posted on this page are subject to revision. If you believe you have found an error in the data that you would like to report, please open an issue with the title "Potential error in data for [occupation]." In the body of the issue, describe which jurisdictions(s) have errors for the occupation, the variable(s) are incorrect, and the correction that should be reviewed. Please provide supporting documentation from primary sources. 

## Citation information

The dataset in this repository is also available from the Harvard Dataverse. The preferred data citation is: 

Carollo, Nicholas, 2026, "Historical Data on Occupational Regulation in the United States", https://doi.org/10.7910/DVN/NFT7BW, Harvard Dataverse, V1.


#### Citation of secondary sources:

The dataset now provides external sources of data on licensing, certification, and registration requirements that were digitized and compiled for the validation checks described in the paper. Users of the `secondary_sources.dta` file should also cite the original source(s) for these data. 

#### My other work based on this data:

- Carollo, Nicholas A., Jason F. Hicks, Andrew Karch, and Morris M. Kleiner. 2025. "The Origins and Evolution of Occupational Licensing in the United States." *NBER Working Paper No. 33580* (revised May 2026).

- Carollo, Nicholas A. 2025. "The Labor Market Effects of Occupational Licensing." *Working paper* (revised October 2026)

- Carollo, Nicholas A. and Jason F. Hicks. "Occupational Licensing in the U.S. Progressive Era." (in progress).


## Disclaimers

**These data are the product of a research project and not an official statistical release. Accordingly, the data are for informational purposes only. The data are provided "as is" and without warranty of any kind, express or implied, including, but not limited to, non-infringement, merchantability and fitness for a particular purpose, and any warranties implied by any course of performance or usage of trade, all of which are expressly disclaimed.**

**Without limiting the foregoing, the author does not warrant that: (a) the materials are accurate, complete, reliable or correct; (b) the materials files will be secure; (c) the materials will be available at any particular time or location; (d) any defects or errors will be corrected; (e) the materials and accompanying files are free of viruses or other harmful components; or (f) the results of using the materials will meet the downloader's requirements. The downloader's use of the materials is solely at the downloader's own risk.**

**In no event shall the author be liable under contract, tort, strict liability, negligence or any other legal theory with respect to the materials (i) for any direct damages, or (ii) for any lost profits or special, indirect, incidental, punitive, or consequential damages of any kind whatsoever.**

**Users interested in regulatory requirements for legal purposes should consult their state's statutes and regulations directly.**

## Repository Structure

### Programs

This folder contains setup code. The file `main.do` sets up the historical policy data in Stata format and builds several supplemental datasets. Certain variables, including the classification of policies as licensing, certification, or registration requirements, are derived from practice and title restrictions recorded in `./Data/Policies`. These derived variables do not appear in the source spreadsheets, so running the code is necessary to produce all variables described in the codebook. 

The file `aggregate_soc2010.do` is *not* run by `main.do`. It is provided for users who want to aggregate the regulation data to measure the coverage of six-digit Standard Occupational Classification (SOC) codes using the crosswalk provided with the dataset. 

### Data

1. `Historical Regulation File Layout.xlsx`: This file is used in data processing to keep track of the files in the `Policies` and `Secondary sources` directories. It also includes a timestamp describing when the policy data for each occupation were last updated. `Version 0` indicates that the occupation was researched using primary legal material, but the data have not yet been extensively cross-validated. Errors may be more common in these files than in those with an update date.
2. `Occupation Metadata.xlsx` is the primary source for `occupation_metadata.dta`. 
3. `Standard Occupational Classification Crosswalk.xlsx` is the primary source for `crosswalk_soc2010.dta`. 

#### /Data/Build

This subdirectory contains five main Stata files. These are produced from the raw data using the code provided in the `Programs` folder. 

#### /Data/Crosswalks

This subdirectory contains the crosswalks that are used in data processing. 

1. `Census Classified Index of Occupations and Industries (2010).xlsx` is a cleaned and manually formatted version of the 2010 Census Index. It assigns about 30,000 individual job titles to Census and six-digit Standard Occupational Classification codes. It is used to define aggregation weights in the program `aggregate_soc2010.do`. 
2. `soc2010-structure.dta` shows how SOC codes are nested. 
3. `states.dta` maps state names and abbreviations to FIPS codes.

#### /Data/Policies

This folder contains the main historical regulation data compiled by the author. The files are arranged by SOC code, and the sheet `Regulations` is the source of the event-level and panel data in `Build`. The sheet `Notes` comments on coding decisions and provides citations to all external sources consulted (i.e., anything in addition to primary legal documentation). Users may wish to consult these notes, especially if focusing on specific occupations. 

#### /Data/Secondary sources

In addition to the main regulation data, the repository includes other historical compilations of occupational licensing, certification, and registration requirements. These were digitized, cleaned, and structured by the author to validate the coverage and accuracy of the primary legal data. Some files were modified from their original format to facilitate their setup in Stata format. 

The layout varies somewhat across files (reflecting differences in the original information these sources provide). All, however, include one or more sheets with regulations for occupations as they were originally reported. A crosswalk sheet maps these titles to the standardized occupations I define. Sheets titled `Errata` explain documented inconsistencies. These are provided for reference only, and the list of inconsistencies is not intended to be comprehensive. Further, some discrepancies may reflect differences in classification choices rather than true errors in the secondary source.

**Users of the data in this folder or of the cleaned file (`secondary_sources.dta`) should cite the original source(s) for these files, in addition to this data repository (which cleans them and maps job titles to harmonized occupation codes consistent with the project's main data). See below (listed chronologically rather than alphabetically).**

- **CareerOneStop License Finder.** 2019. [Dataset], https://www.careeronestop.org/Toolkit/Training/find-licenses.aspx, Accessed March 8, 2019.

- **Institute for Justice.** 2017. [Dataset], "License to Work: A National Study of Burdens from Occupational Licensing (2nd Edition)." https://ij.org/report/license-to-work-2/. 

- **National Conference of State Legislatures.** 2017. [Dataset], "The National Occupational Licensing Database." https://www.ncsl.org/labor-and-employment/. 

- **Bianco, David P.**, ed. 1996. *Professional and Occupational Licensing Directory: A Descriptive Guide to State and Federal Licensing, Registration, and Certification Requirements*. 2nd ed. Detroit: Gale Research Inc.

- **Council on Licensure, Enforcement and Regulation.** 1994. *The Directory of Professional and Occupational Regulation in the United States and Canada.* Lexington, KY.

- **National Clearinghouse on Licensure, Enforcement and Regulation (CLEAR) and the Council of State Governments.** 1990. *Occupational and Professional Regulation in the States: A Comprehensive Compilation.* Lexington, KY.

- **Council of State Governments.** 1982-2006. *The Book of the States.* Lexington, KY.

- **U.S. Department of Health, Education, and Welfare**. 1977. *State Regulation of Health Manpower.* Washington, D.C.: U.S. Department of Health, Education, and Welfare. 

- **U.S. Department of Labor.** 1969. *Occupational Licensing and the Supply of Nonprofessional Manpower: Manpower Research Monograph No. 11.* Washington, D.C.: Educational Testing Service and U.S. Department of Labor.

- **Council of State Governments.** 1968. *Occupations and Professions Licensed by the States, Puerto Rico, and the Virgin Islands.* Chicago, IL.
    
- **U.S. Department of Health, Education, and Welfare.** 1967. *State Licensing of Health Occupations.* Washington, D.C.: U.S. Department of Health, Education, and Welfare.

- **Council of State Governments.** 1952. *Occupational Licensing Legislation in the United States.* Chicago, IL: The Council of State Governments.

- **U.S. Department of Commerce**. 1942. *State Occupational Legislation.* Washington, D.C.: U.S. Department of Commerce.

- **Graves, Brooke W.** 1939. "Professional and Occupational Restrictions." *Temple Law Quarterly* 13(3): 334-364.