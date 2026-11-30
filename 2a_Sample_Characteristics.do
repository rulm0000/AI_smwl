* 2a_Sample_Characteristics.do
* Creates supplemental eTable 3 (sample characteristics).
* This code is unchanged from the published version (formerly the first part
* of 2_Viewpoints_Tables.do); only the table number and file name changed.
* The topic-effect tables that used to follow it are now in
* 2b_Topic_Effects_by_Sample.do.

clear all
set more off
version 19.5

if `"$output"' == "" {
    do "setup.do"
}

capture program drop format_pct_count
program define format_pct_count, rclass
    args pct
    if missing(`pct') {
        return local formatted "NA"
    }
    else if (`pct' < 1 & `pct' > 0) {
        return local formatted "`=trim(string(`pct', "%9.1f"))'%"
    }
    else {
        return local formatted "`=trim(string(round(`pct'), "%9.0f"))'%"
    }
end

* ==============================================================================
* Table: Viewpoints sample characteristics
* ==============================================================================

display "Generating Viewpoints sample characteristics table..."
use "$human_file", clear
duplicates drop pid, force
gen sample = 0
drop pid
tempfile human_chars
save `human_chars'

putexcel set "$tables/eTable3_Sample_Characteristics.xlsx", replace

use "$ai_file", clear
duplicates drop pid, force
gen sample = 1
drop pid
append using `human_chars'

quietly count if sample == 1
local n_ai = r(N)
quietly count if sample == 0
local n_human = r(N)

local n_ai_s : display %9.0fc `n_ai'
local n_ai_s = trim("`n_ai_s'")
local n_human_s : display %9.0fc `n_human'
local n_human_s = trim("`n_human_s'")

putexcel A1 = ("eTable 3. Sample characteristics, n=`n_ai_s' AI personas and n=`n_human_s' human participants"), bold
putexcel A2 = ("Characteristic"), bold
putexcel B2 = ("AI personas"), bold hcenter
putexcel D2 = ("Human participants"), bold hcenter
putexcel B3 = ("%"), bold hcenter
putexcel C3 = ("N"), bold hcenter
putexcel D3 = ("%"), bold hcenter
putexcel E3 = ("N"), bold hcenter

local row = 4

putexcel A`row' = ("Age"), bold
local row = `row' + 1
foreach l of numlist 1 2 {
    local lbl : label (age_group) `l'
    quietly count if sample == 1 & !missing(age_group)
    local den_ai = r(N)
    quietly count if sample == 1 & age_group == `l'
    local n_ai_row = r(N)
    local pct_ai = 100 * `n_ai_row' / `den_ai'
    format_pct_count `pct_ai'
    local pct_ai_s = r(formatted)

    quietly count if sample == 0 & !missing(age_group)
    local den_human = r(N)
    quietly count if sample == 0 & age_group == `l'
    local n_human_row = r(N)
    local pct_human = 100 * `n_human_row' / `den_human'
    format_pct_count `pct_human'
    local pct_human_s = r(formatted)

    putexcel A`row' = ("   `lbl'")
    putexcel B`row' = ("`pct_ai_s'")
    putexcel C`row' = (`n_ai_row')
    putexcel D`row' = ("`pct_human_s'")
    putexcel E`row' = (`n_human_row')
    local row = `row' + 1
}

putexcel A`row' = ("Gender"), bold
local row = `row' + 1
foreach l of numlist 1 2 3 {
    local lbl : label (gender_cat) `l'
    if (`l' == 3) local lbl "Non-binary/preferred-to-self-describe"
    quietly count if sample == 1 & !missing(gender_cat)
    local den_ai = r(N)
    quietly count if sample == 1 & gender_cat == `l'
    local n_ai_row = r(N)
    quietly count if sample == 0 & !missing(gender_cat)
    local den_human = r(N)
    quietly count if sample == 0 & gender_cat == `l'
    local n_human_row = r(N)

    if (`n_ai_row' == 0) {
        local pct_ai_s "NA"
        local n_ai_s "-"
    }
    else {
        local pct_ai = 100 * `n_ai_row' / `den_ai'
        format_pct_count `pct_ai'
        local pct_ai_s = r(formatted)
        local n_ai_s "`n_ai_row'"
    }

    local pct_human = 100 * `n_human_row' / `den_human'
    format_pct_count `pct_human'
    local pct_human_s = r(formatted)

    putexcel A`row' = ("   `lbl'")
    putexcel B`row' = ("`pct_ai_s'")
    putexcel C`row' = ("`n_ai_s'")
    putexcel D`row' = ("`pct_human_s'")
    putexcel E`row' = (`n_human_row')
    local row = `row' + 1
}

putexcel A`row' = ("Race/ethnicity"), bold
local row = `row' + 1
foreach l of numlist 1 2 3 4 5 6 7 {
    local lbl : label (race_cat) `l'
    quietly count if sample == 1 & !missing(race_cat)
    local den_ai = r(N)
    quietly count if sample == 1 & race_cat == `l'
    local n_ai_row = r(N)
    quietly count if sample == 0 & !missing(race_cat)
    local den_human = r(N)
    quietly count if sample == 0 & race_cat == `l'
    local n_human_row = r(N)

    if (`n_ai_row' == 0) {
        local pct_ai_s "NA"
        local n_ai_s "-"
    }
    else {
        local pct_ai = 100 * `n_ai_row' / `den_ai'
        format_pct_count `pct_ai'
        local pct_ai_s = r(formatted)
        local n_ai_s "`n_ai_row'"
    }

    local pct_human = 100 * `n_human_row' / `den_human'
    format_pct_count `pct_human'
    local pct_human_s = r(formatted)

    putexcel A`row' = ("   `lbl'")
    putexcel B`row' = ("`pct_ai_s'")
    putexcel C`row' = ("`n_ai_s'")
    putexcel D`row' = ("`pct_human_s'")
    putexcel E`row' = (`n_human_row')
    local row = `row' + 1
}

putexcel A`row' = ("Note. AI personas could only be assigned a gender of female or male, so no personas were assigned to non-binary/preferred-to-self-describe."), italic
local row = `row' + 1
putexcel A`row' = ("AI personas could only be assigned one race/ethnicity from a fixed list of options, so no personas were assigned to American Indian/Alaska Native, Native Hawaiian/Pacific Islander, another race/ethnicity, or multiracial/ethnic."), italic

display "Sample characteristics saved to $tables/eTable3_Sample_Characteristics.xlsx"
