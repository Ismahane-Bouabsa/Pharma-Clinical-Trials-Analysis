select sponsor,
case 
when sponsor like '%roche%' or sponsor like '%genentech%' then 'Roche'
when sponsor like '%novartis%' or sponsor like '%tourmaline%' then 'Novartis'
when sponsor like '%pfizer%' or sponsor like '%array%' or sponsor like '%metsera%' then 'Pfizer'
when sponsor like '%astrazeneca%' then 'AstraZeneca'
else 'others'
end as company, 
count(*) as trails 
from trials_raw_data
group by sponsor, company 
order by company, sponsor; 
select statu, 
case 
when statu ='completed'then 'completed'
when statu in ('terminated' ,'withdrawn' , 'suspended') then 'stopped'
when statu in ('recruiting','active_not_recruiting','not_yet_recruiting','enrolling_by_invitation')then 'ongoing'
else 'unknown'
end as status_group, 
count(*)  as trials 
from trials_raw_data
group by statu,status_group
order by status_group, trials desc; 
select phases, 
case 
when phases in ('phase1', 'early_phase1') then 'phase 1'
when phases = 'PHASE1|PHASE2' then 'phase 1/2'
when phases = 'phase2' then 'phase 2'
when phases = 'PHASE2|PHASE3' then 'phase2/3'
when phases = 'phase3' then 'phase 3'
when phases = 'phase4' then 'phase 4' 
else 'Not applicable'
end as phase, 
count(*) as trials
from trials_raw_data 
group by phases,phase 
order by phase; 
select 
case 
when conditions like '%cancer%' or conditions like '% tumor%' 
or conditions like '%carcinoma%' or conditions like '%lymphoma%' 
or conditions like '%leukemia%' or conditions like '% myeloma%' 
or conditions like '%melanoma%' or conditions like '%neoplasm%' then 'oncology'
  WHEN conditions LIKE '%alzheimer%' OR conditions LIKE '%parkinson%'
          OR conditions LIKE '%multiple sclerosis%' OR conditions LIKE '%migraine%'
          OR conditions LIKE '%epilep%' OR conditions LIKE '%spinal muscular%' THEN 'Neurology'
        WHEN conditions LIKE '%arthritis%' OR conditions LIKE '%psoriasis%'
          OR conditions LIKE '%lupus%' OR conditions LIKE '%crohn%'
          OR conditions LIKE '%colitis%' OR conditions LIKE '%dermatitis%'
          OR conditions LIKE '%urticaria%' THEN 'Immunology'
        WHEN conditions LIKE '%diabetes%' OR conditions LIKE '%heart%'
          OR conditions LIKE '%cardi%' OR conditions LIKE '%hypertension%'
          OR conditions LIKE '%obesity%' OR conditions LIKE '%cholesterol%'
          OR conditions LIKE '%kidney%' THEN 'Cardiovascular & Metabolic'
        WHEN conditions LIKE '%covid%' OR conditions LIKE '%hiv%'
          OR conditions LIKE '%hepatitis%' OR conditions LIKE '%influenza%'
          OR conditions LIKE '%infection%' OR conditions LIKE '%pneumococcal%' THEN 'Infectious Diseases'
        WHEN conditions LIKE '%asthma%' OR conditions LIKE '%copd%'
          OR conditions LIKE '%pulmonary%' THEN 'Respiratory'
        WHEN conditions LIKE '%macular%' OR conditions LIKE '%retin%'
          OR conditions LIKE '%glaucoma%' OR conditions LIKE '%eye%' THEN 'Ophthalmology'
          WHEN conditions LIKE '%healthy%' THEN 'Healthy Volunteers'
        ELSE 'Other'
        end as disease_area, 
        count(*) as trials 
        from trials_raw_data
        group by disease_area
        order by trials desc; 
select 
enrollment as raw_enrollment, 
cast(nullif(nullif(enrollment,''),0) as signed)as clean_enrollment 
from trials_raw_data 
order by cast(enrollment as signed) desc
limit 50;
DESCRIBE trials_raw_data;
-- STEP 7: create the clean view
USE pharma_portfolio;

