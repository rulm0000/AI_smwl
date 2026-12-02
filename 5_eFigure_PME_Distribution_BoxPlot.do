* 5_eFigure_PME_Distribution_BoxPlot.do
* Calls the Python script that draws supplemental eFigure 2: box-and-whisker
* plot of perceived message effectiveness (PME) ratings by warning topic and
* sample. Uses the primary sample (all ratings made by either sample, one
* observation per rating), built by 0b_Build_Pooled_Samples.do.

clear all
set more off
version 19.5

if `"$output"' == "" {
    do "setup.do"
}

* ------------------------------------------------------------------------------
* Bring in the primary sample (same data as Table 2)
* ------------------------------------------------------------------------------

use uid topic sample pme using "$pooled_primary", clear
tab topic sample

* Box plot statistics (quartiles and N) by topic and sample, for the figure note
tabstat pme if sample == 0, by(topic) statistics(n p25 p50 p75) nototal format(%4.2f)
tabstat pme if sample == 1, by(topic) statistics(n p25 p50 p75) nototal format(%4.2f)

* ------------------------------------------------------------------------------
* Export the data and draw the figure in Python
* ------------------------------------------------------------------------------
* The figure is drawn with matplotlib (see 5_eFigure_PME_Distribution_BoxPlot.py),
* using Stata's built-in Python integration (`python script`). This works the
* same on Windows and macOS and does not need shell access. Stata must be linked
* to a Python 3 installation that has pandas and matplotlib; see README.md.
* Set global run_python_figure to 0 (e.g., in 0_Master.do) to skip this step.

if `"$run_python_figure"' == "0" {
    display as text "Skipping PME distribution box plot (run_python_figure = 0)."
    exit
}

capture python which pandas
local rc_pandas = _rc
capture python which matplotlib
local rc_matplotlib = _rc
if `rc_pandas' != 0 | `rc_matplotlib' != 0 {
    display as error "Skipping PME distribution box plot: Stata's Python integration is not"
    display as error "available or is missing pandas/matplotlib. To fix, in Stata run:"
    display as error "    python search"
    display as error `"    python set exec "<path to python3>", permanently"'
    display as error "then install the packages for that Python: pip install pandas matplotlib"
    display as error "All other pipeline outputs are unaffected."
    exit
}

local csv_file "$ai_human_rated_figures/eFigure2_PME_Distribution_data.csv"
local png_file "$ai_human_rated_figures/eFigure2_PME_Distribution_Humans_vs_AI_Personas_BoxPlot.png"

export delimited uid topic sample pme using "`csv_file'", nolabel replace

capture erase "`png_file'"

display "Running 5_eFigure_PME_Distribution_BoxPlot.py via Stata's Python integration..."
python script "5_eFigure_PME_Distribution_BoxPlot.py", args("`csv_file'" "`png_file'")

capture confirm file "`png_file'"
if _rc != 0 {
    display as error "Python did not produce the PME distribution box plot:"
    display as error "  `png_file'"
    exit 601
}

display "PME distribution box plot saved to `png_file'"
