* ============================================================
* 02_cross_section.do
* Between-country analysis on country means:
*   section 2: CPI, 2013-2021
*   section 3: single-bid prevalence, 2013-2020
*   section 4: influential cases and leave-one-out for section 3
* Run from 00_master.do after 01_setup_and_checks.do.
* ============================================================

version 18

use "$DATA/analysis_ready.dta", clear

* ============================================================
* 2) CPI CROSS-SECTION: COUNTRY MEANS, 2013-2021
* Main between-country analysis for perceptions
* ============================================================

preserve
keep if inrange(year, 2013, 2021) & !missing(cpi)

* One row per country: the mean of each variable over the years
collapse (mean) cpi rsf ln_gdppc sec_enrol resrents ln_population wgi_rl wgi_ge, by(iso3 country)

* Bivariate
reg cpi rsf, vce(robust)

* Baseline controls
reg cpi rsf ln_gdppc sec_enrol resrents ln_population, vce(robust)

* Institution-block sensitivity
reg cpi rsf ln_gdppc sec_enrol resrents ln_population wgi_rl, vce(robust)
reg cpi rsf ln_gdppc sec_enrol resrents ln_population wgi_ge, vce(robust)

* Functional-form checks
* Variance inflation factors for the model just above (the one with wgi_ge)
estat vif

* RSF quartiles instead of a linear RSF term
capture drop rsf_q
xtile rsf_q = rsf, nq(4)
reg cpi i.rsf_q ln_gdppc sec_enrol resrents ln_population, vce(robust)
* Keep this model so the quartile margins below can use it
estimates store cs_quartiles
* Joint test that quartiles 2-4 do not differ from quartile 1
test 2.rsf_q 3.rsf_q 4.rsf_q

* Quadratic in RSF
reg cpi c.rsf##c.rsf ln_gdppc sec_enrol resrents ln_population, vce(robust)

* Main scatter behind Figure 1
twoway (scatter cpi rsf, msize(medium)) (lfit cpi rsf), title("CPI and press freedom, country means (2013-2021)") xtitle("RSF") ytitle("CPI")
graph export "$OUT/fig1_cpi_rsf_scatter.png", replace

* Quartile margins behind Figure 2
* Restore the quartile model first (the last model run is the quadratic one)
estimates restore cs_quartiles
margins rsf_q
marginsplot, recast(scatter) recastci(rcap) title("Adjusted CPI by press-freedom quartile") xtitle("RSF quartile") ytitle("Predicted CPI")
graph export "$OUT/fig2_cpi_rsf_quartile_margins.png", replace

restore

* ============================================================
* 3) PROCUREMENT CROSS-SECTION: COUNTRY MEANS, 2013-2020
* Main between-country analysis for single-bid prevalence
* ============================================================

preserve
keep if inrange(year, 2013, 2020) & !missing(singlebid_pct)
collapse (mean) singlebid_pct singlebid_share rsf ln_gdppc sec_enrol resrents ln_population, by(iso3 country)

* Bivariate
reg singlebid_pct rsf, vce(robust)

* Baseline controls
reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population, vce(robust)

* Simple scatter
twoway (scatter singlebid_pct rsf, msize(medium)) (lfit singlebid_pct rsf), title("Single-bid prevalence and press freedom, country means (2013-2020)") xtitle("RSF") ytitle("Single-bid prevalence (%)")
graph export "$OUT/fig_singlebid_rsf_scatter.png", replace

restore

* ============================================================
* 4) PROCUREMENT INFLUENCE AND LEAVE-ONE-OUT
* Supports the discussion of influential cases
* ============================================================

preserve
keep if inrange(year, 2013, 2020) & !missing(singlebid_pct)
collapse (mean) singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population, by(iso3 country)

* OLS first (no robust option) so influence stats are valid
reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population
predict cookd, cooksd
predict hat, hat
predict dfits, dfits
predict dfb_rsf, dfbeta(rsf)

* Ten countries with the largest Cook's distance
gsort -cookd
list iso3 country cookd hat dfits dfb_rsf in 1/10, clean noobs

* Reported robust model
reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population, vce(robust)

* Sensitivity to likely influential cases
reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population if iso3 != "NOR", vce(robust)
reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population if !inlist(iso3, "NOR", "BGR"), vce(robust)
reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population if !inlist(iso3, "NOR", "BGR", "POL"), vce(robust)

* Leave-one-out RSF coefficient:
* re-estimate the model once per country, each time dropping that
* country, and store the RSF coefficient in a temporary dataset
tempfile loo_proc
postfile hh str40 omit_country str8 omit_iso3 double b_rsf using `loo_proc', replace
levelsof iso3, local(ctrys)
foreach c of local ctrys {
    * Country name for this code (stored alongside the code)
    levelsof country if iso3 == "`c'", local(cname) clean
    quietly reg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population if iso3 != "`c'", vce(robust)
    post hh ("`cname'") ("`c'") (_b[rsf])
}
postclose hh

* Open the stored coefficients and summarise them
use `loo_proc', clear
summ b_rsf, detail
gen id = _n
twoway scatter b_rsf id, mlabel(omit_iso3) title("Leave-one-out RSF coefficient (procurement means)") xtitle("Omitted country index") ytitle("Coefficient on RSF")
graph export "$OUT/fig_singlebid_leave_one_out.png", replace

restore
