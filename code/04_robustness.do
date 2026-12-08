* ============================================================
* 04_robustness.do
*   section 9:  single-bid outcome as a logit-transformed share
*   section 10: alternative corruption outcomes (WGI, V-Dem)
* Run from 00_master.do after 01_setup_and_checks.do.
* ============================================================

version 18

use "$DATA/analysis_ready.dta", clear
xtset country_id year

* ============================================================
* 9) PROCUREMENT BOUNDED-SHARE ROBUSTNESS
* Logit transform of single-bid share (lsinglebid, built in 01)
* ============================================================

xtreg lsinglebid rsf ln_gdppc sec_enrol resrents ln_population i.year if inrange(year, 2013, 2020) & !missing(lsinglebid, rsf, ln_gdppc, sec_enrol, resrents, ln_population), fe vce(cluster country_id)

xtreg lsinglebid L.rsf ln_gdppc sec_enrol resrents ln_population i.year if inrange(year, 2013, 2020) & !missing(lsinglebid, rsf, ln_gdppc, sec_enrol, resrents, ln_population), fe vce(cluster country_id)

* ============================================================
* 10) SUPPORTIVE EXTENSIONS: ALTERNATIVE OUTCOMES
* Supportive, not central. Each runs only if the variable exists.
* ============================================================

* WGI Control of Corruption
capture confirm variable wgi_cc
if !_rc {
    xtreg wgi_cc L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)
}

* V-Dem political corruption index
capture confirm variable v2x_corr
if !_rc {
    xtreg v2x_corr L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)
}