CREATE OR REPLACE VIEW trials_clean AS
SELECT
    nct_id,
    title,
    -- STEP 1: company
    CASE
        WHEN sponsor LIKE '%roche%' OR sponsor LIKE '%genentech%' THEN 'Roche'
        WHEN sponsor LIKE '%novartis%' OR sponsor LIKE '%tourmaline%' THEN 'Novartis'
        WHEN sponsor LIKE '%pfizer%' OR sponsor LIKE '%array%'
             OR sponsor LIKE '%metsera%' THEN 'Pfizer'
        WHEN sponsor LIKE '%astrazeneca%' THEN 'AstraZeneca'
        ELSE 'Other'
    END AS company,
    -- STEP 2: status group
    statu AS status_detail,
    CASE
        WHEN statu = 'COMPLETED' THEN 'Completed'
        WHEN statu IN ('TERMINATED', 'WITHDRAWN', 'SUSPENDED') THEN 'Stopped'
        WHEN statu IN ('RECRUITING', 'ACTIVE_NOT_RECRUITING',
                       'NOT_YET_RECRUITING', 'ENROLLING_BY_INVITATION') THEN 'Ongoing'
        ELSE 'Unknown'
    END AS status_group,
    -- STEP 3: phase
    CASE
        WHEN phases IN ('PHASE1', 'EARLY_PHASE1') THEN 'Phase 1'
        WHEN phases = 'PHASE1|PHASE2' THEN 'Phase 1/2'
        WHEN phases = 'PHASE2'        THEN 'Phase 2'
        WHEN phases = 'PHASE2|PHASE3' THEN 'Phase 2/3'
        WHEN phases = 'PHASE3'        THEN 'Phase 3'
        WHEN phases = 'PHASE4'        THEN 'Phase 4'
        ELSE 'Not applicable'
    END AS phase,
    -- STEP 4: disease area
     CASE
        WHEN conditions LIKE '%cancer%' OR conditions LIKE '%tumor%'
          OR conditions LIKE '%carcinoma%' OR conditions LIKE '%lymphoma%'
          OR conditions LIKE '%leukemia%' OR conditions LIKE '%myeloma%'
          OR conditions LIKE '%melanoma%' OR conditions LIKE '%neoplasm%'
          OR conditions LIKE '%malignan%' OR conditions LIKE '%myelodysplastic%' THEN 'Oncology'
        WHEN conditions LIKE '%anemia%' OR conditions LIKE '%sickle%'
          OR conditions LIKE '%hemoglobin%' OR conditions LIKE '%hemolytic%'
          OR conditions LIKE '%hemophilia%' OR conditions LIKE '%thrombocytopenia%' THEN 'Hematology'
        WHEN conditions LIKE '%alzheimer%' OR conditions LIKE '%parkinson%'
          OR conditions LIKE '%multiple sclerosis%' OR conditions LIKE '%migraine%'
          OR conditions LIKE '%epilep%' OR conditions LIKE '%spinal muscular%'
          OR conditions LIKE '%huntington%' OR conditions LIKE '%schizophrenia%' THEN 'Neurology'
        WHEN conditions LIKE '%arthritis%' OR conditions LIKE '%psoriasis%'
          OR conditions LIKE '%lupus%' OR conditions LIKE '%crohn%'
          OR conditions LIKE '%colitis%' OR conditions LIKE '%dermatitis%'
          OR conditions LIKE '%urticaria%' OR conditions LIKE '%spondylitis%'
          OR conditions LIKE '%sjogren%' OR conditions LIKE '%polymyalgia%'
          OR conditions LIKE '%hidradenitis%' OR conditions LIKE '%myasthenia%'
          OR conditions LIKE '%pruritus%' OR conditions LIKE '%allerg%' THEN 'Immunology'
        WHEN conditions LIKE '%diabetes%' OR conditions LIKE '%heart%'
          OR conditions LIKE '%cardi%' OR conditions LIKE '%hypertension%'
          OR conditions LIKE '%obesity%' OR conditions LIKE '%cholesterol%'
          OR conditions LIKE '%kidney%' OR conditions LIKE '%coronary%'
          OR conditions LIKE '%atrial%' OR conditions LIKE '%nephropathy%' THEN 'Cardiovascular & Metabolic'
        WHEN conditions LIKE '%covid%' OR conditions LIKE '%hiv%'
          OR conditions LIKE '%hepatitis%' OR conditions LIKE '%influenza%'
          OR conditions LIKE '%infection%' OR conditions LIKE '%pneumococcal%'
          OR conditions LIKE '%malaria%' THEN 'Infectious Diseases'
        WHEN conditions LIKE '%asthma%' OR conditions LIKE '%copd%'
          OR conditions LIKE '%pulmonary%' THEN 'Respiratory'
        WHEN conditions LIKE '%macular%' OR conditions LIKE '%retin%'
          OR conditions LIKE '%glaucoma%' OR conditions LIKE '%eye%'
          OR conditions LIKE '%presbyopia%' OR conditions LIKE '%refractive%' THEN 'Ophthalmology'
        WHEN conditions LIKE '%healthy%' THEN 'Healthy Volunteers'
        ELSE 'Other'
    END AS disease_area,
    conditions,
    -- STEP 5: enrollment (text -> number, 0 -> NULL)
    CAST(NULLIF(NULLIF(enrollment, ''), '0') AS SIGNED) AS enrollment,
    -- STEP 6: dates
    STR_TO_DATE(start_date, '%Y-%m-%d')       AS start_date,
    STR_TO_DATE(completion_date, '%Y-%m-%d')  AS completion_date,
    YEAR(STR_TO_DATE(start_date, '%Y-%m-%d')) AS start_year,
    CASE
        WHEN statu = 'COMPLETED' THEN
            TIMESTAMPDIFF(MONTH,
                STR_TO_DATE(start_date, '%Y-%m-%d'),
                STR_TO_DATE(completion_date, '%Y-%m-%d'))
    END AS duration_months
FROM trials_raw_data
WHERE study_type = 'INTERVENTIONAL';

