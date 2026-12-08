* ============================================================
* 05_descriptive_profiles.do
*   section 11: Poland and Turkey, each variable shown as its
*   deviation from the country's own 2013-2015 mean.
* Descriptive only, not causal.
* Run from 00_master.do after 01_setup_and_checks.do.
* ============================================================

version 18

use "$DATA/analysis_ready.dta", clear

* ============================================================
* 11) DESCRIPTIVE EVENT PROFILES: POLAND AND TURKEY
* ============================================================

* ---------------- Poland ----------------
preserve
keep if iso3 == "POL" & inrange(year, 2013, 2021)

* Baseline: 2013-2015 mean, copied to every year with max()
egen base_rsf = mean(rsf) if inrange(year, 2013, 2015)
egen base_cpi = mean(cpi) if inrange(year, 2013, 2015)
egen brsf = max(base_rsf)
egen bcpi = max(base_cpi)

* Deviation from baseline
gen drsf = rsf - brsf
gen dcpi = cpi - bcpi

* Add single-bid prevalence if the variable exists
capture confirm variable singlebid_pct
if !_rc {
    egen base_sb = mean(singlebid_pct) if inrange(year, 2013, 2015)
    egen bsb = max(base_sb)
    gen dsb = singlebid_pct - bsb
    twoway (line drsf year, lwidth(medthick)) (line dcpi year, lwidth(medthick)) (line dsb year, lwidth(medthick)), xline(2016, lpattern(dash)) title("Poland: deviations from 2013-2015 mean") xtitle("Year") ytitle("Deviation from baseline") legend(order(1 "RSF" 2 "CPI" 3 "Single-bid") pos(6) ring(0))
    list year rsf cpi singlebid_pct drsf dcpi dsb, sep(0)
}
else {
    twoway (line drsf year, lwidth(medthick)) (line dcpi year, lwidth(medthick)), xline(2016, lpattern(dash)) title("Poland: deviations from 2013-2015 mean") xtitle("Year") ytitle("Deviation from baseline") legend(order(1 "RSF" 2 "CPI") pos(6) ring(0))
    list year rsf cpi drsf dcpi, sep(0)
}
graph export "$OUT/fig_profile_poland.png", replace

restore

* ---------------- Turkey ----------------
* (no single-bid data: Turkey is not in the EU procurement data)
preserve
keep if iso3 == "TUR" & inrange(year, 2013, 2021)

egen base_rsf = mean(rsf) if inrange(year, 2013, 2015)
egen base_cpi = mean(cpi) if inrange(year, 2013, 2015)
egen brsf = max(base_rsf)
egen bcpi = max(base_cpi)

gen drsf = rsf - brsf
gen dcpi = cpi - bcpi

twoway (line drsf year, lwidth(medthick)) (line dcpi year, lwidth(medthick)), xline(2016, lpattern(dash)) title("Turkey: deviations from 2013-2015 mean") xtitle("Year") ytitle("Deviation from baseline") legend(order(1 "RSF" 2 "CPI") pos(6) ring(0))
graph export "$OUT/fig_profile_turkey.png", replace

list year rsf cpi drsf dcpi, sep(0)
restore
