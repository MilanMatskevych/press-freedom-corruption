* ============================================================
* 03_panel_fe.do
* Within-country analysis with country fixed effects and
* year dummies, standard errors clustered by country:
*   section 5: CPI panel FE, 2013-2021
*   section 6: CPI diagnostics and alternative inference
*   section 7: how much RSF varies within countries
*   section 8: single-bid panel FE, 2013-2020
* Run from 00_master.do after 01_setup_and_checks.do.
* ============================================================

version 18

use "$DATA/analysis_ready.dta", clear
* Panel declaration (needed for the L. and F. operators)
xtset country_id year

* ============================================================
* 5) CPI PANEL FE
* Main within-country analysis for perceptions
* ============================================================

* Contemporaneous
xtreg cpi rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)

* Lag 1 (L.rsf = RSF in the previous year)
xtreg cpi L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)

* Distributed lags: RSF one and two years earlier
xtreg cpi L(1/2).rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)
* Joint test that both lags are zero
test L1.rsf L2.rsf
* Combined effect of the two lags
lincom L1.rsf + L2.rsf

* Lead falsification: future RSF (F1, F2) should not predict CPI today
xtreg cpi F(1/2).rsf L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)
test F1.rsf F2.rsf

* ============================================================
* 6) CPI DIAGNOSTICS
* Serial correlation and alternative inference
* ============================================================

* Wooldridge test for first-order serial correlation
xtserial cpi rsf ln_gdppc sec_enrol resrents ln_population if sample_cpi

* Pesaran test for cross-sectional dependence (after a plain FE model)
xtreg cpi L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe
xtcsd, pesaran abs

* Same lagged model: clustered SEs, then Driscoll-Kraay SEs
xtreg cpi L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe vce(cluster country_id)
xtscc cpi L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_cpi, fe

* ============================================================
* 7) LIMITED WITHIN-COUNTRY VARIATION IN RSF
* Diagnostic behind the text around Figure 3
* ============================================================

preserve
keep if inrange(year, 2013, 2021)
* Standard deviation of RSF over time within each country
bysort country_id: egen sd_rsf_within = sd(rsf)
* Keep one row per country and rank countries by that SD
bysort country_id: keep if _n == 1
gsort -sd_rsf_within
gen rank = _n
twoway scatter sd_rsf_within rank, title("Limited within-country variation in RSF") xtitle("Country rank") ytitle("Within-country SD of RSF")
graph export "$OUT/fig3_rsf_within_sd.png", replace
restore

* ============================================================
* 8) PROCUREMENT PANEL FE
* Main within-country analysis for single-bid prevalence
* ============================================================

* Contemporaneous
xtreg singlebid_pct rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_sb, fe vce(cluster country_id)

* Lag 1
xtreg singlebid_pct L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_sb, fe vce(cluster country_id)

* Wild cluster bootstrap test for L.rsf, clustered by country
boottest L.rsf, cluster(country_id) reps(9999) seed(12345) nograph

* Optional placebo leads for procurement
xtreg singlebid_pct F(1/2).rsf L.rsf ln_gdppc sec_enrol resrents ln_population i.year if sample_sb, fe vce(cluster country_id)
test F1.rsf F2.rsf
