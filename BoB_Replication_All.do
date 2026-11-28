* ==========================================================================
* REPLICATION CODE
* Bag of Bootstraps as a Method for Assessing the Sensitivity of
* Interaction Effects in Common Regression Models

* ==========================================================================

version 17
clear all
set more off
cd "C:/path/to/repository"      // <-- USER SPECIFIC: top folder of the repository
capture log close _all
capture mkdir "output"
capture mkdir "output/DFBETAS_plots"
log using "output/BoB_Replication.log", replace text name(main)

local LN "lcolor(black) lwidth(medthick)"
local GR "graphregion(color(white)) plotregion(color(white)) ylabel(, angle(0) nogrid)"


* ==========================================================================
* SECTION 0: Build the NYS and G.R.E.A.T. analysis files from the ICPSR
* downloads (see README, Step 2). Requires these files in data/ICPSR/:
*   08375-0001-Data.dta  NYS Wave I     (ICPSR 8375)
*   08424-0001-Data.dta  NYS Wave II    (ICPSR 8424)
*   08506-0001-Data.dta  NYS Wave III   (ICPSR 8506)
*   08917-0001-Data.dta  NYS Wave IV    (ICPSR 8917)
*   09112-0001-Data.dta  NYS Wave V     (ICPSR 9112)
*   09948-0001-Data.dta  NYS Wave VI    (ICPSR 9948)
*   06542-0001-Data.dta  NYS Wave VII   (ICPSR 6542)
*   03337-0005-Data.dta  G.R.E.A.T., Part 5 longitudinal student data
*                        (ICPSR 3337)
* Creates:
*   data/Age_and_Employment_data.dta  (Section 3.3, Figure S2)
*   data/GREAT_Test_data.dta          (Section 4.2, Figure S3)
*   data/GREAT_Peers_SC.dta           (Section 5, Table 8 Panel B)
* ICPSR missing-data codes are set to missing for every item used.
* ==========================================================================

* --------------------------------------------------------------------------
* 0a. National Youth Survey, Waves I-VII -> data/Age_and_Employment_data.dta
*   totaldel = sum of the wave's self-reported offense frequency items,
*              each top-coded at 10
*   anywork  = any job in the past year (1 = yes)
*   values   = mean of four importance items: having a good job, getting
*              married, having a boyfriend/girlfriend, having children
*   Respondents with values measured in fewer than four waves are
*   excluded (totaldel set to missing), as in the original analysis file.
*   Variable names follow the original analysis file: "ethnicity" holds
*   SEX (1 = male, 2 = female) and "male" holds ETHNICITY (1 = Anglo,
*   0 = Black, 3+ = other groups). Section 3.3 builds the correctly named
*   male and white indicators from these before estimation.
* --------------------------------------------------------------------------
tempfile nys1 nys2 nys3 nys4 nys5 nys6 nys7

* Wave I (1976)
use CASEID V167 V168 V169 V204 V233 V245 V247 V248 V378 V380 V382 V384 ///
    V386 V388 V398 V400 V402 V408 V410 V420 V422 V424 V428 V436 V438 V440 ///
    V444 V450 V452 V454 using "data/ICPSR/08375-0001-Data.dta", clear
mvdecode V167 V204 V233 V245 V247 V248, mv(9)
mvdecode V169, mv(99)
mvdecode V378 V380 V382 V384 V386 V388 V398 V400 V402 V408 V410 V420 V422 ///
    V424 V428 V436 V438 V440 V444 V450 V452 V454, mv(999)
rename (V167 V168 V169 V204 V233 V245 V247 V248) ///
    (ethnicity male age1 anywork1 sigotherimport1 goodjobimport1 ///
     getmarriedimport1 havechildrenimport1)
rename (V378 V380 V382 V384 V386 V388 V398 V400 V402 V408 V410 V420 V422 ///
        V424 V428 V436 V438 V440 V444 V450 V452 V454) ///
    (damagefamprop1 damageschoolprop1 damageotherprop1 autotheft1 ///
     majortheft1 buystolen1 carriedweapon1 minortheft1 attacksomeone1 ///
     gangfights1 sellmj1 hitteacher1 hitparent1 hitstudent1 soldharddrugs1 ///
     rape1 strongarmstudents1 strongarmteachers1 strongarmothers1 ///
     mediumtheft1 stoleatschool1 breakin1)
recode anywork1 (1 = 0) (2 = 1)
recode male (2 = 0)
gen white = ethnicity
recode white (2/max = 0)
save `nys1'

* Wave II (1977)
use CASEID V7 V43 V74 V86 V88 V89 V259 V261 V263 V265 V267 V269 V279 V281 ///
    V283 V289 V291 V301 V303 V305 V309 V317 V319 V321 V325 V331 V333 V335 ///
    using "data/ICPSR/08424-0001-Data.dta", clear
mvdecode V*, mv(-1)
rename (V7 V43 V74 V86 V88 V89) ///
    (age2 anywork2 sigotherimport2 goodjobimport2 getmarriedimport2 ///
     havechildrenimport2)
rename (V259 V261 V263 V265 V267 V269 V279 V281 V283 V289 V291 V301 V303 ///
        V305 V309 V317 V319 V321 V325 V331 V333 V335) ///
    (damagefamprop2 damageschoolprop2 damageotherprop2 autotheft2 ///
     majortheft2 buystolen2 carriedweapon2 minortheft2 attacksomeone2 ///
     gangfights2 sellmj2 hitteacher2 hitparent2 hitstudent2 soldharddrugs2 ///
     rape2 strongarmstudents2 strongarmteachers2 strongarmothers2 ///
     mediumtheft2 stoleatschool2 breakin2)
recode anywork2 (1 = 0) (2 = 1)
save `nys2'

* Wave III (1978)
use CASEID V10 V113 V147 V159 V161 V162 V366 V368 V370 V372 V374 V376 V386 ///
    V388 V390 V396 V398 V408 V410 V412 V414 V418 V428 V430 V434 V440 V442 ///
    V444 using "data/ICPSR/08506-0001-Data.dta", clear
mvdecode V*, mv(-1)
rename (V10 V113 V147 V159 V161 V162) ///
    (age3 anywork3 sigotherimport3 goodjobimport3 getmarriedimport3 ///
     havechildrenimport3)
rename (V366 V368 V370 V372 V374 V376 V386 V388 V390 V396 V398 V408 V410 ///
        V412 V414 V418 V428 V430 V434 V440 V442 V444) ///
    (damagefamprop3 damageschoolprop3 damageotherprop3 autotheft3 ///
     majortheft3 buystolen3 carriedweapon3 minortheft3 attacksomeone3 ///
     gangfights3 sellmj3 rape3 hitteacher3 hitparent3 hitstudent3 ///
     soldharddrugs3 strongarmstudents3 strongarmteachers3 strongarmothers3 ///
     mediumtheft3 stoleatschool3 breakin3)
recode anywork3 (1 = 0) (2 = 1)
save `nys3'

* Wave IV (1979)
use CASEID V6 V63 V131 V179 V181 V182 V335 V341 V347 V353 V365 V372 V390 ///
    V395 V402 V419 V434 V452 V455 V463 V471 V481 V505 V514 V525 V538 V544 ///
    V551 using "data/ICPSR/08917-0001-Data.dta", clear
mvdecode V*, mv(-1)
rename (V6 V63 V131 V179 V181 V182) ///
    (age4 anywork4 sigotherimport4 goodjobimport4 getmarriedimport4 ///
     havechildrenimport4)
rename (V335 V341 V347 V353 V365 V372 V390 V395 V402 V419 V434 V452 V455 ///
        V463 V471 V481 V505 V514 V525 V538 V544 V551) ///
    (damagefamprop4 damageschoolprop4 damageotherprop4 autotheft4 ///
     majortheft4 buystolen4 carriedweapon4 minortheft4 attacksomeone4 ///
     gangfights4 sellmj4 rape4 hitteacher4 hitparent4 hitstudent4 ///
     soldharddrugs4 strongarmstudents4 strongarmteachers4 strongarmothers4 ///
     mediumtheft4 stoleatschool4 breakin4)
recode anywork4 (1 = 0) (2 = 1)
save `nys4'

