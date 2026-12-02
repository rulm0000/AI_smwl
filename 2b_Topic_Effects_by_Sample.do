*2b_Topic_Effects_by_Sample
*Compares warning topic effects between AI personas and human participants.
*Creates:
*	eTable 5. Effect of warning topic and sample on perceived message
*		effectiveness (mixed model with topic x sample interactions),
*		primary and sensitivity analyses side by side
*	Table 2.  Effect of warning topic on perceived message effectiveness by
*		sample, primary analyses
*	eTable 8. Same as Table 2, sensitivity analyses (Message 3 only)
*
*Primary analyses use all ratings made by either sample. Sensitivity analyses
*use only the messages both samples rated ("Message 3"). Both files are built
*by 0b_Build_Pooled_Samples.do. In both files, sample is 0 for human
*participants and 1 for AI personas, and topic 1 is the control message.
*
*The manuscript tables list the topics in this order:
*	1 Control, 5 Addiction, 2 Screen time break warning, 8 Not been proven safe,
*	6 Sleep disruption, 4 Negative body image, 3 Depression and anxiety,
*	7 Mental health harms to young people

clear all
set more off
version 19.5

if `"$output"' == "" {
	do "setup.do"
}

*Store new variables with full precision, so numbers round correctly in the tables
set type double


**# eTable 5: mixed model with warning topic x sample interactions

*Set up the Excel file and its headings
putexcel set "$tables/eTable5_Warning_Topic_Sample_PME_Coefficients.xlsx", replace
putexcel A1 = "eTable 5. Effect of warning topic and sample on perceived message effectiveness, n=1,000 AI personas and n=1,012 human participants", bold
putexcel B2 = "Primary analyses", bold
putexcel D2 = "Sensitivity analyses", bold
putexcel A3 = "Variable", bold
putexcel B3 = "Coefficient (95% CI)", bold
putexcel C3 = "p-value", bold
putexcel D3 = "Coefficient (95% CI)", bold
putexcel E3 = "p-value", bold

*Row labels (the same rows are used for both samples)
putexcel A4 = "Warning topics", bold
putexcel A5 = "   Control"
putexcel A6 = "   Addiction"
putexcel A7 = "   Screen time break warning"
putexcel A8 = "   Not been proven safe"
putexcel A9 = "   Sleep disruption"
putexcel A10 = "   Negative body image"
putexcel A11 = "   Depression and anxiety"
putexcel A12 = "   Mental health harms to young people"
putexcel A13 = "Sample", bold
putexcel A14 = "   Human participants"
putexcel A15 = "   AI personas"
putexcel A16 = "Warning topics x Sample", bold
putexcel A17 = "   Addiction x AI personas"
putexcel A18 = "   Screen time break warning x AI personas"
putexcel A19 = "   Not been proven safe x AI personas"
putexcel A20 = "   Sleep disruption x AI personas"
putexcel A21 = "   Negative body image x AI personas"
putexcel A22 = "   Depression and anxiety x AI personas"
putexcel A23 = "   Mental health harms to young people x AI personas"

*Run the model once for each sample and fill in that sample's two columns
foreach spec in primary message3 {

	*Data file and Excel columns for this sample
	if "`spec'" == "primary" {
		local datafile "$pooled_primary"
		local col_coef "B"
		local col_p "C"
	}
	if "`spec'" == "message3" {
		local datafile "$pooled_message3"
		local col_coef "D"
		local col_p "E"
	}

	use "`datafile'", clear

	*Mixed model: PME on warning topic (control = referent), sample (human
	*participants = referent), and their interaction, with a random intercept
	*for each person
	mixed pme ib1.topic##ib0.sample || uid:, vce(robust)

	*Referent rows
	putexcel `col_coef'5 = "[Referent]"
	putexcel `col_coef'14 = "[Referent]"

	*Warning topic coefficients (rows 6-12, in manuscript order)
	local row = 6
	foreach t in 5 2 8 6 4 3 7 {
		lincom `t'.topic
		local coef_text = string(r(estimate), "%4.2f") + " (" + string(r(lb), "%4.2f") + ", " + string(r(ub), "%4.2f") + ")"
		local p_text = cond(r(p) < 0.001, "<0.001", string(r(p), "%5.3f"))
		putexcel `col_coef'`row' = "`coef_text'"
		putexcel `col_p'`row' = "`p_text'"
		local row = `row' + 1
	}

	*AI personas coefficient (row 15)
	lincom 1.sample
	local coef_text = string(r(estimate), "%4.2f") + " (" + string(r(lb), "%4.2f") + ", " + string(r(ub), "%4.2f") + ")"
	local p_text = cond(r(p) < 0.001, "<0.001", string(r(p), "%5.3f"))
	putexcel `col_coef'15 = "`coef_text'"
	putexcel `col_p'15 = "`p_text'"

	*Warning topic x AI personas interaction coefficients (rows 17-23)
	local row = 17
	foreach t in 5 2 8 6 4 3 7 {
		lincom `t'.topic#1.sample
		local coef_text = string(r(estimate), "%4.2f") + " (" + string(r(lb), "%4.2f") + ", " + string(r(ub), "%4.2f") + ")"
		local p_text = cond(r(p) < 0.001, "<0.001", string(r(p), "%5.3f"))
		putexcel `col_coef'`row' = "`coef_text'"
		putexcel `col_p'`row' = "`p_text'"
		local row = `row' + 1
	}

	*Joint significance of the 7 interaction terms (reported in the table note)
	testparm i.topic#i.sample
	local joint_p_`spec' = cond(r(p) < 0.001, "<0.001", string(r(p), "%5.3f"))
}

putexcel A24 = "Note. Primary analyses included all ratings made by human participants and AI personas, including messages the other sample did not rate. Sensitivity analyses included only ratings of messages both samples rated (see “Message 3” column in Table 1). The p-value for the joint significance of the interaction terms was `joint_p_primary' in the primary analyses and `joint_p_message3' in the sensitivity analyses. Note that because the control message is the reference category, the coefficient on AI personas reflects the difference in ratings of the control message between the AI personas and human participants, such that a negative value indicates the AI personas rated the control message as less effective than human participants did.", italic


**# Table 2 (primary analyses) and eTable 8 (sensitivity analyses)

*The two tables are the same except for the data they use
foreach spec in primary message3 {

	*Data file, Excel file, title and note for this sample
	if "`spec'" == "primary" {
		local datafile "$pooled_primary"
		local tablefile "$tables/Table2_Warning_Topic_PME_by_Sample.xlsx"
		local title "Table 2. Effect of warning topic on perceived message effectiveness by sample, n=1,000 AI personas and n=1,012 human participants"
		local note "Analyses included all ratings made by human participants and AI personas, including messages the other sample did not rate (varied in sensitivity analyses, see eTable 8)."
	}
	if "`spec'" == "message3" {
		local datafile "$pooled_message3"
		local tablefile "$tables/eTable8_Warning_Topic_PME_by_Sample_Message3_Only.xlsx"
		local title "eTable 8. Effect of warning topic on perceived message effectiveness by sample, n=1,000 AI personas and n=1,012 human participants, sensitivity analyses"
		local note "These sensitivity analyses included only ratings of messages both samples rated (see “Message 3” column in Table 1)."
	}

	**Step 1: Mean (SE) of each topic in each sample, from the pooled model
	use "`datafile'", clear
	mixed pme ib1.topic##ib0.sample || uid:, vce(robust)
	margins sample#topic

	*Store the margins results: column 1 = mean, column 2 = standard error
	matrix m = r(table)'
	matrix list m //rows 1-8 = human participants (topics 1-8), rows 9-16 = AI personas (topics 1-8)
	matrix means0 = m[1..8, 1..2] //human participants
	matrix means1 = m[9..16, 1..2] //AI personas

	**Step 2: ADE, 95% CI, p-value and Cohen's d, from a separate model for each sample
	foreach s in 0 1 {

		use "`datafile'", clear
		keep if sample == `s'

		*Mixed model: PME on warning topic (control = referent), random intercept for each person
		mixed pme ib1.topic || uid:, vce(robust)

		*Store the model results: rows 1-8 = topics 1-8 (row 1 = control, the referent)
		*column 1 = coefficient (ADE), 4 = p-value, 5 = lower 95% CI, 6 = upper 95% CI
		matrix a = r(table)'
		matrix list a

		*Pieces needed for Cohen's d (see formula below)
		estat icc
		scalar icc = r(icc2) //intraclass correlation
		scalar n_people = e(N_g)[1,1] //number of people
		summarize pme if e(sample)
		scalar sd_pme = r(sd) //SD of all ratings in this sample
		tab topic if e(sample), matcell(n) //n = number of ratings of each topic

		*Make a small results dataset with one row per topic
		clear
		set obs 8
		gen topic = _n
		gen sample = `s'
		gen mean = means`s'[_n, 1]
		gen se = means`s'[_n, 2]
		gen ade = a[_n, 1]
		gen p = a[_n, 4]
		gen lb = a[_n, 5]
		gen ub = a[_n, 6]
		gen n_topic = n[_n, 1]
		gen n_control = n[1, 1]

		*Rank topics from highest (1) to lowest (8) mean
		egen rank = rank(mean), field

		*Cohen's d for an effect from a mixed model (Campbell Collaboration
		*formula, the same one used in the published analyses):
		*https://www.campbellcollaboration.org/calculator/equations#regression-coefficient-from-an-hlmmixed-effects-model-clustered-data
		gen n_both = n_topic + n_control //ratings of this warning + ratings of control
		gen sd_pooled = sqrt(((sd_pme^2) * (n_both - 1) - ((ade^2) * n_topic * n_control / n_both)) / (n_both - 2))
		gen lambda = 1 - (2 * (n_both / n_people) * icc) / (n_both - 1)
		gen cohen_d = (ade / sd_pooled) * sqrt(lambda)
		list topic mean se rank ade lb ub p cohen_d

		*Write the numbers as text the way they appear in the table.
		*A very small number is added to the mean first, so that a mean that is
		*exactly halfway (e.g. 3.115) rounds up to 3.12 as it would by hand.
		*Without it, the computer can store 3.115 as 3.11499999 and print 3.11.
		gen mean_text = string(mean + 0.000001, "%4.2f") + " (" + string(se, "%4.2f") + ")"
		gen ade_text = string(ade, "%4.2f") + " (" + string(lb, "%4.2f") + ", " + string(ub, "%4.2f") + ")"
		gen p_text = cond(p < 0.001, "<0.001", string(p, "%5.3f"))
		gen d_text = string(cohen_d, "%4.2f")

		*Control is the referent, so it has no ADE, p-value or Cohen's d
		replace ade_text = "[Referent]" if topic == 1
		replace p_text = "" if topic == 1
		replace d_text = "" if topic == 1

		keep topic sample mean_text rank ade_text p_text d_text

		*Save human participant results; add them back under the AI persona results
		if `s' == 0 {
			tempfile human_results
			save `human_results'
		}
		if `s' == 1 {
			append using `human_results'
		}
	}

	**Step 3: Put the two samples side by side and export the table

	*One row per topic; variables ending in 1 = AI personas, ending in 0 = human participants
	reshape wide mean_text rank ade_text p_text d_text, i(topic) j(sample)

	*Topic names and manuscript row order
	label define topiclab 1 "Control" 2 "Screen time break warning" 3 "Depression and anxiety" 4 "Negative body image" 5 "Addiction" 6 "Sleep disruption" 7 "Mental health harms to young people" 8 "Not been proven safe", replace
	label values topic topiclab
	decode topic, gen(topic_name)
	recode topic (1=1) (5=2) (2=3) (8=4) (6=5) (4=6) (3=7) (7=8), gen(table_order)
	sort table_order
	list topic_name mean_text1 rank1 ade_text1 p_text1 d_text1
	list topic_name mean_text0 rank0 ade_text0 p_text0 d_text0

	*Export the results starting in row 4 (AI persona columns first, then human participants)
	export excel topic_name mean_text1 rank1 ade_text1 p_text1 d_text1 mean_text0 rank0 ade_text0 p_text0 d_text0 ///
		using "`tablefile'", cell(A4) replace

	*Add the title, headings and note
	putexcel set "`tablefile'", modify
	putexcel A1 = "`title'", bold
	putexcel B2 = "Perceived message effectiveness ratings, AI personas", bold
	putexcel G2 = "Perceived message effectiveness ratings, Human participants", bold
	putexcel A3 = "Topic", bold
	putexcel B3 = "Mean (SE)", bold
	putexcel C3 = "Rank", bold
	putexcel D3 = "ADE (95% CI)", bold
	putexcel E3 = "p-value", bold
	putexcel F3 = "Cohen's d", bold
	putexcel G3 = "Mean (SE)", bold
	putexcel H3 = "Rank", bold
	putexcel I3 = "ADE (95% CI)", bold
	putexcel J3 = "p-value", bold
	putexcel K3 = "Cohen's d", bold
	putexcel A12 = "Abbreviations. ADE, average differential effect; CI, confidence interval; SE, standard error.", italic
	putexcel A13 = "Note. Table shows mean (SE) perceived message effectiveness of each topic among AI personas and human participants, ranking of each topic (i.e., highest to lowest means), and difference of each topic against the control message, expressed as an ADE (with 95% CI) and corresponding standardized effect (Cohen’s d). `note'", italic
}
