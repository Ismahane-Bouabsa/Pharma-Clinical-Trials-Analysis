# Big Pharma Clinical Trials Analysis (2015–2026)

**Where are Roche, Novartis, Pfizer and AstraZeneca putting their R&D money, and how do they compare?**

An end-to-end analysis of **3,685 interventional clinical trials** from ClinicalTrials.gov, using **MySQL** for cleaning and analysis and **Power BI** for the dashboard.

![Overview](Images/Overview%20Page.png)

## Business questions
1. How many trials does each company run?
2. Which disease areas does each company focus on?
3. At which phases do they invest?
4. How many patients do they enrol?
5. Which company completes its trials most reliably?

## Key findings
- **Volume:** AstraZeneca (1,020) and Pfizer (1,018) run the most trials. Roche runs the fewest (691), but has the single largest trial (80,000 patients).
- **Disease focus:** Roche is the most oncology-focused company (46.6% of its trials), compared with AstraZeneca at 33.0% and Novartis at 27.5%. Pfizer's largest group is healthy-volunteer studies (29.7%).
- **Phases:** Pfizer focuses on early-stage research (50.3% Phase 1). Roche has the highest share of Phase 3 trials (33.3%). Novartis has the largest Phase 2 share (32.7%).
- **Patients:** 1,434,732 patients in total. The median trial enrols 94 patients, far below the average, because a few very large trials pull the average up.
- **Outcomes:** AstraZeneca has the highest completion rate (86.6%), followed by Pfizer (77.1%) and Roche (76.8%). Novartis has the lowest (68.5%).
- **Duration:** Roche's completed trials take the longest (36.8 months on average), Pfizer's the shortest (14.9 months).

## Dashboard
| Overview | R&D Focus | Outcomes |
|---|---|---|
| ![](Images/Overview%20Page.png) | ![](Images/R%26D%20Page.png) | ![](Images/Outcome%20Page.png) |

## Process
1. **Data collection:** downloaded trials from ClinicalTrials.gov (Expert Search by lead sponsor, interventional studies, 10 fields).
2. **Import (MySQL):** loaded the CSV files into a raw table and removed duplicates.
3. **Exploration:** checked missing values, data types, outliers and the values of each column.
4. **Cleaning:** built a clean view with grouped company names (e.g. Genentech → Roche), phase groups, status groups, disease areas from keyword rules, converted dates and numbers, and trial duration.
5. **Analysis:** answered the 5 business questions with SQL (GROUP BY, CASE WHEN, subqueries for percentages).
6. **Dashboard (Power BI):** DAX measures (COUNTROWS, SUM, MEDIAN, CALCULATE, DIVIDE), 3 pages, with a company slicer synced across pages.

## Repository structure
- `SQL/`: import, exploration, cleaning and analysis scripts, plus the cleaned dataset, trials_clean.xlsx.
- `PowerBi/`: Power BI report (.pbix)
- `Images/`: dashboard screenshots

## Notes and limitations
- This analysis includes 691 Roche trials; ClinicalTrials.gov lists 807 for the same search.
- Disease areas are assigned with keyword rules, so some trials fall into "Other".
- 2026 is a partial year.
- Completion rate = completed ÷ (completed + stopped); ongoing trials are excluded.
- Median and average enrolment exclude trials with 0 patients.

## Tools
MySQL · MySQL Workbench · Power BI · Excel

## Author
**Ismahane Bouabsa**, MBA student in Berlin, aspiring business analyst
(https://www.linkedin.com/in/ismahanebouabsa)
