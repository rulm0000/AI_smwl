*6_Agreement_Statistics
*Creates eTable 6. Agreement between human participants and AI personas in
*perceived message effectiveness ratings (Pearson's r, Spearman's rho and the
*calibration slope), with bootstrap 95% confidence intervals, for the primary
*analyses and the sensitivity analyses (Message 3 only).
*
*How each statistic is calculated:
*	1) Run the pooled mixed model: mixed pme ib1.topic##ib0.sample || person:
*	2) Get the model-predicted mean rating of each topic in each sample
*	   (8 human participant means and 8 AI persona means).
*	3) Pearson's r and Spearman's rho: correlate the human means with the AI
*	   means, across all 8 messages ("all messages") and across the 7 warnings
*	   without the control message ("warnings only").
*	4) ADE of each warning = its model-predicted mean minus the control mean.
*	   Calibration slope = slope from regressing the 7 human ADEs on the 7 AI
*	   persona ADEs (1 = perfect calibration).
*
*How the 95% CIs are calculated (percentile bootstrap):
*	Draw people with replacement, separately within each sample (humans from
*	humans, AI personas from AI personas). Each person drawn brings all of
*	their ratings. Repeat steps 1-4 on the new data. Do this $boot_reps times.
*	The 95% CI is the 2.5th to 97.5th percentile of the results.
*
*The number of bootstrap replicates is set in 0_Master.do (global boot_reps):
*2,000 for the manuscript. The full run takes several hours, so use a small
*number such as 20 to test the code.

clear all
set more off
version 19.5

