# Press freedom and corruption

Stata code for my undergraduate (BSc) dissertation, University of Warwick, 2026. It asks whether countries with more press freedom have less corruption, using two measures of corruption:

- **perceived corruption**: Transparency International's Corruption Perceptions Index (CPI), and
- **a procurement red flag**: the share of public tenders that receive only one bid (single-bid prevalence).

Two designs are used:

- **Cross-section of country means** (CPI 2013–2021, single-bid 2013–2020), with robust standard errors, influence diagnostics and leave-one-out checks.
- **Country fixed-effects panels** with year dummies and country-clustered standard errors, plus lags, lead (placebo) tests, Driscoll–Kraay standard errors and a wild cluster bootstrap.

The panel covers 43 OECD and EU countries, 2013–2021 (387 country-years). Single-bid data cover 30 EU/EEA countries, 2013–2020.

## Repository structure

```
code/
  00_master.do               sets paths, installs packages, runs everything
  01_setup_and_checks.do     loads data, builds variables and samples, basic checks
  02_cross_section.do        country-mean regressions (CPI, single-bid), influence, leave-one-out
  03_panel_fe.do             fixed-effects panels, diagnostics, within-country RSF variation
  04_robustness.do           logit single-bid share; WGI and V-Dem outcomes
  05_descriptive_profiles.do Poland and Turkey descriptive profiles
data/                        put the data file here (not included)
output/                      created when the code runs; log and figures (not included)
```

## Data

The data are **not included** in this repository, because each source has its own terms of use. The code expects one merged panel file:

`data/Panel_all_clean_merged_WGI_Vdem_singlebid_internetMerged.dta`

The code that built this merged panel is not included. The sources are:

| Variable(s) | Source | Where to get it |
|---|---|---|
| `rsf` | Reporters Without Borders, World Press Freedom Index | https://rsf.org/en/index |
| `cpi` | Transparency International, Corruption Perceptions Index | https://www.transparency.org/en/cpi |
| `gdppc` / `ln_gdppc` (GDP per capita, constant 2015 US$), `population` / `ln_population`, `resrents` (natural resource rents, % of GDP), `sec_enrol` (secondary school enrolment, % gross), `internet` (internet users per 100 people) | World Bank, World Development Indicators | https://databank.worldbank.org/source/world-development-indicators |
| `wgi_cc`, `wgi_ge`, `wgi_rl` and other `wgi_*` | World Bank, Worldwide Governance Indicators | https://www.worldbank.org/en/publication/worldwide-governance-indicators |
| `v2x_corr` and other `v2x_*` | V-Dem (Varieties of Democracy) dataset | https://www.v-dem.net/data/the-v-dem-dataset/ |
| `singlebid_pct`, `singlebid_share` | European Commission, Single Market Scoreboard, public procurement indicator "single bidder" | https://single-market-scoreboard.ec.europa.eu/ |

Note on `rsf`: in this dataset a higher value means more press freedom (0–100, e.g. Norway 2021 = 93.28). RSF's own tables for 2013–2021 use the reverse scale (lower = freer), so check the direction if you rebuild the panel.

The panel is identified by `country_id` (from `iso3`) and `year`.

## How to run

1. Install **Stata 18** (the code sets `version 18`).
2. Put the merged `.dta` file in `data/`.
3. Open Stata, change directory to the repository folder and run the master file:
   ```stata
   cd "path/to/press-freedom-corruption"
   do code/00_master.do
   ```
   The master file sets the root path from the current folder, so no other paths need editing.
4. Results are saved to `output/analysis_log.txt` and figures to `output/*.png`.

Stage 01 must run before the others: it saves `data/analysis_ready.dta`, which stages 02–05 load. After that, any single stage can be run on its own, as long as the globals from `00_master.do` are set.

## User-written packages

Installed automatically by `00_master.do` if missing (needs internet access):

- `xtserial`: Wooldridge test for serial correlation in panels (Drukker 2003)
- `xtscc`: Driscoll–Kraay standard errors (Hoechle 2007)
- `xtcsd`: Pesaran test for cross-sectional dependence (De Hoyos and Sarafidis 2006)
- `boottest`: wild cluster bootstrap (Roodman et al. 2019)