* Wave V (1980)
use CASEID V6 V76 V137 V185 V187 V188 V438 V440 V442 V444 V448 V450 V462 ///
    V464 V466 V472 V476 V486 V488 V490 V492 V496 V508 V510 V514 V520 V522 ///
    V524 using "data/ICPSR/09112-0001-Data.dta", clear
mvdecode V*, mv(-1)
rename (V6 V76 V137 V185 V187 V188) ///
    (age5 anywork5 sigotherimport5 goodjobimport5 getmarriedimport5 ///
     havechildrenimport5)
rename (V438 V440 V442 V444 V448 V450 V462 V464 V466 V472 V476 V486 V488 ///
        V490 V492 V496 V508 V510 V514 V520 V522 V524) ///
    (damagefamprop5 damageschoolprop5 damageotherprop5 autotheft5 ///
     majortheft5 buystolen5 carriedweapon5 minortheft5 attacksomeone5 ///
     gangfights5 sellmj5 rape5 hitteacher5 hitparent5 hitstudent5 ///
     soldharddrugs5 strongarmstudents5 strongarmteachers5 strongarmothers5 ///
     mediumtheft5 stoleatschool5 breakin5)
recode anywork5 (1 = 0) (2 = 1)
save `nys5'

* Wave VI (1983; offense items refer to 1983, employment to 1981-1983)
use CASEID V6 V117 V176 V181 V271 V275 V277 V279 V383 V385 V389 V391 V393 ///
    V395 V399 V401 V403 V409 V413 V419 V421 V423 V425 V427 V429 V435 V443 ///
    V445 V451 V453 V455 using "data/ICPSR/09948-0001-Data.dta", clear
mvdecode V*, mv(-1)
rename (V6 V117 V176 V181 V271 V275 V277 V279) ///
    (age6 job83 job82 job81 goodjobimport6 getmarriedimport6 ///
     sigotherimport6 havechildrenimport6)
rename (V383 V385 V389 V391 V393 V395 V399 V401 V403 V409 V413 V419 V421 ///
        V423 V425 V427 V429 V435 V443 V445 V451 V453 V455) ///
    (damagefamprop6 damageschoolprop6 damageotherprop6 autotheft6 ///
     majortheft6 buystolen6 carriedweapon6 minortheft6 attacksomeone6 ///
     gangfights6 sellmj6 stoleemployer6 rape6 hitteacher6 hitparent6 ///
     hitstudent6 hitcoworker6 soldharddrugs6 strongarmstudents6 ///
     strongarmothers6 mediumtheft6 stoleatschool6 breakin6)
recode job83 job82 job81 (1 = 0) (2 = 1)
* Employed at Wave VI = employed in 1983, or in at least two of 1981-1983
gen anyjobs = job83 + job82 + job81
gen anywork6 = (anyjobs >= 2 | job83 == 1) if !missing(anyjobs)
drop anyjobs
save `nys6'

* Wave VII (1987; offense items refer to 1986, employment to 1984-1986)
use CASEID Y7_7 Y7_107 Y7_187 Y7_210 Y7_333 Y7_337 Y7_339 Y7_341 Y7_450 ///
    Y7_454 Y7_456 Y7_458 Y7_460 Y7_464 Y7_466 Y7_468 Y7_474 Y7_478 Y7_484 ///
    Y7_486 Y7_488 Y7_490 Y7_496 Y7_504 Y7_510 Y7_512 ///
    using "data/ICPSR/06542-0001-Data.dta", clear
mvdecode Y7_*, mv(-1)
rename (Y7_7 Y7_107 Y7_187 Y7_210 Y7_333 Y7_337 Y7_339 Y7_341) ///
    (age7 job86 job85 job84 goodjobimport7 getmarriedimport7 ///
     sigotherimport7 havechildrenimport7)
rename (Y7_450 Y7_454 Y7_456 Y7_458 Y7_460 Y7_464 Y7_466 Y7_468 Y7_474 ///
        Y7_478 Y7_484 Y7_486 Y7_488 Y7_490 Y7_496 Y7_504 Y7_510 Y7_512) ///
    (damagefamprop7 damageotherprop7 autotheft7 majortheft7 buystolen7 ///
     carriedweapon7 minortheft7 attacksomeone7 gangfights7 sellmj7 ///
     stoleemployer7 rape7 hitparent7 hitcoworker7 soldharddrugs7 ///
     strongarmothers7 mediumtheft7 breakin7)
recode job86 job85 job84 (1 = 0) (2 = 1)
* Employed at Wave VII = employed in 1986, or in at least two of 1984-1986
gen anyjobs = job86 + job85 + job84
gen anywork7 = (anyjobs >= 2 | job86 == 1) if !missing(anyjobs)
drop anyjobs
save `nys7'

* Combine waves (one row per respondent)
use `nys1', clear
forvalues w = 2/7 {
    merge 1:1 CASEID using `nys`w'', nogenerate
}

* Top-code each offense frequency item at 10
foreach v of varlist damagefamprop? damageschoolprop? damageotherprop? ///
    autotheft? majortheft? buystolen? carriedweapon? minortheft? ///
    attacksomeone? gangfights? sellmj? hitteacher? hitparent? hitstudent? ///
    soldharddrugs? rape? strongarmstudents? strongarmteachers? ///
    strongarmothers? mediumtheft? stoleatschool? breakin? stoleemployer? ///
    hitcoworker? {
    replace `v' = 10 if `v' > 10 & !missing(`v')
}