if `"$output"' == "" {
	do "setup.do"
}

*Number of bootstrap replicates if this file is run on its own
if "$boot_reps" == "" {
	global boot_reps 2000
}
display "Bootstrap replicates: $boot_reps"


**# Calculate the statistics on the original data and on each bootstrap replicate

*Open a results file. Each "post" below adds one row to it:
*	spec = sample (primary or message3)
*	rep  = replicate number (0 = original data, 1 and up = bootstrap replicates)
*	then the five statistics
postfile boot str8 spec double(rep r_all rho_all r_warn rho_warn slope) ///
	using "$output/eTable6_Bootstrap_Replicates.dta", replace

foreach spec in primary message3 {

	*Data file for this sample
	if "`spec'" == "primary" {
		local datafile "$pooled_primary"
	}
	if "`spec'" == "message3" {
		local datafile "$pooled_message3"
	}

	*Set the seed so the bootstrap gives the same results every time
	set seed 20261121

	display "`spec' started: `c(current_date)' `c(current_time)'"

	forvalues rep = 0/$boot_reps {

		*quietly keeps the log short; without it, every replicate prints its output
		quietly {

			*Start each replicate from the full pooled sample
			use uid sample topic pme using "`datafile'", clear

			*Replicate 0 is the original data (the point estimate)
			if `rep' == 0 {
				gen newid = uid
			}

			*Replicates 1 and up: draw people with replacement within each sample.
			*newid gives a person who is drawn twice two different ids, so the
			*model treats them as two people.
			if `rep' > 0 {
				bsample, cluster(uid) idcluster(newid) strata(sample)
			}

			*Start with the statistics set to missing. They stay missing only if
			*the model does not run or does not converge.
			local r_all = .
			local rho_all = .
			local r_warn = .
			local rho_warn = .
			local slope = .

			*Step 1: pooled mixed model
			*(vce(robust) is left off here because it does not change the
			*coefficients, and it makes each replicate slower)
			capture mixed pme ib1.topic##ib0.sample || newid:

			if _rc == 0 & e(converged) == 1 {

				*Step 2: model-predicted mean rating of each topic in each sample
				predict predicted_mean, xb
				collapse (mean) predicted_mean, by(topic sample)

				*Put the two samples side by side: one row per topic
				reshape wide predicted_mean, i(topic) j(sample)
				rename predicted_mean0 mean_human
				rename predicted_mean1 mean_ai

				*Step 3: Pearson's r and Spearman's rho, all 8 messages
				correlate mean_human mean_ai
				local r_all = r(rho)
				spearman mean_human mean_ai
				local rho_all = r(rho)

				*Pearson's r and Spearman's rho, 7 warnings only (topic 1 = control)
				correlate mean_human mean_ai if topic > 1
				local r_warn = r(rho)
				spearman mean_human mean_ai if topic > 1
				local rho_warn = r(rho)

				*Step 4: ADE = topic mean minus control mean (control is the first row)
				sort topic
				gen ade_human = mean_human - mean_human[1]
				gen ade_ai = mean_ai - mean_ai[1]

				*Calibration slope: human ADEs regressed on AI persona ADEs, 7 warnings
				regress ade_human ade_ai if topic > 1
				local slope = _b[ade_ai]

				*Show the means and ADEs for the original data, for checking
				if `rep' == 0 {
					noisily list topic mean_human mean_ai ade_human ade_ai
				}
			}

			*Add this replicate's results to the results file
			post boot ("`spec'") (`rep') (`r_all') (`rho_all') (`r_warn') (`rho_warn') (`slope')

			*Show progress every 100 replicates
			if mod(`rep', 100) == 0 {
				noisily display "`spec': replicate `rep' of $boot_reps done at `c(current_time)'"
			}
		}
	}
}
postclose boot


**# Point estimates and 95% CIs

use "$output/eTable6_Bootstrap_Replicates.dta", clear

*Check: one row for the original data plus $boot_reps replicates per sample
tab spec
*Check: number of bootstrap replicates where the model did not run (should be 0)
count if rep > 0 & missing(slope)

*Point estimates (original data)
list if rep == 0

foreach spec in primary message3 {
	foreach stat in r_all rho_all r_warn rho_warn slope {

		*Point estimate = the original data (replicate 0)
		summarize `stat' if spec == "`spec'" & rep == 0
		local estimate = r(mean)

		*95% CI = 2.5th and 97.5th percentiles of the bootstrap replicates
		_pctile `stat' if spec == "`spec'" & rep > 0, percentiles(2.5 97.5)
		local lower = r(r1)
		local upper = r(r2)

		*Save as text for the table, e.g. "0.29" and "(0.21, 0.39)"
		local est_`spec'_`stat' = string(`estimate', "%4.2f")
		local ci_`spec'_`stat' = "(" + string(`lower', "%4.2f") + ", " + string(`upper', "%4.2f") + ")"
		display "`spec' `stat': `est_`spec'_`stat'' `ci_`spec'_`stat''"
	}
}


**# Write eTable 6

putexcel set "$tables/eTable6_Agreement_Statistics.xlsx", replace
putexcel A1 = "eTable 6. Agreement between human participants and AI personas in perceived message effectiveness ratings", bold

*Headings
putexcel A2 = "Outcome", bold
putexcel B2 = "Primary analyses", bold
putexcel F2 = "Sensitivity analyses", bold
putexcel B3 = "All messages", bold
putexcel D3 = "Warnings only", bold
putexcel F3 = "All messages", bold
putexcel H3 = "Warnings only", bold
putexcel B4 = "Point estimate", bold
putexcel C4 = "(95% CI)", bold
putexcel D4 = "Point estimate", bold
putexcel E4 = "(95% CI)", bold
putexcel F4 = "Point estimate", bold
putexcel G4 = "(95% CI)", bold
putexcel H4 = "Point estimate", bold
putexcel I4 = "(95% CI)", bold

*Pearson's r
putexcel A5 = "Pearson r"
putexcel B5 = "`est_primary_r_all'"
putexcel C5 = "`ci_primary_r_all'"
putexcel D5 = "`est_primary_r_warn'"
putexcel E5 = "`ci_primary_r_warn'"
putexcel F5 = "`est_message3_r_all'"
putexcel G5 = "`ci_message3_r_all'"
putexcel H5 = "`est_message3_r_warn'"
putexcel I5 = "`ci_message3_r_warn'"

*Spearman's rho
putexcel A6 = "Spearman’s ρ"
putexcel B6 = "`est_primary_rho_all'"
putexcel C6 = "`ci_primary_rho_all'"
putexcel D6 = "`est_primary_rho_warn'"
putexcel E6 = "`ci_primary_rho_warn'"
putexcel F6 = "`est_message3_rho_all'"
putexcel G6 = "`ci_message3_rho_all'"
putexcel H6 = "`est_message3_rho_warn'"
putexcel I6 = "`ci_message3_rho_warn'"

*Calibration slope (warnings only, because the control message has no ADE)
putexcel A7 = "Calibration slope"
putexcel B7 = "NA"
putexcel C7 = "NA"
putexcel D7 = "`est_primary_slope'"
putexcel E7 = "`ci_primary_slope'"
putexcel F7 = "NA"
putexcel G7 = "NA"
putexcel H7 = "`est_message3_slope'"
putexcel I7 = "`ci_message3_slope'"

*Note (the number of replicates is filled in from boot_reps)
local reps_text = strtrim(string($boot_reps, "%9.0fc"))
putexcel A8 = "Note. Pearson's r and Spearman's ρ compare the two samples’ model-predicted mean ratings across messages, with (all messages) and without (warnings only) the control message. The calibration slope is from regressing human ADEs on AI persona ADEs across the 7 warnings (1 = perfect calibration). 95% CIs are from percentile bootstrapping (`reps_text' replicates), resampling individuals separately within each sample. Primary analyses included all ratings made by human participants and AI personas, including messages the other sample did not rate. Sensitivity analyses included only ratings of messages both samples rated (see “Message 3” column in Table 1).", italic
