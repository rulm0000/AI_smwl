*0a_Prepare_AI_Message_Level_Data
*Builds the message-level AI persona data from the raw Viewpoints export:
*one row per AI persona x message (1,000 personas x 20 messages), saved as
*AI_vs_Human_Data/ai_persona_message_level_clean_data.dta.
*
*In the raw export, each persona is one row and each message is one column
*named Mess_X.Y, where X is the topic and Y is the message version within the
*topic (Stata imports Mess_5.3 as Mess_53). Topics 1 (control) and 2 (screen
*time break warning) have one message; topics 3-8 have three.
*Columns ending in _set3 to _set8 are from the later step where AI personas
*refined the warnings; they are not used here.
*
*Variables in the saved file:
*	pid           = AI persona id
*	topic         = 1 control, 2-8 warning topics
*	version       = message version number in the raw data (the Y in Mess_X.Y)
*	paper_message = message number in the paper's Table 1 (1, 2 or 3)
*	is_priority   = 1 if this is "Message 3", the message human participants also rated
*	pme           = perceived message effectiveness (1-5)
*	message_text  = wording of the message

clear all
set more off
version 19.5

if `"$output"' == "" {
	do "setup.do"
}

*Stop here if the raw Viewpoints export is not in the data folder
capture confirm file "$ai_raw_file"
if _rc != 0 {
	display as error "Raw Viewpoints export not found:"
	display as error "  $ai_raw_file"
	exit 601
}

**# Bring in the raw export and keep the 20 message ratings

import excel "$ai_raw_file", firstrow clear

*Keep the persona id and the 20 first-round ratings (Mess_11 to Mess_83)
keep ParticipantID Mess_??
rename ParticipantID pid

*Check: 1,000 personas, one row each
count
assert _N == 1000
isid pid

**# Reshape to one row per persona x message

*The number after Mess_ becomes topic_version (e.g. 53 = topic 5, version 3)
reshape long Mess_, i(pid) j(topic_version)
rename Mess_ pme

*Split topic_version into topic and version
gen topic = floor(topic_version / 10)
gen version = topic_version - topic * 10
tab topic version

**# Flag Message 3 and number the messages as in the paper

*Message 3 is the researcher-generated message the panel selected for each
*topic, which human participants also rated (see AI_vs_Human_Mapping.txt)
gen is_priority = 0
replace is_priority = 1 if topic == 1 & version == 1 //control
replace is_priority = 1 if topic == 2 & version == 1 //screen time break warning
replace is_priority = 1 if topic == 3 & version == 1
replace is_priority = 1 if topic == 4 & version == 2
replace is_priority = 1 if topic == 5 & version == 3
replace is_priority = 1 if topic == 6 & version == 1
replace is_priority = 1 if topic == 7 & version == 1
replace is_priority = 1 if topic == 8 & version == 1

*Message number and wording in the paper's Table 1, for each topic and version.
*The control message and screen time break warning are shown under Message 3.
gen paper_message = .
gen message_text = ""

*Topic 1: Control
replace paper_message = 3 if topic == 1 & version == 1
replace message_text = "Use your seatbelt on every trip, no matter where you’re sitting in a vehicle." if topic == 1 & version == 1

*Topic 2: Screen time break warning
replace paper_message = 3 if topic == 2 & version == 1
replace message_text = "Hey, you’ve been scrolling for a while now. Consider taking a break." if topic == 2 & version == 1

*Topic 3: Depression and anxiety
replace paper_message = 1 if topic == 3 & version == 2
replace message_text = "SURGEON GENERAL’S WARNING: Social media use can negatively impact your mental health." if topic == 3 & version == 2
replace paper_message = 2 if topic == 3 & version == 3
replace message_text = "SURGEON GENERAL’S WARNING: Using social media can make you depressed and anxious." if topic == 3 & version == 3
replace paper_message = 3 if topic == 3 & version == 1
replace message_text = "SURGEON GENERAL’S WARNING: Using social media increases your risk of depression and anxiety." if topic == 3 & version == 1

*Topic 4: Negative body image
replace paper_message = 1 if topic == 4 & version == 3
replace message_text = "SURGEON GENERAL’S WARNING: Using social media can harm your body image." if topic == 4 & version == 3
replace paper_message = 2 if topic == 4 & version == 1
replace message_text = "SURGEON GENERAL’S WARNING: Using social media can cause you to compare your body to others in an unhealthy way." if topic == 4 & version == 1
replace paper_message = 3 if topic == 4 & version == 2
replace message_text = "SURGEON GENERAL’S WARNING: Social media use can make you feel worse about your body." if topic == 4 & version == 2

*Topic 5: Addiction
replace paper_message = 1 if topic == 5 & version == 1
replace message_text = "SURGEON GENERAL’S WARNING: Some people become highly addicted to social media." if topic == 5 & version == 1
replace paper_message = 2 if topic == 5 & version == 2
replace message_text = "SURGEON GENERAL’S WARNING: You can become addicted to social media. This can control your life." if topic == 5 & version == 2
replace paper_message = 3 if topic == 5 & version == 3
replace message_text = "SURGEON GENERAL’S WARNING: Social media is addictive." if topic == 5 & version == 3

*Topic 6: Sleep disruption
replace paper_message = 1 if topic == 6 & version == 2
replace message_text = "SURGEON GENERAL’S WARNING: Using social media can lead to poor sleep." if topic == 6 & version == 2
replace paper_message = 2 if topic == 6 & version == 3
replace message_text = "SURGEON GENERAL’S WARNING: Social media use can worsen your sleep." if topic == 6 & version == 3
replace paper_message = 3 if topic == 6 & version == 1
replace message_text = "SURGEON GENERAL’S WARNING: Using social media causes sleep problems. This is bad for your health." if topic == 6 & version == 1

*Topic 7: Mental health harms to young people
replace paper_message = 1 if topic == 7 & version == 2
replace message_text = "SURGEON GENERAL’S WARNING: Using social media can worsen young people’s mental health." if topic == 7 & version == 2
replace paper_message = 2 if topic == 7 & version == 3
replace message_text = "SURGEON GENERAL’S WARNING: Social media use increases risk of mental health problems among some children and young adults." if topic == 7 & version == 3
replace paper_message = 3 if topic == 7 & version == 1
replace message_text = "SURGEON GENERAL’S WARNING: Social media is associated with significant mental health harms for children and young adults." if topic == 7 & version == 1

*Topic 8: Not been proven safe
replace paper_message = 1 if topic == 8 & version == 2
replace message_text = "SURGEON GENERAL’S WARNING: Using social media may not be safe for children and young adults." if topic == 8 & version == 2
replace paper_message = 2 if topic == 8 & version == 3
replace message_text = "SURGEON GENERAL’S WARNING: Social media has not been shown to be safe for young users." if topic == 8 & version == 3
replace paper_message = 3 if topic == 8 & version == 1
replace message_text = "SURGEON GENERAL’S WARNING: Social media has not been proven safe for children and young adults." if topic == 8 & version == 1

**# Checks and save

*Check: every message has a paper message number and wording
assert !missing(paper_message)
assert message_text != ""

*Check: Message 3 in the paper is the message flagged is_priority
assert (paper_message == 3) == (is_priority == 1)
tab paper_message is_priority

*Check: 1,000 personas x 20 messages = 20,000 rows, no missing ratings
count
assert _N == 20000
bysort pid: assert _N == 20
assert !missing(pme)
tab pme

*Mean rating of each message, for comparing with eTable 7
table topic version, statistic(mean pme) nformat(%5.3f)

label define topiclab 1 "Control" 2 "Screen time break warning" 3 "Depression and anxiety" 4 "Negative body image" 5 "Addiction" 6 "Sleep disruption" 7 "Mental health harms to young people" 8 "Not been proven safe", replace
label values topic topiclab
label variable pid "AI persona id"
label variable topic "Warning topic"
label variable version "Message version in the raw data"
label variable paper_message "Message number in the paper's Table 1"
label variable is_priority "Message 3: the message rated by both samples"
label variable pme "Perceived message effectiveness (1-5)"
label variable message_text "Message wording"

keep pid topic version paper_message is_priority pme message_text
order pid topic version paper_message is_priority pme message_text
sort pid topic version
compress
save "$ai_message_file", replace
