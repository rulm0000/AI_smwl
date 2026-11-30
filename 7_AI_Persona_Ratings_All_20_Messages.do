*7_AI_Persona_Ratings_All_20_Messages
*Creates eTable 7. Mean perceived message effectiveness ratings by message,
*n=1,000 AI personas.
*
*AI personas rated 20 messages: the control message, the screen time break
*warning, and three messages (Messages 1-3 in the paper's Table 1) for each of
*the six health topics. The table shows the mean (SE) rating of each message.

clear all
set more off
version 19.5

if `"$output"' == "" {
	do "setup.do"
}

*Bring in AI persona data (one row per persona x message)
use "$ai_message_file", clear

*Mean and standard error of the ratings of each message
*(topic and version together identify a message)
bysort topic version: egen mean = mean(pme)
bysort topic version: egen sd = sd(pme)
bysort topic version: egen n = count(pme)
gen se = sd / sqrt(n)

*Keep one row per message
bysort topic version: keep if _n == 1

*Check: 20 messages, each rated by all 1,000 AI personas
count
assert _N == 20
assert n == 1000

*Write mean (SE) as text the way it appears in the table.
*A very small number is added to the mean first, so that a mean that is
*exactly halfway (e.g. 3.295) rounds up to 3.30 as it would by hand.
*Without it, the computer can store 3.295 as 3.29499999 and print 3.29.
gen mean_text = string(mean + 0.000001, "%4.2f") + " (" + string(se, "%4.2f") + ")"

*Topic names (the table uses "Screen time break" for topic 2)
label define topiclab 1 "Control" 2 "Screen time break" 3 "Depression and anxiety" 4 "Negative body image" 5 "Addiction" 6 "Sleep disruption" 7 "Mental health harms to young people" 8 "Not been proven safe", replace
label values topic topiclab
decode topic, gen(topic_name)

*Manuscript row order: control, screen time break, then Messages 1, 2, 3 within each health topic
recode topic (1=1) (2=2) (5=3) (8=4) (6=5) (4=6) (3=7) (7=8), gen(table_order)
sort table_order paper_message
list topic_name paper_message version mean_text

*Export the results starting in row 3
export excel topic_name message_text mean_text using "$tables/eTable7_AI_Persona_PME_All_20_Messages.xlsx", cell(A3) replace

*Add the title, headings and note
putexcel set "$tables/eTable7_AI_Persona_PME_All_20_Messages.xlsx", modify
putexcel A1 = "eTable 7. Mean perceived message effectiveness ratings by message, n=1,000 AI personas", bold
putexcel A2 = "Topic", bold
putexcel B2 = "Message", bold
putexcel C2 = "Mean (SE)", bold
putexcel A23 = "Abbreviations. SE, standard error. Note. Within each health topic, rows show Message 1, Message 2 and Message 3 as numbered in Table 1.", italic
