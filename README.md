# ADC Clinical Trial Landscape Analysis

*A competitive landscape analysis of antibody-drug conjugate (ADC) clinical trials, built from the public ClinicalTrials.gov API.*

## Overview

This project answers: **how has the market for antibody-drug conjugates (ADCs) changed over time, who are the major players, which cancers are targeted most frequently, what development stage is the field in, and is activity accelerating or slowing?**

897 ADC-related clinical trials were pulled from ClinicalTrials.gov, cleaned, categorized, and analyzed to build a snapshot of the current competitive landscape.

## Key Findings

- Trial activity has grown dramatically since 2020 — from 25 trials started in 2020 to 108 in 2025, a 332% increase representing a compound annual growth rate (CAGR) of 34%. — see [Trial Volume Over Time](#1-trial-volume-over-time).
- The top 10 sponsors account for 28.9% of all trials; 5 of these 10 are China-based companies, suggesting China is a major and growing center of ADC development — see [Sponsor Landscape](#2-sponsor-landscape).
- Several leading Chinese biotechs (Fudan University, RemeGen, Shanghai Henlius, Shanghai Miracogen) show heavy concentration in Phase 2, while Western sponsors like AstraZeneca show a more even spread across phases — see [Sponsor × Phase Landscape](#3-sponsor-phase-landscape).
- Breast Cancer, unspecified Solid Tumors, and Lung Cancer are the most frequently targeted indications, together accounting for a substantial share of all trial activity — see [Indication Landscape](#4-5-indication-landscape).
- Breast Cancer–targeting ADC trials grew at a CAGR of 39.51% from 2020–2025, the fastest-growing major indication in this dataset.



## Data Source

- **API:** [ClinicalTrials.gov API v2](https://clinicaltrials.gov/api/v2/studies)
- **Date pulled:** June 20, 2026
- **Query:** `query.intr = "ADC"`
- **Total trials retrieved:** 897

Because ClinicalTrials.gov is a live, continuously updated database, this analysis represents a **point-in-time snapshot**, not a live feed — results pulled on a different date will differ.

## Methodology

### Data Cleaning

The raw API response nests several fields (conditions, phases, interventions, keywords) as one-to-many lists per trial. These were collapsed into semicolon-separated strings per trial for downstream processing.

**Filtering false positives:** "ADC" can also refer to *Apparent Diffusion Coefficient*, an unrelated MRI imaging metric. Trials mentioning "MRI" anywhere across title, description, intervention, or drug name fields were excluded — checking across all fields was necessary because field usage was inconsistent across sponsors (some listed MRI-related terms in the intervention column, others in drug name or description).

**Condition standardization:** Raw condition text was highly inconsistent (e.g., "Breast Cancer," "Metastatic Breast Cancer," and "HER2-positive Breast Cancer" all describe the same underlying indication). A keyword-based lookup table was built and manually curated to map raw condition text to standardized cancer categories. Trials that didn't map to any recognized cancer type were manually reviewed and excluded as non-cancer or irrelevant.

### Sponsor & Phase Analysis

For trials listing multiple phases (e.g., a combined Phase 1/2 study), only the more advanced phase was counted, to avoid double-counting and to better reflect each program's furthest development stage.

## Findings

### 1. Trial Volume Over Time

![Trial volume over time](plots/1_trial_volume_over_time.png)

From 1996–2026, trial counts have grown dramatically, with a particularly steep increase from 2020 onward. 2026 shows roughly half the volume of 2025 — consistent with the year being only half complete at the time of data collection, not a genuine slowdown.

### 2. Sponsor Landscape

The top 10 sponsors accounted for 28.9% of all 897 trials:
![Top 10 Ten Sponsors over Time](plots/2_sponsor_landscape.png)

| Sponsor | Trials Sponsored | Location |
|---|---|---|
| RemeGen Co., Ltd. | 30 | China |
| Fudan University | 28 | China |
| Shanghai Henlius Biotech | 19 | China |
| Shanghai Miracogen Inc. | 19 | China |
| AstraZeneca | 16 | England |
| National Cancer Institute (NCI) | 14 | USA |
| Chia Tai Tianqing Pharmaceutical Group | 11 | China |
| City of Hope Medical Center | 11 | USA |
| Pfizer | 11 | USA |
| Daiichi Sankyo | 10 | Japan |

Of the top 10 sponsors, 5 are based in China, 3 in the USA, 1 in England, and 1 in Japan — suggesting China and the US are the two dominant centers of ADC clinical development activity.

### 3. Sponsor × Phase Landscape

![Sponsor by phase heatmap](plots/3_sponsor_phase_landscape.png)

Several Chinese biotechs — Fudan University, RemeGen, Shanghai Henlius Biotech, and Shanghai Miracogen — show the bulk of their trial activity concentrated in Phase 2. AstraZeneca and Chia Tai Tianqing Pharmaceutical, by contrast, show a more even spread across phases. Pfizer is the only top-10 sponsor with a Phase 4 (post-approval) trial in this dataset, suggesting most of this competitive set remains pre-commercial.

### 4–5. Indication Landscape

![Conditions over time](plots/4_clinical_trial_indications_over_time.png)
![Top 10 conditions over time](plots/5_faceted_conditions_over_time.png)

Three indications stand out as substantially more frequently targeted than the rest: **Breast Cancer** (166 trials), **Solid Tumors, Not Otherwise Specified** (158 trials), and **Lung Cancer** (99 trials). 24 distinct cancer types had more than 10 associated trials.

*Note: a single trial can target multiple cancer types, so these counts reflect trial-condition pairs, not unique trials — a trial studying both breast and ovarian cancer is counted once toward each.*

**Breast Cancer** in particular grew at a CAGR of 39.51% over the most recent 5-year period with complete data (2020–2025), the fastest growth rate among major indications in this dataset.

## Limitations

- **Search term ambiguity:** "ADC" may still include false positives beyond the MRI-related trials explicitly filtered out, since the term could collide with other unrelated abbreviations in trial text.
- **Inconsistent metadata tagging:** ClinicalTrials.gov's intervention `type` field (DRUG vs. BIOLOGICAL) is applied inconsistently by trial sponsors — in spot checks, the actual ADC under investigation was sometimes tagged as "BIOLOGICAL" rather than "DRUG," so this field was not relied on for filtering.
- **Date formatting:** A small number of trials may have non-standard start date formats that weren't captured in `start_year`; trial volume trends should be read as approximately, not exactly, correct.
- **Manual categorization:** The cancer-type lookup table is a hand-curated approximation, not a validated medical taxonomy, and reflects judgment calls about how to group related diagnoses.



## Tech Stack & Reproducibility

Built in R using:
- `httr`, `jsonlite` — API querying and JSON parsing
- `dplyr`, `tidyr`, `stringr`, `forcats` — data cleaning and transformation
- `ggplot2`, `scales` — visualization
- `pheatmap` — heatmap visualization

To reproduce: run scripts 1-4. Note that re-running the API query will return an updated dataset reflecting trials registered after June 20, 2026, so results will not exactly match this README unless run against the cached snapshot in `[data/raw_data.rds]`.