* Total delinquency by wave (missing if any item is missing)
forvalues w = 1/5 {
    if `w' == 2 continue
    gen totaldel`w' = damagefamprop`w' + damageschoolprop`w' + ///
        damageotherprop`w' + autotheft`w' + majortheft`w' + buystolen`w' + ///
        carriedweapon`w' + minortheft`w' + attacksomeone`w' + gangfights`w' + ///
        sellmj`w' + hitteacher`w' + hitparent`w' + hitstudent`w' + ///
        soldharddrugs`w' + rape`w' + strongarmstudents`w' + ///
        strongarmteachers`w' + strongarmothers`w' + mediumtheft`w' + breakin`w'
}
* Wave II: the three property-damage items are combined and treated as 0
* when not asked of a respondent who answered the other items
gen damageprop2 = damagefamprop2 + damageschoolprop2 + damageotherprop2
replace damageprop2 = 0 if missing(damageprop2) & !missing(buystolen2)
gen totaldel2 = damageprop2 + autotheft2 + majortheft2 + buystolen2 + ///
    carriedweapon2 + minortheft2 + attacksomeone2 + gangfights2 + sellmj2 + ///
    hitteacher2 + hitparent2 + hitstudent2 + soldharddrugs2 + rape2 + ///
    strongarmstudents2 + strongarmteachers2 + strongarmothers2 + ///
    mediumtheft2 + stoleatschool2 + breakin2
gen totaldel6 = damagefamprop6 + damageschoolprop6 + damageotherprop6 + ///
    autotheft6 + majortheft6 + buystolen6 + carriedweapon6 + minortheft6 + ///
    attacksomeone6 + gangfights6 + sellmj6 + hitteacher6 + hitparent6 + ///
    hitstudent6 + soldharddrugs6 + rape6 + strongarmstudents6 + ///
    strongarmothers6 + mediumtheft6 + breakin6 + hitcoworker6
gen totaldel7 = damagefamprop7 + damageotherprop7 + autotheft7 + ///
    majortheft7 + buystolen7 + carriedweapon7 + minortheft7 + ///
    attacksomeone7 + gangfights7 + sellmj7 + hitparent7 + soldharddrugs7 + ///
    rape7 + strongarmothers7 + mediumtheft7 + breakin7 + stoleemployer7 + ///
    hitcoworker7

* Stack to one row per respondent per wave
keep CASEID ethnicity male white age? anywork? totaldel? goodjobimport? ///
    getmarriedimport? sigotherimport? havechildrenimport?
reshape long age anywork totaldel goodjobimport getmarriedimport ///
    sigotherimport havechildrenimport, i(CASEID) j(wave)
egen values = rowmean(goodjobimport getmarriedimport sigotherimport ///
    havechildrenimport)
bysort CASEID: egen nvalues = count(values)
replace totaldel = . if nvalues < 4
drop nvalues
label variable totaldel "Total self-reported delinquency (items top-coded at 10)"
label variable anywork  "Any job in the past year (1 = yes)"
label variable values   "Prosocial values (mean of four importance items)"
label variable ethnicity "SEX (1 = male, 2 = female); see note above"
label variable male     "ETHNICITY (1 = Anglo, 0 = Black, 3+ = other); see note above"
sort CASEID wave
save "data/Age_and_Employment_data.dta", replace

* --------------------------------------------------------------------------
* 0b. G.R.E.A.T. (Part 5, longitudinal student data)
*   peerdel  = mean of 15 items on how many friends engaged in each
*              behavior (none of them = 0 ... all of them = 4); all items
*              required
*   peernorm1 = Wave 1 peerdel divided by its standard deviation
*   delinquency = sum of 18 self-reported offense/substance-use frequency
*              items (times in the past six months), each top-coded at 5;
*              all items required; "989 or more" and non-substantive codes
*              treated as missing
*   excite   = "Excitement is more important than security" (Wave 1, 1-5)
*   selfcontrol = sum of 8 impulsivity/risk-seeking items (Wave 2, 1-5)
* --------------------------------------------------------------------------
use "data/ICPSR/03337-0005-Data.dta", clear

* Peer delinquency, Waves 1 and 2
foreach w in 1 2 {
    local fr V`w'119
    forvalues i = 121/134 {
        local fr `fr' V`w'`i'
    }
    foreach v of local fr {
        replace `v' = . if !inrange(`v', 1, 5)
    }
    egen nmiss = rowmiss(`fr')
    egen peerdel`w' = rowmean(`fr')
    replace peerdel`w' = peerdel`w' - 1
    replace peerdel`w' = . if nmiss > 0
    drop nmiss
}
quietly summarize peerdel1
gen peernorm1 = peerdel1/r(sd)

* Delinquency, Wave 2
gen delinquency2 = 0
foreach i in 140 142 144 148 150 152 154 156 158 160 162 164 166 168 170 ///
    172 174 180 {
    replace V2`i' = . if V2`i' >= 990
    replace V2`i' = 5 if V2`i' > 5 & !missing(V2`i')
    replace delinquency2 = delinquency2 + V2`i'
}

* Excitement, Wave 1
gen excite = V1043 if inrange(V1043, 1, 5)

* Self-control, Wave 2
gen selfcontrol2 = 0
forvalues i = 36/43 {
    replace V20`i' = . if !inrange(V20`i', 1, 5)
    replace selfcontrol2 = selfcontrol2 + V20`i'
}

preserve
keep V301 peerdel1 peernorm1 excite delinquency2
label variable peernorm1    "Wave 1 deviant peer association (peerdel1/SD)"
label variable delinquency2 "Wave 2 self-reported delinquency"
label variable excite       "Excitement more important than security (1-5)"
save "data/GREAT_Test_data.dta", replace
restore

keep V301 peerdel2 delinquency2 selfcontrol2
rename (peerdel2 delinquency2 selfcontrol2) (peerdel delinquency selfcontrol)
gen wave = 2
save "data/GREAT_Peers_SC.dta", replace


* ==========================================================================
* SECTION 2: Simulated data with no influential cases (Table 1, Figure 1)
* ==========================================================================
clear
set seed 1985
set obs 1000
gen x1 = rnormal(0, 1)
gen x2 = rnormal(0, 1)
gen e  = rnormal(0, 1)
gen y  = 0 + .5*x1 + .5*x2 + .15*(x1*x2) + e

regress y c.x1##c.x2
scalar s2_b  = _b[c.x1#c.x2]
scalar s2_se = _se[c.x1#c.x2]

* Traditional bootstrap SE (full-size resamples)
bootstrap bint = _b[c.x1#c.x2], reps(1000) seed(5712): regress y c.x1##c.x2
scalar s2_seboot = _se[bint]

regress y c.x1##c.x2, ///
    vce(bootstrap, dots seed(5712) rep(10000) size(100) ///
    saving("output/Section2_BootReps", replace))

use "output/Section2_BootReps.dta", clear
rename _bs_3 bob
sum bob
scalar s2_mean = r(mean)
_pctile bob, p(50)
scalar s2_median = r(r1)
gen pos = (bob > 0)
sum pos
scalar s2_prop = r(mean)
di "=============================================="
di "SECTION 2 (no influential cases; Table 1)"
di "Single model:             b = " %7.3f s2_b "  (SE = " %5.3f s2_se ")"
di "BoB mean:                 " %7.3f s2_mean "  p = " %5.3f 2*normal(-abs(s2_mean/s2_seboot))
di "BoB median:               " %7.3f s2_median
di "Traditional bootstrap SE: " %7.3f s2_seboot
di "Proportion positive:      " %5.2f s2_prop
di "Dissimilarity:            " %7.3f abs(s2_mean - s2_b)

* --- Figure 1 ---
quietly twoway__histogram_gen bob, density gen(hh xx, replace)
quietly sum hh
local ym = r(max)*1.05
twoway (histogram bob, density color(gs12) lcolor(white)) ///
    (pci 0 `=s2_b' `ym' `=s2_b', lpattern(solid) `LN') ///
    (pci 0 `=s2_mean' `ym' `=s2_mean', lpattern(dash) `LN') ///
    , title("Figure 1. Distribution of Bag-of-Bootstraps Estimates (No Influential Cases)", size(medsmall)) ///
    xtitle("Interaction coefficient (b{sub:3})") ytitle("Density") ///
    note("Solid line = single-model estimate; dashed line = bag-of-bootstraps mean." ///
         "k = 10,000, b{sub:n} = 100.") legend(off) `GR'
graph export "output/Figure1.png", replace width(3000)


* ==========================================================================
* SECTION 3.1: Type I error simulation (Table 2, Figure 2)
* ==========================================================================
clear
set seed 12345
set obs 1000
gen x1 = rnormal(0, 1)
gen x2 = rnormal(0, 1)
gen e  = rnormal(0, 1)
gen y  = 0 + 1*x1 + 1*x2 + 0*(x1*x2) + e
gen obsid = _n

* No influential cases
regress y c.x1##c.x2
scalar b_noinfl = _b[c.x1#c.x2]

* Two influential cases (x values overwritten; y unchanged)
replace x1 = 3 in 499
replace x2 = 3 in 499
replace x1 = 4 in 500
replace x2 = 4 in 500

regress y c.x1##c.x2
scalar b_infl  = _b[c.x1#c.x2]
scalar se_infl = _se[c.x1#c.x2]

* Traditional bootstrap SE (full-size resamples)
bootstrap bint = _b[c.x1#c.x2], reps(1000) seed(5712): regress y c.x1##c.x2
scalar se_boot = _se[bint]

* Influential cases excluded
regress y c.x1##c.x2 if !inlist(obsid, 499, 500)
scalar b_excl = _b[c.x1#c.x2]

* DFBETAS for the interaction (leave-one-out)
quietly regress y c.x1##c.x2
scalar b_ols  = _b[c.x1#c.x2]
scalar se_ols = _se[c.x1#c.x2]
gen dfbeta_int = .
forvalues i = 1/1000 {
    quietly regress y c.x1##c.x2 if obsid != `i'
    quietly replace dfbeta_int = (b_ols - _b[c.x1#c.x2]) / se_ols if obsid == `i'
}
count if abs(dfbeta_int) > 2/sqrt(1000)
di "Cases exceeding 2/sqrt(N): " r(N) " of 1000"
gsort -dfbeta_int
list obsid x1 x2 dfbeta_int in 1/10, clean noobs sep(0)
gsort dfbeta_int
list obsid x1 x2 dfbeta_int in 1/10, clean noobs sep(0)

* Bag-of-bootstraps (k = 10,000, bn = 100)
regress y c.x1##c.x2, ///
    vce(bootstrap, dots seed(5712) rep(10000) size(100) ///
    saving("output/Section3_1_BootReps", replace))

use "output/Section3_1_BootReps.dta", clear
rename _bs_3 bob
sum bob
scalar bob_mean = r(mean)
_pctile bob, p(50)
scalar bob_median = r(r1)
gen neg = (bob < 0)
sum neg
scalar prop_neg = r(mean)

di "=============================================="
di "SECTION 3.1 (Type I error)"
di "No influential cases:     b = " %7.3f b_noinfl
di "With influential cases:   b = " %7.3f b_infl "  (SE = " %5.3f se_infl ")"
di "Influential cases excl.:  b = " %7.3f b_excl
di "BoB mean:                 " %7.3f bob_mean "  p = " %5.3f 2*normal(-abs(bob_mean/se_boot))
di "BoB median:               " %7.3f bob_median
di "Traditional bootstrap SE: " %7.3f se_boot
di "Proportion negative:      " %5.2f prop_neg
di "Dissimilarity:            " %7.3f abs(bob_mean - b_infl)
di "=============================================="

* --- Figure 2 ---
quietly twoway__histogram_gen bob, density gen(hh xx, replace)
quietly sum hh
local ym = r(max)*1.05
twoway (histogram bob, density color(gs12) lcolor(white)) ///
    (pci 0 `=b_noinfl' `ym' `=b_noinfl', lpattern(solid) `LN') ///
    (pci 0 `=b_excl' `ym' `=b_excl', lpattern(longdash_dot) `LN') ///
    (pci 0 `=b_infl' `ym' `=b_infl', lpattern(dot) `LN') ///
    (pci 0 `=bob_mean' `ym' `=bob_mean', lpattern(dash) `LN') ///
    , title("Figure 2. Bag-of-Bootstraps Estimates: Type I Error Simulation", size(medsmall)) ///
    xtitle("Interaction coefficient (b{sub:3})") ytitle("Density") ///
    note("Solid = pre-outlier estimate; long-dash-dot = estimate excluding the two influential cases;" ///
         "dotted = estimate with influential cases; dashed = bag-of-bootstraps mean." ///
         "The pre-outlier and excluding estimates are nearly identical, so their lines overlap.") legend(off) `GR'
graph export "output/Figure2.png", replace width(3000)


* ==========================================================================
* SECTION 3.2: GSS, own education x mother's education -> happiness (Table 3)
* Logit; unmarried respondents; pooled two-year waves 1994/96-2014/16
* ==========================================================================
use "data/GSS_Happy.dta", clear
rename *, lower
keep if inlist(marital, 2, 3, 4, 5)

gen wave = ""
replace wave = "1994/96" if inlist(year, 1994, 1996)
replace wave = "1998/00" if inlist(year, 1998, 2000)
replace wave = "2002/04" if inlist(year, 2002, 2004)
replace wave = "2006/08" if inlist(year, 2006, 2008)
replace wave = "2010/12" if inlist(year, 2010, 2012)
replace wave = "2014/16" if inlist(year, 2014, 2016)
keep if wave != ""

gen veryhappy = 1 if happy == 1
replace veryhappy = 0 if inlist(happy, 2, 3)
gen r_ed  = educ   if inrange(educ, 0, 20)
gen ma_ed = maeduc if inrange(maeduc, 0, 20)
keep if !missing(veryhappy, r_ed, ma_ed)

* Interaction and BoB proportion by wave (Table 3, Panel A)
levelsof wave, local(waves)
foreach w of local waves {
    preserve
    keep if wave == "`w'"
    quietly count
    local N = r(N)
    local bn = min(round(`N'^(2/3)), 100)
    quietly logit veryhappy c.r_ed##c.ma_ed
    local b  = _b[c.r_ed#c.ma_ed]
    local se = _se[c.r_ed#c.ma_ed]
    quietly logit veryhappy c.r_ed##c.ma_ed, ///
        vce(bootstrap, seed(12345) rep(10000) size(`bn') ///
        saving("output/Section3_2_wave", replace))
    use "output/Section3_2_wave.dta", clear
    rename _bs_3 bob
    gen pos = (bob > 0) if !missing(bob) & abs(bob) <= 20
    quietly sum pos
    di "`w': b = " %7.3f `b' "  SE = " %6.3f `se' ///
       "  p = " %5.3f 2*normal(-abs(`b'/`se')) "  N = `N'" ///
       "  proportion b > 0 = " %4.2f r(mean)
    restore
}

* Focus wave: 1998/2000 (Table 3, Panel B)
keep if wave == "1998/00"
count
local N = r(N)
gen obsid = _n

logit veryhappy c.r_ed##c.ma_ed
scalar b_full  = _b[c.r_ed#c.ma_ed]
scalar se_full = _se[c.r_ed#c.ma_ed]

logit veryhappy c.r_ed##c.ma_ed, vce(bootstrap, seed(12345) rep(1000))
scalar se_boot = _se[c.r_ed#c.ma_ed]

* DFBETAS (exact leave-one-out) and case deletion
gen dfb_int = .
forvalues i = 1/`N' {
    quietly logit veryhappy c.r_ed##c.ma_ed if obsid != `i'
    quietly replace dfb_int = (b_full - _b[c.r_ed#c.ma_ed])/se_full if obsid == `i'
}
gen absdfb = abs(dfb_int)
count if absdfb > 2/sqrt(`N')
di "Cases exceeding 2/sqrt(N): " r(N) " of `N'"
gsort -absdfb
gen rank_dfb = _n
foreach k in 1 5 10 {
    quietly logit veryhappy c.r_ed##c.ma_ed if rank_dfb > `k'
    di "Delete top `k': b = " %7.3f _b[c.r_ed#c.ma_ed] ///
       "  p = " %5.3f 2*normal(-abs(_b[c.r_ed#c.ma_ed]/_se[c.r_ed#c.ma_ed]))
}
quietly logit veryhappy c.r_ed##c.ma_ed if absdfb <= 2/sqrt(`N')
di "Delete all flagged: b = " %7.3f _b[c.r_ed#c.ma_ed] ///
   "  p = " %5.3f 2*normal(-abs(_b[c.r_ed#c.ma_ed]/_se[c.r_ed#c.ma_ed]))

* Bag-of-bootstraps: bn = min(N^(2/3), 100), k = 10,000
local bn = min(round(`N'^(2/3)), 100)
sort obsid
logit veryhappy c.r_ed##c.ma_ed, ///
    vce(bootstrap, dots(100) seed(12345) rep(10000) size(`bn') ///
    saving("output/Section3_2_BootReps", replace))

use "output/Section3_2_BootReps.dta", clear
rename _bs_3 bob
gen extreme = (abs(bob) > 20) if !missing(bob)
count if missing(bob)
count if extreme == 1
sum bob if extreme == 0
scalar bob_mean = r(mean)
_pctile bob if extreme == 0, p(50)
scalar bob_median = r(r1)
gen pos = (bob > 0) if extreme == 0
sum pos

di "=============================================="
di "SECTION 3.2 (1998/2000; bn = `bn')"
di "Full-sample b:            " %7.3f b_full "  (SE = " %5.3f se_full ")"
di "Traditional bootstrap SE: " %7.3f se_boot
di "BoB mean:                 " %7.3f bob_mean "  p = " %5.3f 2*normal(-abs(bob_mean/se_boot))
di "BoB median:               " %7.3f bob_median "  p = " %5.3f 2*normal(-abs(bob_median/se_boot))
di "Proportion positive:      " %5.2f r(mean)
di "=============================================="


* ==========================================================================
* SECTION 3.3: NYS, employment x age -> delinquency (Table 4, Footnote 10)
* Poisson; controls: male, white, values, wave
* ==========================================================================
use "data/Age_and_Employment_data.dta", clear

* In this file, the variable named "male" holds ethnicity and the
* variable named "ethnicity" holds sex; corrected versions:
rename white white_wrong
gen white = male
recode white 2/max = 0
rename male male_wrong
gen male = ethnicity
recode male 2/max = 0

keep if !missing(totaldel, anywork, age, male, white, values, wave)
count
egen tagid = tag(CASEID)
count if tagid
gen long obsid = _n

* Full-sample model
poisson totaldel i.anywork##c.age male white values i.wave, vce(robust)
scalar b_full  = _b[1.anywork#c.age]
scalar se_full = _se[1.anywork#c.age]

* Traditional bootstrap SE
bootstrap bint = _b[1.anywork#c.age], reps(1000) seed(5712) ///
    reject(e(converged) == 0): ///
    poisson totaldel i.anywork##c.age male white values i.wave
scalar se_boot = _se[bint]

* Bag-of-bootstraps (k = 10,000, bn = 100)
preserve
bootstrap bint = _b[1.anywork#c.age], reps(10000) size(100) seed(5712) ///
    reject(e(converged) == 0) saving("output/Section3_3_BootReps", replace): ///
    poisson totaldel i.anywork##c.age male white values i.wave, iterate(50)
use "output/Section3_3_BootReps", clear
count if missing(bint)
sum bint
scalar bob_mean = r(mean)
_pctile bint, p(50)
scalar bob_median = r(r1)
gen neg = (bint < 0) if !missing(bint)
sum neg
di "=============================================="
di "SECTION 3.3 (NYS)"
di "Full-sample b:            " %7.3f b_full "  (robust SE = " %5.3f se_full ///
   ", p = " %5.3f 2*normal(-abs(b_full/se_full)) ")"
di "Traditional bootstrap SE: " %7.3f se_boot
di "BoB mean:                 " %7.3f bob_mean "  p = " %5.3f 2*normal(-abs(bob_mean/se_boot))
di "BoB median:               " %7.3f bob_median
di "Proportion negative:      " %5.2f r(mean)
di "Dissimilarity:            " %7.3f abs(bob_mean - b_full)
di "=============================================="
restore

* DFBETAS (exact leave-one-out, scaled by the model-based SE)
quietly poisson totaldel i.anywork##c.age male white values i.wave
scalar b_all  = _b[1.anywork#c.age]
scalar se_all = _se[1.anywork#c.age]
matrix B0 = e(b)
gen double dfbeta_int = .
local N = _N
forvalues i = 1/`N' {
    quietly poisson totaldel i.anywork##c.age male white values i.wave ///
        if obsid != `i', from(B0)
    quietly replace dfbeta_int = (b_all - _b[1.anywork#c.age]) / se_all in `i'
}
gen byte flag = abs(dfbeta_int) > 2/sqrt(`N')
count if flag
di "Observations exceeding 2/sqrt(N): " r(N) " of `N'"
egen tagflag = tag(CASEID) if flag
count if tagflag == 1
di "Respondents with at least one flagged observation: " r(N)

* Case deletion (robust SEs)
gen double absdfb = abs(dfbeta_int)
gsort -absdfb
gen byte top10_obs = (_n <= 10)
sort obsid
quietly poisson totaldel i.anywork##c.age male white values i.wave if !top10_obs, vce(robust)
di "Excluding 10 most influential observations: b = " %7.3f _b[1.anywork#c.age]
quietly poisson totaldel i.anywork##c.age male white values i.wave if !flag, vce(robust)
di "Excluding all flagged observations:         b = " %7.3f _b[1.anywork#c.age]

bysort CASEID: egen double sumdfb = total(dfbeta_int)
gen double abssum = abs(sumdfb)
preserve
    keep if tagid
    gsort -abssum
    gen rank_sum = _n
    keep CASEID rank_sum
    tempfile ranksum
    save `ranksum'
restore
merge m:1 CASEID using `ranksum', nogen
quietly poisson totaldel i.anywork##c.age male white values i.wave if rank_sum > 10, vce(robust)
di "Excluding 10 most influential respondents:  b = " %7.3f _b[1.anywork#c.age]

* Leave-one-person-out check (Footnote 10)
preserve
    keep if tagid
    keep CASEID rank_sum
    tempfile people
    save `people'
restore
levelsof CASEID, local(ids)
tempname H
postfile `H' double CASEID double dfb_person using "output/Section3_3_LOPO.dta", replace
foreach p of local ids {
    quietly poisson totaldel i.anywork##c.age male white values i.wave ///
        if CASEID != `p', from(B0)
    post `H' (`p') ((b_all - _b[1.anywork#c.age]) / se_all)
}
postclose `H'
preserve
    use "output/Section3_3_LOPO.dta", clear
    gen double absp = abs(dfb_person)
    gsort -absp
    gen rank_lopo = _n
    merge 1:1 CASEID using `people', keepusing(rank_sum) nogen
    sort rank_lopo
    list CASEID rank_lopo rank_sum in 1/10, noobs sep(0)
restore


* ==========================================================================
* SECTION 4.1: Type II error simulation (Table 5, Figure 3)
* ==========================================================================
clear
set seed 1234
set obs 1000
gen x1 = rnormal(0,1)
gen x2 = rnormal(0,1)
gen eps = rnormal(0,1)
gen y = 0 + .5*x1 + .5*x2 + .30*x1*x2 + eps
gen obsid = _n

* No influential cases
regress y c.x1##c.x2, vce(robust)
scalar b_pre = _b[c.x1#c.x2]

* Two influential cases
replace x1 = 3.9 in 999
replace x2 = 4.0 in 999
replace x1 = 3.9 in 1000
replace x2 = 4.0 in 1000

regress y c.x1##c.x2, vce(robust)
scalar b_infl = _b[c.x1#c.x2]

* Traditional bootstrap SE
bootstrap bint = _b[c.x1#c.x2], reps(1000) seed(9999): regress y c.x1##c.x2
scalar se_boot = _se[bint]

* Influential cases excluded
regress y c.x1##c.x2 if !inlist(obsid, 999, 1000), vce(robust)
scalar b_excl = _b[c.x1#c.x2]

* DFBETAS and case deletion
quietly regress y c.x1##c.x2
dfbeta c.x1#c.x2, stub(dfb_)
count if abs(dfb_1) > 2/sqrt(1000)
di "Cases exceeding 2/sqrt(N): " r(N) " of 1000"
gsort -dfb_1
list obsid x1 x2 dfb_1 in 1/10, clean noobs sep(0)
gsort dfb_1
list obsid x1 x2 dfb_1 in 1/10, clean noobs sep(0)
regress y c.x1##c.x2 if obsid != 999, vce(robust)
regress y c.x1##c.x2 if obsid != 1000, vce(robust)
regress y c.x1##c.x2 if abs(dfb_1) <= 2/sqrt(1000), vce(robust)

* Bag-of-bootstraps (k = 10,000, bn = 100)
regress y c.x1##c.x2, ///
    vce(bootstrap, dots seed(9999) rep(10000) size(100) ///
    saving("output/Section4_1_BootReps", replace))

use "output/Section4_1_BootReps.dta", clear
rename _bs_3 bob
sum bob
scalar bob_mean = r(mean)
_pctile bob, p(50)
scalar bob_median = r(r1)
gen pos = (bob > 0)
sum pos

di "=============================================="
di "SECTION 4.1 (Type II error)"
di "No influential cases:     b = " %7.3f b_pre
di "With influential cases:   b = " %7.3f b_infl
di "Influential cases excl.:  b = " %7.3f b_excl
di "BoB mean:                 " %7.3f bob_mean "  p = " %5.3f 2*normal(-abs(bob_mean/se_boot))
di "BoB median:               " %7.3f bob_median
di "Traditional bootstrap SE: " %7.3f se_boot
di "Proportion positive:      " %5.2f r(mean)
di "Dissimilarity:            " %7.3f abs(bob_mean - b_infl)
di "=============================================="

* --- Figure 3 ---
quietly twoway__histogram_gen bob, density gen(hh xx, replace)
quietly sum hh
local ym = r(max)*1.05
twoway (histogram bob, density color(gs12) lcolor(white)) ///
    (pci 0 `=b_pre' `ym' `=b_pre', lpattern(solid) `LN') ///
    (pci 0 `=b_excl' `ym' `=b_excl', lpattern(longdash_dot) `LN') ///
    (pci 0 `=b_infl' `ym' `=b_infl', lpattern(dot) `LN') ///
    (pci 0 `=bob_mean' `ym' `=bob_mean', lpattern(dash) `LN') ///
    , title("Figure 3. Bag-of-Bootstraps Estimates: Type II Error Simulation", size(medsmall)) ///
    xtitle("Interaction coefficient (b{sub:3})") ytitle("Density") ///
    note("Solid = pre-outlier estimate; long-dash-dot = estimate excluding the two influential cases;" ///
         "dotted = estimate with influential cases; dashed = bag-of-bootstraps mean." ///
         "The pre-outlier and excluding estimates are nearly identical, so their lines overlap.") legend(off) `GR'
graph export "output/Figure3.png", replace width(3000)


* ==========================================================================
* SECTION 4.2: G.R.E.A.T., deviant peers x excitement -> delinquency (Table 6)
* Poisson
* ==========================================================================
use "data/GREAT_Test_data.dta", clear
keep if !missing(peernorm1, excite, delinquency2)
count
local N = r(N)
gen long obsid = _n

poisson delinquency2 c.peernorm1##c.excite, vce(robust)
scalar b_full = _b[c.peernorm1#c.excite]

* Traditional bootstrap SE (full-size resamples)
bootstrap bint = _b[c.peernorm1#c.excite], reps(1000) seed(5712) ///
    reject(e(converged) == 0): ///
    poisson delinquency2 c.peernorm1##c.excite, iterate(100)
scalar se_boot = _se[bint]

* Bag-of-bootstraps (k = 10,000, bn = 100)
preserve
poisson delinquency2 c.peernorm1##c.excite, ///
    vce(bootstrap, dots seed(5712) rep(10000) size(100) ///
    saving("output/Section4_2_BootReps", replace))
use "output/Section4_2_BootReps.dta", clear
rename _bs_3 bob
sum bob
scalar bob_mean = r(mean)
_pctile bob, p(50)
scalar bob_median = r(r1)
gen neg = (bob < 0)
sum neg
di "=============================================="
di "SECTION 4.2 (G.R.E.A.T.)"
di "Full-sample b:   " %7.3f b_full
di "BoB mean:        " %7.3f bob_mean "  p = " %6.4f 2*normal(-abs(bob_mean/se_boot))
di "Trad. boot SE:   " %7.3f se_boot
di "BoB median:      " %7.3f bob_median
di "Prop. negative:  " %5.2f r(mean)
di "Dissimilarity:   " %7.3f abs(bob_mean - b_full)
di "=============================================="
restore

* DFBETAS (exact leave-one-out, scaled by the model-based SE)
quietly poisson delinquency2 c.peernorm1##c.excite
scalar b0  = _b[c.peernorm1#c.excite]
scalar se0 = _se[c.peernorm1#c.excite]
gen double dfb = .
forvalues i = 1/`N' {
    quietly poisson delinquency2 c.peernorm1##c.excite if obsid != `i', iterate(100)
    quietly replace dfb = (b0 - _b[c.peernorm1#c.excite])/se0 in `i'
}
gen double absdfb = abs(dfb)
scalar thresh = 2/sqrt(`N')
count if absdfb > thresh
local nflag = r(N)
di "Cases exceeding 2/sqrt(N): `nflag' of `N'"
gsort -absdfb
gen rank = _n
list peernorm1 excite delinquency2 dfb in 1/10, clean noobs
count if rank <= 10 & peernorm1 > 6
di "Extreme cases (peernorm1 > 6) among the ten most influential: " r(N)

* Case deletion (robust SEs)
foreach k in 1 5 10 {
    quietly poisson delinquency2 c.peernorm1##c.excite if rank > `k', vce(robust)
    di "Delete top `k': b = " %7.3f _b[c.peernorm1#c.excite]
}
quietly poisson delinquency2 c.peernorm1##c.excite if peernorm1 <= 6, vce(robust)
di "Delete the five extreme cases (peernorm1 > 6): b = " %7.3f _b[c.peernorm1#c.excite]
quietly poisson delinquency2 c.peernorm1##c.excite if absdfb <= thresh, vce(robust)
di "Delete all flagged (`nflag'): b = " %7.3f _b[c.peernorm1#c.excite]


* ==========================================================================
* SECTION 4.3: GSS, education x income -> self-rated health (Table 7)
* OLS with robust SEs; five pooled two-year waves, 1994-2012
* ==========================================================================
use "data/health_trimmed.dta", clear
keep if !missing(rr_health, reduc, loginc)

* Table 7, Panel A: by wave
foreach yr in 9496 9800 0204 0608 1012 {
    quietly regress rr_health c.reduc##c.loginc if year`yr' == 1, vce(robust)
    di "Wave `yr': b = " %7.3f _b[c.reduc#c.loginc] "  SE = " %6.3f _se[c.reduc#c.loginc] ///
       "  p = " %5.3f 2*ttail(e(df_r), abs(_b[c.reduc#c.loginc]/_se[c.reduc#c.loginc])) ///
       "  N = " e(N)
}

* Focus wave: 2010/2012 (Table 7, Panel B)
keep if year1012 == 1
count
local N = r(N)
gen obsid = _n

regress rr_health c.reduc##c.loginc, vce(robust)
scalar b_full  = _b[c.reduc#c.loginc]
scalar se_full = _se[c.reduc#c.loginc]

regress rr_health c.reduc##c.loginc, vce(bootstrap, seed(1234) rep(1000))
scalar se_boot = _se[c.reduc#c.loginc]

* DFBETAS and case deletion
quietly regress rr_health c.reduc##c.loginc
dfbeta c.reduc#c.loginc, stub(dfb_)
gen absdfb = abs(dfb_1)
count if absdfb > 2/sqrt(`N')
di "Cases exceeding 2/sqrt(N): " r(N) " of `N'"
gsort -absdfb
gen rank_dfb = _n
quietly regress rr_health c.reduc##c.loginc if rank_dfb > 10, vce(robust)
di "Delete top 10: b = " %7.3f _b[c.reduc#c.loginc]
quietly regress rr_health c.reduc##c.loginc if absdfb <= 2/sqrt(`N'), vce(robust)
di "Delete all flagged: b = " %7.3f _b[c.reduc#c.loginc]

* Bag-of-bootstraps (k = 10,000, bn = 100)
sort obsid
regress rr_health c.reduc##c.loginc, ///
    vce(bootstrap, dots(100) seed(1234) rep(10000) size(100) ///
    saving("output/Section4_3_BootReps", replace))
use "output/Section4_3_BootReps.dta", clear
rename _bs_3 bob
sum bob
scalar bob_mean = r(mean)
_pctile bob, p(50)
scalar bob_median = r(r1)
gen neg = (bob < 0) if !missing(bob)
sum neg

di "=============================================="
di "SECTION 4.3 (GSS 2010/2012; N = `N')"
di "Full-sample b:            " %7.3f b_full "  (robust SE = " %5.3f se_full ")"
di "Traditional bootstrap SE: " %7.3f se_boot
di "BoB mean:                 " %7.3f bob_mean "  p = " %5.3f 2*normal(-abs(bob_mean/se_boot))
di "BoB median:               " %7.3f bob_median
di "Proportion negative:      " %5.2f r(mean)
di "=============================================="


* ==========================================================================
* SECTION 5: Stable interactions (Tables 8 and 9, Footnote 11)
* ==========================================================================
capture program drop bobrun
program define bobrun
    syntax , label(string) model(string) term(string) [cond(string)]
    preserve
    if "`cond'" != "" keep if `cond'
    quietly `model'
    keep if e(sample)
    local N  = e(N)
    local b  = _b[`term']
    local se = _se[`term']
    if e(df_r) < . local p = 2*ttail(e(df_r), abs(`b'/`se'))
    else           local p = 2*normal(-abs(`b'/`se'))
    quietly bootstrap bint = _b[`term'], reps(1000) seed(1234): `model'
    local seb = _se[bint]
    quietly bootstrap bint = _b[`term'], reps(10000) size(100) seed(1234) ///
        saving("output/bob_tmp", replace): `model'
    use "output/bob_tmp", clear
    quietly sum bint
    local mean = r(mean)
    _pctile bint, p(50)
    local med = r(r1)
    gen same = (sign(bint) == sign(`b')) if !missing(bint)
    quietly sum same
    di _n "`label'"
    di "  N = `N';  b = " %7.3f `b' " (SE = " %5.3f `se' ", p = " %5.3f `p' ")"
    di "  Traditional bootstrap SE = " %5.3f `seb'
    di "  BoB mean = " %7.3f `mean' " (p = " %5.3f 2*normal(-abs(`mean'/`seb')) ///
       ");  median = " %7.3f `med' ";  proportion same direction = " %4.2f r(mean)
    restore
end

capture program drop dfbols
program define dfbols
    syntax , label(string) model(string) term(string) [cond(string)]
    preserve
    if "`cond'" != "" keep if `cond'
    quietly `model'
    keep if e(sample)
    local N = e(N)
    quietly `model'
    dfbeta `term', stub(dfbx_)
    gen absd = abs(dfbx_1)
    quietly count if absd > 2/sqrt(`N')
    local nflag = r(N)
    quietly sum absd
    di "`label': flagged `nflag' of `N', max |DFBETAS| = " %5.3f r(max)
    restore
end

* --- GSS models ---
use "data/GSS_Data_Stable.dta", clear

* Table 8, Panel A: gender x education -> log income, by wave
foreach yr in 9496 9800 0204 0608 1012 {
    bobrun, label("Table 8A: gender x education -> log income, wave `yr'") ///
        cond(year`yr' == 1) ///
        model(regress loginc c.reduc##c.male) term(c.reduc#c.male)
}

* Table 8, Panel B: liberalism x education -> views on climate change
bobrun, label("Table 8B: liberalism x education -> climate change") ///
    cond(!missing(climatechange)) ///
    model(regress climatechange c.liberalism##c.reduc) term(c.liberalism#c.reduc)

* Table 9: gender x education -> job satisfaction
bobrun, label("Table 9: gender x education -> job satisfaction") ///
    model(regress jobsatis c.reduc##c.male) term(c.reduc#c.male)

* Footnote 11: DFBETAS for the GSS models
foreach yr in 9496 9800 0204 0608 1012 {
    dfbols, label("8A wave `yr'") cond(year`yr' == 1) ///
        model(regress loginc c.reduc##c.male) term(c.reduc#c.male)
}
dfbols, label("8B climate change") cond(!missing(climatechange)) ///
    model(regress climatechange c.liberalism##c.reduc) term(c.liberalism#c.reduc)
dfbols, label("Table 9 job satisfaction") ///
    model(regress jobsatis c.reduc##c.male) term(c.reduc#c.male)

* --- G.R.E.A.T. model: peers x self-control -> delinquency (wave 2) ---
use "data/GREAT_Peers_SC.dta", clear
keep if wave == 2
keep if !missing(delinquency, peerdel, selfcontrol)
local N = _N
gen obsid = _n

poisson delinquency c.peerdel##c.selfcontrol, vce(robust)
scalar b_full  = _b[c.peerdel#c.selfcontrol]
scalar se_full = _se[c.peerdel#c.selfcontrol]

bootstrap bint = _b[c.peerdel#c.selfcontrol], reps(1000) seed(1234) ///
    reject(e(converged) == 0): ///
    poisson delinquency c.peerdel##c.selfcontrol, iterate(50)
scalar se_boot = _se[bint]

preserve
bootstrap bint = _b[c.peerdel#c.selfcontrol], reps(10000) size(100) seed(1234) ///
    reject(e(converged) == 0) saving("output/Section5_Peers_BootReps", replace): ///
    poisson delinquency c.peerdel##c.selfcontrol, iterate(50)
use "output/Section5_Peers_BootReps", clear
quietly sum bint
local mean = r(mean)
_pctile bint, p(50)
local med = r(r1)
gen same = (sign(bint) == sign(b_full)) if !missing(bint)
quietly sum same
di _n "Table 8B: peers x self-control -> delinquency (G.R.E.A.T. wave 2)"
di "  N = `N';  b = " %7.3f b_full " (robust SE = " %5.3f se_full ")"
di "  Traditional bootstrap SE = " %5.3f se_boot
di "  BoB mean = " %7.3f `mean' " (p = " %5.3f 2*normal(-abs(`mean'/se_boot)) ///
   ");  median = " %7.3f `med' ";  proportion same direction = " %4.2f r(mean)
restore

* Footnote 11: DFBETAS (exact leave-one-out)
quietly poisson delinquency c.peerdel##c.selfcontrol
scalar b0  = _b[c.peerdel#c.selfcontrol]
scalar se0 = _se[c.peerdel#c.selfcontrol]
gen dfb = .
forvalues i = 1/`N' {
    quietly poisson delinquency c.peerdel##c.selfcontrol if obsid != `i', iterate(100)
    quietly replace dfb = (b0 - _b[c.peerdel#c.selfcontrol])/se0 if obsid == `i'
}
gen absd = abs(dfb)
quietly count if absd > 2/sqrt(`N')
local nflag = r(N)
quietly sum absd
di "8B peers x self-control: flagged `nflag' of `N', max |DFBETAS| = " %5.3f r(max)


* ==========================================================================
* SECTION 6.1: Proportion of estimates in the same direction (Figure 4)
* One row per wave-specific interaction estimate. A subsequent wave
* replicates if it is significant and in the same direction as the
* (randomly chosen) baseline wave.
* ==========================================================================
import excel using "data/Section6_1_Replication_Results.xlsx", firstrow clear
rename (OrigSig SignFlip) (origsig signflip)

egen rq = group(Data Question)
qui tab rq
di "Wave-specific estimates: " _N "   Research questions: " r(r)
tab origsig if Original == 1

keep if Original == 0 & origsig == 1
gen replicated = (Sig == 1 & signflip == 0)
qui tab rq
di "Subsequent-wave estimates analyzed: " _N "   Research questions: " r(r)

gen propcat = 1 if prop_dir <= .60
replace propcat = 2 if prop_dir >  .60 & prop_dir <= .65
replace propcat = 3 if prop_dir >  .65 & prop_dir <= .75
replace propcat = 4 if prop_dir >  .75
label define pc 1 "<= .60" 2 ".61-.65" 3 ".66-.75" 4 "> .75"
label values propcat pc
tabstat replicated, by(propcat) stat(mean n)

* --- Figure 4 (running-mean lowess) ---
lowess replicated prop_dir, bwidth(.8) mean gen(rep_hat) nograph
bysort prop_dir: egen rep_line = mean(rep_hat)
sort prop_dir
twoway (line rep_line prop_dir, lcolor(black) lwidth(medthick)) ///
       (scatter replicated prop_dir, jitter(3) msymbol(Oh) mcolor(gs10)), ///
       yline(.5, lpattern(dash) lcolor(gs8)) ///
       ylabel(0(.2)1, angle(0) nogrid) xlabel(.5(.05)1) ///
       ytitle("Probability of replication in subsequent wave") ///
       xtitle("Proportion of bag-of-bootstraps estimates in same direction") ///
       legend(off) graphregion(color(white)) plotregion(color(white))
graph export "output/Figure4.png", replace width(3000)


* ==========================================================================
* SECTION 6.2: Low-prevalence binary moderator (Table 10)
* Union membership x income -> voted in 2000; logit with controls
* ==========================================================================
use "data/voting_trimmed.dta", clear
keep if !missing(vote2000, union, inc1000, age, white, male)

sum union
scalar rho = r(mean)
local bn_rule = max(100, ceil(30/rho))
di "Union prevalence = " %5.3f rho "   bn_min = max(100, 30/rho) = `bn_rule'"

logit vote2000 union##c.inc1000 age white male
scalar b_full = _b[1.union#c.inc1000]

* Each replication draws bn cases with replacement and refits the logit.
* An interaction dropped for perfect prediction is recorded as 0 by
* Stata; these replications are treated as unusable.
set seed 12345
foreach bn in 100 `bn_rule' {
    tempname h
    postfile `h' bob converged n_union using "output/Section6_2_bn`bn'", replace
    forvalues r = 1/10000 {
        preserve
        bsample `bn'
        quietly count if union == 1
        local nu = r(N)
        capture quietly logit vote2000 union##c.inc1000 age white male, iterate(100)
        if _rc == 0 {
            capture local bb = _b[1.union#c.inc1000]
            if _rc local bb = .
            post `h' (`bb') (e(converged)) (`nu')
        }
        else post `h' (.) (0) (`nu')
        restore
    }
    postclose `h'

    preserve
    use "output/Section6_2_bn`bn'", clear
    gen dropped = (bob == 0)
    gen failed  = (missing(bob) | converged == 0) & !dropped
    gen extreme = (abs(bob) > 20) & !dropped & !failed
    gen usable  = !dropped & !failed & !extreme
    quietly sum n_union
    di _n "bn = `bn' (k = 10,000)"
    di "  Mean union members per subsample:   " %5.1f r(mean)
    quietly count if n_union < 5
    di "  Subsamples with < 5 union members:  " r(N)
    quietly count if dropped
    di "  Dropped (perfect prediction):       " r(N)
    quietly count if failed
    di "  Failed to converge:                 " r(N)
    quietly count if extreme
    di "  Extreme (|b| > 20):                 " r(N)
    quietly count if usable
    di "  Usable:                             " r(N)
    quietly sum bob if usable
    di "  Mean:   " %7.3f r(mean)
    _pctile bob if usable, p(1 50 99)
    di "  Median: " %7.3f r(r2) "   1st-99th percentile: " %6.2f r(r1) " to " %6.2f r(r3)
    gen neg = (bob < 0) if usable
    quietly sum neg
    di "  Proportion negative: " %4.2f r(mean)
    di "  Full-sample b: " %7.3f b_full
    restore
}


* ==========================================================================
* RESPONSE MEMO APPENDIX: DFBETAS plots (Figures S1-S5)
* DFBETAS for the interaction against leverage, Pearson residuals, and the
* product term. Exact for OLS; exact leave-one-out for logit/Poisson,
* except NYS, which uses the one-step approximation.
* ==========================================================================
capture program drop dfbplot
program define dfbplot
    syntax , dfb(varname) lev(varname) res(varname) xz(varname) ///
        title(string) file(string) xzlab(string)
    quietly count
    local N = r(N)
    tempvar flag
    gen byte `flag' = abs(`dfb') > 2/sqrt(`N') if !missing(`dfb')
    local opts yline(0, lcolor(gs10)) legend(off) ytitle("DFBETAS (interaction)") ///
        graphregion(color(white)) plotregion(color(white))
    twoway (scatter `dfb' `lev' if `flag' == 0, mcolor(gs12%50) msize(small)) ///
           (scatter `dfb' `lev' if `flag' == 1, mcolor(black) msize(small)), ///
           `opts' xtitle("Leverage") title("A. Leverage", size(medium)) name(g1, replace) nodraw
    twoway (scatter `dfb' `res' if `flag' == 0, mcolor(gs12%50) msize(small)) ///
           (scatter `dfb' `res' if `flag' == 1, mcolor(black) msize(small)), ///
           `opts' xtitle("Pearson residual") title("B. Residual", size(medium)) name(g2, replace) nodraw
    twoway (scatter `dfb' `xz' if `flag' == 0, mcolor(gs12%50) msize(small)) ///
           (scatter `dfb' `xz' if `flag' == 1, mcolor(black) msize(small)), ///
           `opts' xtitle("`xzlab'") title("C. Product term", size(medium)) name(g3, replace) nodraw
    graph combine g1 g2 g3, cols(3) ycommon title("`title'", size(medsmall)) ///
        graphregion(color(white)) xsize(12) ysize(4)
    graph export "output/DFBETAS_plots/`file'.png", replace width(3000)
end

capture program drop dfbloo
program define dfbloo
    syntax , cmd(string) term(string) gen(name)
    quietly `cmd'
    local b0 = _b[`term']
    local se0 = _se[`term']
    tempvar id
    gen long `id' = _n
    quietly gen double `gen' = .
    local N = _N
    forvalues i = 1/`N' {
        quietly `cmd' if `id' != `i', iterate(100)
        quietly replace `gen' = (`b0' - _b[`term'])/`se0' in `i'
    }
end

* S1. Happiness (GSS 1998/2000, unmarried)
use "data/GSS_Happy.dta", clear
rename *, lower
keep if inlist(marital, 2, 3, 4, 5) & inlist(year, 1998, 2000)
gen veryhappy = 1 if happy == 1
replace veryhappy = 0 if inlist(happy, 2, 3)
gen r_ed  = educ   if inrange(educ, 0, 20)
gen ma_ed = maeduc if inrange(maeduc, 0, 20)
keep if !missing(veryhappy, r_ed, ma_ed)
gen xz = r_ed*ma_ed
dfbloo, cmd(logit veryhappy c.r_ed##c.ma_ed) term(c.r_ed#c.ma_ed) gen(dfb)
quietly glm veryhappy c.r_ed##c.ma_ed, family(binomial)
predict double lev, hat
predict double res, pearson
dfbplot, dfb(dfb) lev(lev) res(res) xz(xz) xzlab("Own education x mother's education") ///
    title("Figure S1. Happiness (GSS 1998/2000, unmarried respondents)") file("FigS1_Happiness")

* S2. NYS (one-step DFBETAS)
use "data/Age_and_Employment_data.dta", clear
rename white white_wrong
gen white = male
recode white 2/max = 0
rename male male_wrong
gen male = ethnicity
recode male 2/max = 0
keep if !missing(totaldel, anywork, age, male, white, values, wave)
gen xz = anywork*age
quietly glm totaldel i.anywork##c.age male white values i.wave, family(poisson)
matrix V = e(V)
local j = colnumb(V, "1.anywork#c.age")
matrix Vr = V[`j', 1...]
matrix score double xv = Vr
predict double mu, mu
predict double lev, hat
predict double res, pearson
gen double dfb = xv*(totaldel - mu)/(1 - lev)/sqrt(V[`j',`j'])
dfbplot, dfb(dfb) lev(lev) res(res) xz(xz) xzlab("Employment x age") ///
    title("Figure S2. Offending (NYS person-waves)") file("FigS2_NYS")

* S3. G.R.E.A.T.
use "data/GREAT_Test_data.dta", clear
keep if !missing(peernorm1, excite, delinquency2)
gen xz = peernorm1*excite
dfbloo, cmd(poisson delinquency2 c.peernorm1##c.excite) term(c.peernorm1#c.excite) gen(dfb)
quietly glm delinquency2 c.peernorm1##c.excite, family(poisson)
predict double lev, hat
predict double res, pearson
dfbplot, dfb(dfb) lev(lev) res(res) xz(xz) xzlab("Peer delinquency x excitement") ///
    title("Figure S3. Delinquency (G.R.E.A.T.)") file("FigS3_GREAT")

* S4. GSS health (2010/2012)
use "data/health_trimmed.dta", clear
keep if year1012 == 1 & !missing(rr_health, reduc, loginc)
gen xz = reduc*loginc
quietly regress rr_health c.reduc##c.loginc
dfbeta c.reduc#c.loginc, stub(dfb_)
predict double lev, leverage
predict double res, rstandard
dfbplot, dfb(dfb_1) lev(lev) res(res) xz(xz) xzlab("Education x log income") ///
    title("Figure S4. Self-rated health (GSS 2010/2012)") file("FigS4_Health")

* S5. Union (GSS 2000)
use "data/voting_trimmed.dta", clear
keep if !missing(vote2000, union, inc1000, age, white, male)
gen xz = union*inc1000
dfbloo, cmd(logit vote2000 i.union##c.inc1000 age white male) term(1.union#c.inc1000) gen(dfb)
quietly glm vote2000 i.union##c.inc1000 age white male, family(binomial)
predict double lev, hat
predict double res, pearson
dfbplot, dfb(dfb) lev(lev) res(res) xz(xz) xzlab("Union x income") ///
    title("Figure S5. Voting (GSS 2000)") file("FigS5_Union")

log close main
