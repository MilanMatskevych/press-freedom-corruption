* ============================================================
* 01_setup_and_checks.do
* Loads the merged panel, prepares variables and analysis
* samples, and runs basic checks.
* Saves the prepared data as data/analysis_ready.dta,
* which stages 02-05 load.
* Run from 00_master.do (it sets the paths used here).
* ============================================================

version 18

* ============================================================
* 0) SETUP
* ============================================================

use "$PANEL", clear

* Make sure key variables are in usable format
* (internet is stored as text in the merged file)
capture destring internet, replace force

capture confirm numeric variable year
if _rc {
    di as error "year is not numeric"
    exit 459
}

* Create panel id if needed
capture confirm variable country_id
if _rc {
    capture confirm variable iso3
    if _rc {
        di as error "Neither country_id nor iso3 exists"
        exit 459
    }
    egen country_id = group(iso3)
}

* Declare the panel: countries observed over years
xtset country_id year
sort country_id year

* Derived procurement transform: logit of the single-bid share,
* defined only strictly between 0 and 1
capture drop lsinglebid
gen lsinglebid = .
replace lsinglebid = ln(singlebid_share / (1 - singlebid_share)) if singlebid_share > 0 & singlebid_share < 1

* Analysis samples: years in range and no missing values in the
* outcome, RSF or the baseline controls
capture drop sample_cpi
capture drop sample_sb
gen sample_cpi = inrange(year, 2013, 2021) & !missing(cpi, rsf, ln_gdppc, sec_enrol, resrents, ln_population)
gen sample_sb  = inrange(year, 2013, 2020) & !missing(singlebid_pct, rsf, ln_gdppc, sec_enrol, resrents, ln_population)

label var cpi "Corruption Perceptions Index"
label var rsf "Press freedom (RSF)"
label var ln_gdppc "Log GDP per capita"
label var sec_enrol "Secondary enrolment"
label var resrents "Resource rents"
label var ln_population "Log population"
label var internet "Internet penetration"
label var singlebid_pct "Single-bid prevalence (%)"
label var singlebid_share "Single-bid prevalence (share)"
label var lsinglebid "Logit single-bid share"
capture label var wgi_rl "Rule of law"
capture label var wgi_ge "Government effectiveness"
capture label var wgi_cc "Control of corruption"
capture label var v2x_corr "V-Dem political corruption"

* ============================================================
* 1) BASIC CHECKS
* Quick check of sample structure and variable ranges
* ============================================================

summ year rsf cpi singlebid_pct ln_gdppc sec_enrol resrents ln_population
summ rsf, detail

* Descriptive statistics for each analysis sample
tabstat rsf cpi ln_gdppc sec_enrol resrents ln_population internet if sample_cpi, stat(n mean sd min p25 p50 p75 max)
tabstat rsf singlebid_pct ln_gdppc sec_enrol resrents ln_population internet if sample_sb, stat(n mean sd min p25 p50 p75 max)

* Number of country-year observations in each sample
count if sample_cpi
count if sample_sb

* Number of countries in each sample (tag marks one row per country)
egen tag_cpi = tag(country_id) if sample_cpi
egen tag_sb  = tag(country_id) if sample_sb
count if tag_cpi == 1
count if tag_sb == 1
drop tag_cpi tag_sb

* Save the prepared data for the later stages
save "$DATA/analysis_ready.dta", replace
