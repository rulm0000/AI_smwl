*0b_Build_Pooled_Samples
*Builds the two pooled analysis files (human participants + AI personas) that
*the revised (R&R) tables and figures use, so every later file can just "use" them.
*
*PRIMARY sample: all ratings made by either sample, including messages the
*	other sample did not rate.
*	Human participants: 14 ratings each (topics 1-8; for the six health topics,
*	the researcher-generated Message 3 AND the AI-refined Message 4).
*	AI personas: 20 ratings each (Messages 1-3 for the six health topics, plus
*	the control message and the screen time break warning).
*SENSITIVITY sample ("Message 3 only"): only the 8 messages both samples rated.
*
*Both files have one row per rating, with these variables:
*	uid      = person id, unique across the two samples
*	pid      = original id within each sample
*	sample   = 0 human participants, 1 AI personas
*	topic    = 1 control, 2-8 warning topics
*	version  = original message version number
*	message3 = 1 if this is the message both samples rated
*	pme      = perceived message effectiveness (1-5)

clear all
set more off
version 19.5

if `"$output"' == "" {
	do "setup.do"
}

*Stop here if the message-level AI persona file is not in the data folder
capture confirm file "$ai_message_file"
if _rc != 0 {
	display as error "Message-level AI persona data file not found:"
	display as error "  $ai_message_file"
	display as error "Run 0a_Prepare_AI_Message_Level_Data.do first."
	exit 601
}

**# Human participants

*Bring in human participant data (one row per person x message)
use pid topic version pme using "$human_file", clear

*Drop California's warning (topic 9), which AI personas did not rate
drop if topic == 9

gen sample = 0

*Flag Message 3: the researcher-generated message that both samples rated
*(see AI_vs_Human_Mapping.txt). Version 4 is the AI-refined Message 4.
gen message3 = 0
replace message3 = 1 if topic == 1 & version == 1 //control
replace message3 = 1 if topic == 2 & version == 1 //screen time break warning
replace message3 = 1 if topic == 3 & version == 1
replace message3 = 1 if topic == 4 & version == 2
replace message3 = 1 if topic == 5 & version == 3
replace message3 = 1 if topic == 6 & version == 1
replace message3 = 1 if topic == 7 & version == 1
replace message3 = 1 if topic == 8 & version == 1
tab topic version
tab topic message3

*Human pid is a number and AI pid is text; make both text so they can be appended
tostring pid, replace

*Check: each person rated 14 messages, 8 of them Message 3
bysort pid: assert _N == 14
bysort pid: egen n_message3 = total(message3)
assert n_message3 == 8
drop n_message3
count

tempfile humans
save `humans'

**# AI personas

*Bring in AI persona data (one row per persona x message)
use pid topic version is_priority pme using "$ai_message_file", clear

gen sample = 1

*is_priority marks Message 3 in the AI persona data
gen message3 = is_priority
drop is_priority
tab topic version
tab topic message3

*Check: each persona rated 20 messages, 8 of them Message 3
bysort pid: assert _N == 20
bysort pid: egen n_message3 = total(message3)
assert n_message3 == 8
drop n_message3
count

**# Pool the two samples

append using `humans'

*One id per person that is unique across samples
egen uid = group(sample pid)

label define samplelab 0 "Human participants" 1 "AI personas", replace
label values sample samplelab
label define topiclab 1 "Control" 2 "Screen time break warning" 3 "Depression and anxiety" 4 "Negative body image" 5 "Addiction" 6 "Sleep disruption" 7 "Mental health harms to young people" 8 "Not been proven safe", replace
label values topic topiclab
label variable uid "Person id, unique across samples"
label variable sample "Sample"
label variable message3 "Message 3: the message rated by both samples"
label variable pme "Perceived message effectiveness (1-5)"

keep uid pid sample topic version message3 pme
order uid pid sample topic version message3 pme
sort uid topic version

**# Save primary sample (all ratings)

*Check: 1,012 humans x 14 + 1,000 AI personas x 20 = 34,168 rows
count
assert _N == 34168
tab topic sample
tab sample if missing(pme) //8 human ratings are missing pme
tabstat pme, by(sample) statistics(n mean sd)

compress
save "$pooled_primary", replace

**# Save sensitivity sample (Message 3 only)

keep if message3 == 1

*Check: (1,012 + 1,000) x 8 = 16,096 rows, one rating per person per topic
count
assert _N == 16096
isid uid topic
tab topic sample
tabstat pme, by(sample) statistics(n mean sd)

save "$pooled_message3", replace
