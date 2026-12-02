## Using Large Language Models to Develop and Test Public Health Messages - Analysis Code

This repository contains the Stata replication code and supporting files for the two within-subjects experiments reported in "Using large language models to develop and test public health messages: Two randomized experiments with AI personas and human participants."

The analyses test whether a large language model (LLM) can (1) refine researcher-generated social media warnings to be perceived as more effective by human participants and (2) replicate human participant contrasts between warnings and a control message using LLM-powered AI personas.

The full analysis can be processed with `0_Master.do`, which runs the numbered analysis scripts in order.

### Two analysis samples

The comparisons between AI personas and human participants are run on two pooled samples, both built by `0b_Build_Pooled_Samples.do`:

- **Primary analyses**: all ratings made by human participants and AI personas, including messages the other sample did not rate. Human participants: 14 ratings each (the control message, the screen time break warning, and Message 3 and the AI-refined Message 4 for each of the six health topics). AI personas: 20 ratings each (the control message, the screen time break warning, and Messages 1-3 for each of the six health topics). 34,168 ratings.
- **Sensitivity analyses ("Message 3 only")**: only the 8 messages both samples rated. 16,096 ratings.

### Repository layout

- `0_Master.do`
  - Master script; sets `project_root`, runs `setup.do`, then executes the numbered analyses in order. Also sets `boot_reps`, the number of bootstrap replicates for eTable 6.
- `setup.do`
  - Centralized path setup; validates `project_root` and the required clean data inputs.
- `0a_Prepare_AI_Message_Level_Data.do`
  - Builds the message-level AI persona data from the raw Viewpoints export (`AI_vs_Human_Data/viewpoints_ALL_Allsets_10-27-25.xlsx`). The master runs it only if `AI_vs_Human_Data/ai_persona_message_level_clean_data.dta` is missing.
- `0b_Build_Pooled_Samples.do`
  - Builds the primary and sensitivity pooled samples (one row per rating) and checks their size.
- `1_Human_AI_vs_Priority.do`
  - Compares AI-refined vs. researcher-generated warnings among human participants. Produces eTable 4.
- `2a_Sample_Characteristics.do`
  - Produces eTable 3. Sample characteristics.
- `2b_Topic_Effects_by_Sample.do`
  - Produces Table 2 (effect of warning topic by sample, primary analyses), eTable 8 (the same table, sensitivity analyses), and eTable 5 (mixed model with warning topic x sample interactions, primary and sensitivity analyses).
- `3_Manuscript_Figure2.do`
  - Produces Figure 2. Human participant ratings of perceived message effectiveness of researcher-generated vs. AI-refined warnings.
- `4_Cohens_d_Decomposition.do`
  - Exploratory (non-pre-registered) decomposition of the AI-minus-human difference in Cohen's d. Not in the current manuscript draft; uses the published (topic-average) AI persona data.
- `5_eFigure_PME_Distribution_BoxPlot.do` and `5_eFigure_PME_Distribution_BoxPlot.py`
  - Produces eFigure 2. Distribution of perceived message effectiveness ratings by sample (primary sample, one observation per rating). The `.do` file calls the Python script, which draws the box-and-whisker plot with matplotlib.
- `6_Agreement_Statistics.do`
  - Produces eTable 6. Pearson's r, Spearman's rho and the calibration slope between the two samples, with percentile bootstrap 95% CIs. Slow at 2,000 replicates (several hours).
- `7_AI_Persona_Ratings_All_20_Messages.do`
  - Produces eTable 7. Mean (SE) AI persona rating of each of the 20 messages.
- `AI_vs_Human_Mapping.txt`
  - Documents which message version is AI-refined vs. researcher-generated for each topic.

### Folder tree

```
AI_smwl/
├── AI_vs_Human_Data/
│   ├── human_participant_clean_data.dta
│   ├── ai_persona_message_level_clean_data.dta
│   ├── ai_persona_clean_data.dta
│   ├── pooled_primary.dta            (built by 0b)
│   └── pooled_message3.dta           (built by 0b)
├── output/
│   ├── tables/
│   ├── figures/
│   │   ├── human_generated_vs_ai_generated/
│   │   └── ai_rated_vs_human_rated/
│   ├── Cohens_d/
│   └── eTable6_Bootstrap_Replicates.dta
├── 0_Master.do
├── setup.do
├── 0a_Prepare_AI_Message_Level_Data.do
├── 0b_Build_Pooled_Samples.do
├── 1_Human_AI_vs_Priority.do
├── 2a_Sample_Characteristics.do
├── 2b_Topic_Effects_by_Sample.do
├── 3_Manuscript_Figure2.do
├── 4_Cohens_d_Decomposition.do
├── 5_eFigure_PME_Distribution_BoxPlot.do
├── 5_eFigure_PME_Distribution_BoxPlot.py
├── 6_Agreement_Statistics.do
├── 7_AI_Persona_Ratings_All_20_Messages.do
├── AI_vs_Human_Mapping.txt
└── README.md
```

