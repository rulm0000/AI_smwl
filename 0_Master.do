* 0_Master.do
* Processes AI vs. Human comparison and replication analysis.

clear all
set more off
version 19.5
local supplied_project_root `"$project_root"'


* Anna file path
if `"`supplied_project_root'"' != "" {
	global project_root `"`supplied_project_root'"'
}
else if "`c(username)'" == "ag" {
	global project_root "/Users/ag/Documents/GitHub/AI_smwl"
}
else if "`c(username)'" == "culm" {
	global project_root "."
}
else {
	global project_root "."
}

* ----------------------------
* Options
* ----------------------------
* Step 5 draws the supplement box plot in Python through Stata's built-in
* Python integration (no shell commands; works on Windows and macOS).
* Set to 0 to skip it, e.g., if Stata is not linked to a Python installation
* with pandas and matplotlib. All other outputs run either way.
global run_python_figure 1

* Number of bootstrap replicates for the 95% CIs in eTable 6 (step 6).
* Use 2000 for the manuscript. The full run takes several hours, so set a
* small number such as 20 to test that everything runs.
global boot_reps 2000

do "$project_root/setup.do"

display "========================================================="
display "Starting AI vs. Human Analysis Pipeline"
display "========================================================="

* 0a. Build the message-level AI persona data from the raw Viewpoints export.
*     Only needed if the file is not already in AI_vs_Human_Data/.
capture confirm file "$ai_message_file"
if _rc != 0 {
	display "Running 0a: Preparing message-level AI persona data..."
	do "0a_Prepare_AI_Message_Level_Data.do"
}

* 0b. Build the two pooled samples (primary and Message 3 only)
display "Running 0b: Building pooled samples..."
do "0b_Build_Pooled_Samples.do"

* 1. eTable 4: AI-refined vs. researcher-generated warnings (human participants)
display "Running Analysis 1: AI-refined vs. researcher-generated warnings..."
do "1_Human_AI_vs_Priority.do"

* 2a. eTable 3: sample characteristics
display "Running Analysis 2a: Sample characteristics..."
do "2a_Sample_Characteristics.do"

* 2b. Table 2, eTable 5 and eTable 8: warning topic effects by sample
display "Running Analysis 2b: Warning topic effects by sample..."
do "2b_Topic_Effects_by_Sample.do"

* 3. Manuscript Figure 2
display "Running Analysis 3: Generating manuscript Figure 2..."
do "3_Manuscript_Figure2.do"

* 4. Cohen's d decomposition (exploratory; not in the current manuscript draft)
display "Running Analysis 4: Cohen's d decomposition..."
do "4_Cohens_d_Decomposition.do"

* 5. eFigure 2: PME distributions, human participants vs. AI personas
*    (figure drawn by the Python script; controlled by global
*    run_python_figure above)
display "Running Analysis 5: Generating PME distribution box plot..."
do "5_eFigure_PME_Distribution_BoxPlot.do"

* 6. eTable 6: agreement statistics with bootstrap 95% CIs
*    (slow: see global boot_reps above)
display "Running Analysis 6: Agreement statistics..."
do "6_Agreement_Statistics.do"

* 7. eTable 7: AI persona mean ratings of all 20 messages
display "Running Analysis 7: AI persona ratings of all 20 messages..."
do "7_AI_Persona_Ratings_All_20_Messages.do"

display "========================================================="
display "AI vs. Human Analysis Pipeline Complete!"
display "Results are in the output/ folder."
display "========================================================="
