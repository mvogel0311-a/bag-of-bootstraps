# Bag of Bootstraps: Replication Package

Replication materials for the manuscript **"Bag of Bootstraps as a Method for Assessing the Sensitivity of Interaction Effects in Common Regression Models."**

## About this package

The manuscript assesses how sensitive interaction effects in common regression models are to the particular cases in a sample, using a bag-of-bootstraps approach. Most analyses re-estimate each model across 10,000 bootstrap subsamples. This package contains the Stata code and data used to reproduce:

- **Simulation studies:** data with no influential cases (Table 1, Figure 1), Type I error (Table 2, Figure 2), and Type II error (Table 5, Figure 3)
- **Empirical examples:** interaction effects estimated with the General Social Survey (GSS), the National Youth Survey (NYS), and the G.R.E.A.T. evaluation data (Tables 3, 4, 6, and 7)
- **Extensions:** stable interactions (Tables 8 and 9), the proportion of estimates in the same direction across waves (Figure 4), and a low-prevalence binary moderator (Table 10)
- **Response to the Editor:** DFBETAS figures (Figures S1 to S5)

This repository contains everything needed to reproduce every table and figure in the manuscript, plus the DFBETAS figures (S1–S5) provided in the response to the Editor. Some data are included here. The rest are publicly available from ICPSR; Step 2 below explains exactly where to get them, and the code builds the analysis variables from the original ICPSR files.

---

## Quick overview

| What | Where |
|---|---|
| All analysis code (one file) | `BoB_Replication_All.do` |
| Data included in this repository | `data/` |
| Data you download yourself (free) | ICPSR — see Step 2 |
| Results (log, figures, saved replications) | `output/`, created automatically when the code runs |

**Software:** Stata 17 or later. No user-written packages are needed.

**Run time:** several hours for the full file. Most analyses draw 10,000 bootstrap subsamples, and the leave-one-out DFBETAS for the Poisson models refit each model once per case. All random processes use fixed seeds, so results reproduce exactly.

---

## Step 1. Download this repository

Either:
- On this page, click the green **Code** button, then **Download ZIP**, and unzip the file anywhere on your computer; or
- With git: `git clone https://github.com/mvogel0311-a/bag-of-bootstraps.git`

You should now have a folder containing `BoB_Replication_All.do`, `README.md`, and `data/`.

---

## Step 2. Get the data that are not included

Two studies are archived at the Inter-university Consortium for Political and Social Research (ICPSR). They are publicly available, but ICPSR's terms of use do not allow them to be redistributed, so you must download them yourself. You only need to download the original ICPSR data files and put them in one folder; the code builds every analysis variable from them (Section 0 of `BoB_Replication_All.do`).

### How to download from ICPSR

1. Go to the study page (links below).
2. Click **Download** and choose **Stata** format.
3. Sign in or create a free ICPSR account when prompted, and agree to the terms of use.
4. Unzip the download. Each wave or part of a study is a separate data file, named like `08375-0001-Data.dta`.
5. Create a folder `data/ICPSR/` inside this repository and copy the data files listed below into it. Keep ICPSR's original file names.

### Study 1: National Youth Survey (NYS), Waves I–VII

| Wave | Year | ICPSR study | Link | File to copy into `data/ICPSR/` |
|---|---|---|---|---|
| I | 1976 | 8375 | https://www.icpsr.umich.edu/web/ICPSR/studies/8375 | `08375-0001-Data.dta` |
| II | 1977 | 8424 | https://www.icpsr.umich.edu/web/ICPSR/studies/8424 | `08424-0001-Data.dta` |
| III | 1978 | 8506 | https://www.icpsr.umich.edu/web/ICPSR/studies/8506 | `08506-0001-Data.dta` |
| IV | 1979 | 8917 | https://www.icpsr.umich.edu/web/ICPSR/studies/8917 | `08917-0001-Data.dta` |
| V | 1980 | 9112 | https://www.icpsr.umich.edu/web/ICPSR/studies/9112 | `09112-0001-Data.dta` |
| VI | 1983 | 9948 | https://www.icpsr.umich.edu/web/ICPSR/studies/9948 | `09948-0001-Data.dta` |
| VII | 1987 | 6542 | https://www.icpsr.umich.edu/web/ICPSR/studies/6542 | `06542-0001-Data.dta` |