### Outputs

Titles match the revised paper and supplement:

- Table 2. Effect of warning topic on perceived message effectiveness by sample — `output/tables/Table2_Warning_Topic_PME_by_Sample.xlsx`
- eTable 3. Sample characteristics — `output/tables/eTable3_Sample_Characteristics.xlsx`
- eTable 4. Effect of message source on perceived message effectiveness — `output/tables/eTable4_Message_Source_PME.xlsx`
- eTable 5. Effect of warning topic and sample on perceived message effectiveness — `output/tables/eTable5_Warning_Topic_Sample_PME_Coefficients.xlsx`
- eTable 6. Agreement between human participants and AI personas — `output/tables/eTable6_Agreement_Statistics.xlsx` (bootstrap replicates saved in `output/eTable6_Bootstrap_Replicates.dta`)
- eTable 7. Mean perceived message effectiveness ratings by message, AI personas — `output/tables/eTable7_AI_Persona_PME_All_20_Messages.xlsx`
- eTable 8. Effect of warning topic by sample, sensitivity analyses — `output/tables/eTable8_Warning_Topic_PME_by_Sample_Message3_Only.xlsx`
- Figure 2 — `output/figures/human_generated_vs_ai_generated/Figure2_Human_AI_Means_Researcher_vs_AI_Refined.png`
- eFigure 2 — `output/figures/ai_rated_vs_human_rated/eFigure2_PME_Distribution_Humans_vs_AI_Personas_BoxPlot.png`

### Data inputs

All data inputs are included in `AI_vs_Human_Data/`:

| Data | Path (relative to repo root) | Used by |
|------|------------------------------|---------|
| Human participant clean data (one row per person x message) | `AI_vs_Human_Data/human_participant_clean_data.dta` | all scripts |
| AI persona message-level clean data (one row per persona x message; 20 per persona) | `AI_vs_Human_Data/ai_persona_message_level_clean_data.dta` | `0b`, `7` |
| AI persona clean data (one row per persona x topic; average of the topic's messages) | `AI_vs_Human_Data/ai_persona_clean_data.dta` | `2a`, `4` |
| Raw Viewpoints export for the AI persona experiment (one row per persona; every rating and the refinement-step responses) | `AI_vs_Human_Data/viewpoints_ALL_Allsets_10-27-25.xlsx` | `0a` |

`0b_Build_Pooled_Samples.do` writes `pooled_primary.dta` and `pooled_message3.dta` to the same folder; scripts `2b`, `5` and `6` read those.

### Quick start

Step 5 (the eFigure box plot) is drawn in Python through Stata's built-in Python integration (`python script`), so no shell commands are needed and it runs the same on Windows and macOS. Stata must be linked to a Python 3 installation that has `pandas` and `matplotlib`. To check or set this up once, in Stata run:

```stata
python query
python search
python set exec "/path/to/python3", permanently
```

Then install the packages for that Python (for example, `python3 -m pip install pandas matplotlib`). If Python isn't set up, step 5 prints a message and is skipped while every other output still runs; you can also turn it off by setting `global run_python_figure 0` in `0_Master.do`.

1. Open Stata.
2. `cd` into this folder (the one containing `0_Master.do`).
3. Run:

```stata
do 0_Master.do
```

The bootstrap for eTable 6 takes several hours at 2,000 replicates. To test that everything runs, first set `global boot_reps 20` in `0_Master.do`, then change it back to 2000 for the final run.

Alternatively, from another working directory, set `project_root` to this folder before running the master file:

```stata
global project_root "C:/path/to/AI_smwl"
do "$project_root/0_Master.do"
```

### Notes

- Each script re-runs `setup.do` automatically if the `$output` global isn't already defined, so individual scripts can be run on their own, e.g. `do 3_Manuscript_Figure2.do`. Scripts `2b`, `5` and `6` need the pooled files from `0b_Build_Pooled_Samples.do`.
- Message version mapping: all AI-refined messages are **Version 4** ("Message 4" in the paper); the researcher-generated message rated by both samples ("Message 3" in the paper) is a different version number for each topic (see `AI_vs_Human_Mapping.txt` for details).
