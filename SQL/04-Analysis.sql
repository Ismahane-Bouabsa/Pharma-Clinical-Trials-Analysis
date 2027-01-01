USE pharma_portfolio;
-- A1.How many trials does each company run,andwhat share of the total?
SELECT
    company,
    COUNT(*) AS trials,
    ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM trials_clean), 1) AS share_pct
FROM trials_clean
GROUP BY company
ORDER BY trials DESC;
/* FINDING A1:
   - AstraZeneca (1,020, 27.7%) and Pfizer (1,018, 27.6%) run the
     most trials, Novartis close behind (956, 25.9%).
   - Roche shows 691 (18.8%), but ClinicalTrials.gov lists 807:
     the 116 trials skipped at import are Roche trials.
     -> Roche is understated. [Fixed by reloading / kept as caveat]
*/
-- A2. Disease areas per company: number of trials and share within the company
SELECT
    t1.company,
    t1.disease_area,
    COUNT(*) AS trials,
    ROUND(100 * COUNT(*) /
        (SELECT COUNT(*) FROM trials_clean t2
         WHERE t2.company = t1.company), 1) AS share_of_company_pct
FROM trials_clean t1
GROUP BY t1.company, t1.disease_area
ORDER BY t1.company, trials DESC;
/* FINDING A2 (version 2, after refining keywords):
   - Roche: oncology specialist (46.6%), #1 in neurology (10.9%).
   - Novartis: oncology #1 (27.5%), leads immunology (15.5%).
   - AstraZeneca: oncology [X]%, leads respiratory (14.2%).
   - Pfizer: many healthy-volunteer studies (29.7%), leads
     infectious diseases (9.7%) and hematology (4.3%).
   - "Other" reduced to 10-18% per company (was up to 32.7%).
*/
-- A3. Phases per company: number of trials and share within the company
SELECT
    t1.company,
    t1.phase,
    COUNT(*) AS trials,
    ROUND(100 * COUNT(*) /
        (SELECT COUNT(*) FROM trials_clean t2
         WHERE t2.company = t1.company), 1) AS share_of_company_pct
FROM trials_clean t1
GROUP BY t1.company, t1.phase
ORDER BY t1.company,
         FIELD(t1.phase, 'Phase 1', 'Phase 1/2', 'Phase 2', 'Phase 2/3',
                         'Phase 3', 'Phase 4', 'Not applicable');
/* FINDING A3:
   - Early stage (Phase 1 + 1/2): Pfizer highest (53.6%),
     consistent with its many healthy-volunteer studies (A2).
   - Late stage (Phase 2/3 + 3): Roche highest (34.3%).
   - Novartis leads Phase 2 (32.7%) and Phase 4 (10.5%):
     mature portfolio with many marketed drugs.
   - AstraZeneca: balanced early (45.8%) and late (30.0%).
*/
-- A4. Patients per company: total, share, average and largest trial
SELECT
    company,
    SUM(enrollment) AS total_patients,
    ROUND(100 * SUM(enrollment) /
        (SELECT SUM(enrollment) FROM trials_clean), 1) AS share_of_patients_pct,
    ROUND(AVG(enrollment), 0) AS avg_patients_per_trial,
    MAX(enrollment) AS largest_trial
FROM trials_clean
GROUP BY company
ORDER BY total_patients DESC;
/* FINDING A4:
   - Patients: Pfizer (425,591; 29.7%) and AstraZeneca (421,056; 29.3%)
     lead, matching the trial ranking in A1.
   - Highest average trial size: Pfizer (431), driven by very large
     trials (max 45,789), despite 50% Phase 1 trials.
   - Largest single trial: Roche, 80,000 patients = ~30% of all
     Roche patients -> strong outlier effect.
   - Smallest average: Novartis (358).
   - Next: compare within Phase 3 (A4b) + show median in Power BI.
*/
-- A5. Completion rate and average duration per company
SELECT
    company,
    SUM(status_group = 'Completed') AS completed,
    SUM(status_group = 'Stopped')   AS stopped,
    SUM(status_group = 'Ongoing')   AS ongoing,
    ROUND(100 * SUM(status_group = 'Completed') /
        NULLIF(SUM(status_group IN ('Completed', 'Stopped')), 0), 1) AS completion_rate_pct,
    ROUND(AVG(duration_months), 1) AS avg_duration_months
FROM trials_clean
GROUP BY company
ORDER BY completion_rate_pct DESC;
/* FINDING A5:
   - Highest completion rate: AstraZeneca (86.6%, only 90 stopped);
     also most ongoing trials (347) -> very active pipeline.
   - Lowest completion rate: Novartis (68.5%, 223 stopped).
   - Duration: Pfizer shortest (16.4 months, many Phase 1 trials),
     Roche longest (37.8 months, oncology + late-stage).
   - Caveat: "stopped" can mean business, safety or ethical reasons,
     not only failure. Reasons are not in the dataset.
*/