The series page lists all waves: https://www.icpsr.umich.edu/web/NACJD/series/88

From these files the code builds `data/Age_and_Employment_data.dta` (one row per respondent per wave):

| Variable | Construction |
|---|---|
| `totaldel` | Sum of the wave's self-reported offense frequency items, each top-coded at 10. Set to missing for respondents with the values scale measured in fewer than four waves. |
| `anywork` | Any job in the past year (1 = yes). Wave VI and VII: employed in the most recent year, or in at least two of the three years covered. |
| `age` | Age in years at each wave |
| `values` | Mean of four importance items: having a good job, getting married, having a boyfriend/girlfriend, having children (1–5) |
| `ethnicity`, `male` | Sex and ethnicity from Wave I. The names follow the original analysis file, in which they were stored under each other's names; Section 3.3 builds the correct `male` (1 = male) and `white` (1 = Anglo) indicators before estimation. |

The analytic sample is 10,268 person-waves from 1,598 respondents.

### Study 2: Evaluation of the Gang Resistance Education and Training (G.R.E.A.T.) Program in the United States, 1995–1999

ICPSR study 3337: https://www.icpsr.umich.edu/web/NACJD/studies/3337

Copy the Part 5 file (longitudinal student data, 3,568 cases) into `data/ICPSR/`: `03337-0005-Data.dta`

From this file the code builds two analysis files:

**`data/GREAT_Test_data.dta`** (Section 4.2 and Figure S3)

| Variable | Construction |
|---|---|
| `delinquency2` | Wave 2: sum of 18 items on how many times the respondent committed each offense or used each substance in the past six months, each top-coded at 5 (range 0–90). Missing if any item is missing or coded "989 or more." |
| `peernorm1` | Wave 1 deviant peer association: mean of 15 items on how many friends engaged in each behavior (none of them = 0 … all of them = 4), divided by its standard deviation |
| `excite` | Wave 1: "Excitement is more important than security" (1 = strongly disagree … 5 = strongly agree) |

The analytic sample is 1,713 respondents with complete data on all three variables.

**`data/GREAT_Peers_SC.dta`** (Section 5, Table 8, Panel B)

| Variable | Construction |
|---|---|
| `wave` | 2 |
| `delinquency` | Wave 2 delinquency, as above |
| `peerdel` | Wave 2 deviant peer association (mean of the same 15 items, 0–4) |
| `selfcontrol` | Wave 2: sum of eight impulsivity and risk-seeking items (1–5 each; range 8–40) |

In every case, ICPSR's missing-data codes are set to missing before the variables are built.

---

## Step 3. Check the `data/` folder

Before running, `data/` should contain these files:

```
data/
├── GSS_Happy.dta                          (included)
├── health_trimmed.dta                     (included)
├── GSS_Data_Stable.dta                    (included)
├── voting_trimmed.dta                     (included)
├── Section6_1_Replication_Results.xlsx    (included)
└── ICPSR/                                 (you add these, Step 2)
    ├── 08375-0001-Data.dta
    ├── 08424-0001-Data.dta
    ├── 08506-0001-Data.dta
    ├── 08917-0001-Data.dta
    ├── 09112-0001-Data.dta
    ├── 09948-0001-Data.dta
    ├── 06542-0001-Data.dta
    └── 03337-0005-Data.dta
```

The three NYS and G.R.E.A.T. analysis files (`Age_and_Employment_data.dta`, `GREAT_Test_data.dta`, `GREAT_Peers_SC.dta`) are created in `data/` automatically when the code runs.

