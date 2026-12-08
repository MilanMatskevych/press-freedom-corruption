* ============================================================
* 00_master.do
* Press freedom and corruption: runs the whole analysis.
*
* How to run:
*   1. Put the merged panel file in the data/ folder (see README).
*   2. In Stata, cd to the repository folder, e.g.
*        cd "C:/Users/you/Documents/press-freedom-corruption"
*   3. Run:  do code/00_master.do
*
* Requires Stata 18.
* ============================================================

clear all
set more off
version 18

* ------------------------------------------------------------
* Root folder: the only path you may need to change.
* By default it is the folder Stata is currently in.
* ------------------------------------------------------------
global ROOT "`c(pwd)'"

* All other paths are built from ROOT
global CODE "$ROOT/code"
global DATA "$ROOT/data"
global OUT  "$ROOT/output"

* The merged panel used by the analysis (not included in the repository)
global PANEL "$DATA/Panel_all_clean_merged_WGI_Vdem_singlebid_internetMerged.dta"

* Stop with a clear message if the data file is not where it should be
capture confirm file "$PANEL"
if _rc {
    di as error "Data file not found: $PANEL"
    di as error "Check that Stata is in the repository folder and the .dta is in data/"
    exit 601
}

* Create the output folder if it does not exist yet
capture mkdir "$OUT"

* ------------------------------------------------------------
* User-written packages
* Installed only if missing.
* ------------------------------------------------------------

* xtserial: Wooldridge test for serial correlation in panel data
capture which xtserial
if _rc {
    capture ssc install xtserial, replace
    if _rc net install st0039, from("http://www.stata-journal.com/software/sj3-2") replace
}

* xtscc: Driscoll-Kraay standard errors
capture which xtscc
if _rc ssc install xtscc, replace

* xtcsd: tests for cross-sectional dependence in panel data
capture which xtcsd
if _rc ssc install xtcsd, replace

* boottest: wild cluster bootstrap
capture which boottest
if _rc ssc install boottest, replace

* ------------------------------------------------------------
* Log file: everything printed by the stages below is saved here
* ------------------------------------------------------------
capture log close
log using "$OUT/analysis_log.txt", replace text

* ------------------------------------------------------------
* Run the stages in order
* 01 must run first: it prepares the data the other stages use.
* ------------------------------------------------------------
do "$CODE/01_setup_and_checks.do"
do "$CODE/02_cross_section.do"
do "$CODE/03_panel_fe.do"
do "$CODE/04_robustness.do"
do "$CODE/05_descriptive_profiles.do"

log close