The files marked "included" come with this repository:

| File | Contents |
|---|---|
| `GSS_Happy.dta` | General Social Survey: year, marital status, happiness, own and mother's education |
| `health_trimmed.dta` | General Social Survey extract (self-rated health, education, income, survey-wave indicators) |
| `GSS_Data_Stable.dta` | General Social Survey extract (income, education, sex, views on climate change, liberalism, job satisfaction, survey-wave indicators) |
| `voting_trimmed.dta` | General Social Survey extract (voted in 2000, union membership, income, age, race, sex) |
| `Section6_1_Replication_Results.xlsx` | One row per wave-specific interaction estimate used in Section 6.1 (compiled by the authors; columns described below) |

The GSS extracts are drawn from the General Social Survey 1972–2016 Cumulative Data File, which is freely available from NORC at the University of Chicago: https://gss.norc.org/get-the-data

**Columns in `Section6_1_Replication_Results.xlsx`:**

| Column | Contents |
|---|---|
| `Data` | Data source (GREAT, GSS, NYS, RPD) |
| `Question` | Research question, numbered within data source |
| `Original` | 1 = the randomly chosen baseline wave for that research question |
| `Orig Sig` | 1 = the baseline estimate was statistically significant |
| `Direction` | Direction of the baseline estimate |
| `Sig` | 1 = this wave's estimate was statistically significant |
| `Sign Flip` | 1 = this wave's sign differs from the baseline (99 = baseline row) |
| `prop_dir` | Proportion of bag-of-bootstraps estimates in the baseline's direction |

---

## Step 4. Run the code

1. Open `BoB_Replication_All.do` in Stata.
2. Near the top, edit the `cd` line so it points to the folder you downloaded in Step 1 (the folder that contains `BoB_Replication_All.do`). For example:
   - Windows: `cd "C:/path/to/bag-of-bootstraps"`
   - Mac: `cd "/path/to/bag-of-bootstraps"`
3. Run the whole file (Do-file Editor: **Tools → Execute (do)**, or type `do BoB_Replication_All.do` in the Stata command window).

The code creates an `output/` folder and writes:

| Output | Location |
|---|---|
| Full log of all results | `output/BoB_Replication.log` |
| Figures 1–4 | `output/Figure1.png` … `output/Figure4.png` |
| Figures S1–S5 | `output/DFBETAS_plots/` |
| Saved bootstrap replications | `output/Section*_BootReps.dta` and related files |

---

## Where each result is produced

The do-file is divided into sections that follow the manuscript. Search the file for the section heading to find any result.

| Manuscript result | Heading in `BoB_Replication_All.do` | Data used |
|---|---|---|
| Building the NYS and G.R.E.A.T. analysis files | SECTION 0 | ICPSR files in `data/ICPSR/` |
| Table 1, Figure 1 | SECTION 2 | Simulated |
| Table 2, Figure 2 | SECTION 3.1 | Simulated |
| Table 3 | SECTION 3.2 | `GSS_Happy.dta` |
| Table 4, Footnote 10 | SECTION 3.3 | `Age_and_Employment_data.dta` |
| Table 5, Figure 3 | SECTION 4.1 | Simulated |
| Table 6 | SECTION 4.2 | `GREAT_Test_data.dta` |
| Table 7 | SECTION 4.3 | `health_trimmed.dta` |
| Tables 8–9, Footnote 11 | SECTION 5 | `GSS_Data_Stable.dta`, `GREAT_Peers_SC.dta` |
| Figure 4 | SECTION 6.1 | `Section6_1_Replication_Results.xlsx` |
| Table 10 | SECTION 6.2 | `voting_trimmed.dta` |
| Figures S1–S5 | RESPONSE MEMO APPENDIX | All of the above |

The simulated examples (Sections 2, 3.1, and 4.1) need no data files.
