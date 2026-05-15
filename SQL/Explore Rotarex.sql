/*Rotarex - compares Rotarex to several Penumbra thrombectomy devices

Time Horizon (Data Pull Window)
January 1, 2021 – December 31, 2024


  */

USE ROLE TST_HEOR_ANALYTICS_WU;

USE DATABASE TST_HEOR_SB;
USE SCHEMA SANDBOX;
USE WAREHOUSE TST_HEOR_ANALYTICS;


SET start_date = '2020-01-01';
SET stop_date  = '2024-12-31';
/*Patient Base */
 CREATE OR REPLACE TEMP TABLE PAT_BASE AS 
 SELECT DISTINCT PAT_KEY,medrec_key,a.prov_id,ADMIT_DATE,DISCHARGE_DATE,year(admit_date) AS adm_year
 ,I_O_IND,AGE,
 CASE WHEN AGE <18 THEN '0-18'
        WHEN AGE BETWEEN 18 AND 44 THEN '18-44'
        WHEN AGE BETWEEN 44 AND 64 THEN '45-64'
        WHEN AGE >=65 THEN '>=65'
        ELSE NULL END AS AGE_GROUP 
 ,GENDER,LOS
 ,CASE WHEN STD_PAYOR_DESC LIKE '%MEDICAID%' THEN 'MEDICAID'
        WHEN STD_PAYOR_DESC LIKE '%MEDICARE%' THEN 'MEDICARE'
        WHEN STD_PAYOR_DESC LIKE '%COMMERCIAL%' THEN 'COMMERCIAL'
        WHEN STD_PAYOR_DESC LIKE '%MANAGED%' THEN 'MANAGED CARE'
        ELSE 'OTHER' END AS PAYOR
,URBAN_RURAL,beds_grp,teaching
 FROM TST_HEOR_RAW.PREMIER.PHD_PATDEMO_2025July AS a 
 LEFT JOIN TST_HEOR_RAW.PREMIER.PHD_payor_2025june AS b ON a.std_payor=b.std_payor
 LEFT JOIN TST_HEOR_RAW.PREMIER.phd_providers_2025july AS p ON a.prov_id =p.prov_id
 WHERE admit_date BETWEEN $start_date AND $stop_date  ;

 
/*ICD 10 identifiers */
/*Disease/Condition Identification
ICD-10-CM codes
Code	Description
I74.3	Embolism and thrombosis of arteries of the lower extremities
I74.4	Embolism and thrombosis of arteries of extremities, unspecified
I74.5	Embolism and thrombosis of iliac artery
I74.8	Embolism and thrombosis of other arteries
I74.9	Embolism and thrombosis of unspecified artery
I75.021	Atheroembolism of right lower extremity
I75.022	Atheroembolism of left lower extremity
I75.023	Atheroembolism of bilateral lower extremities
I75.029	Atheroembolism of unspecified lower extremity
I82.401	Acute embolism and thrombosis of unspecified deep veins of right lower extremity
I82.402	Acute embolism and thrombosis of unspecified deep veins of left lower extremity
I82.403	Acute embolism and thrombosis of unspecified deep veins of lower extremity, bilateral
I82.409	Acute embolism and thrombosis of unspecified deep veins of unspecified lower extremity
I82.411	Acute embolism and thrombosis of right femoral vein
I82.412	Acute embolism and thrombosis of left femoral vein
I82.413	Acute embolism and thrombosis of femoral vein, bilateral
I82.419	Acute embolism and thrombosis of unspecified femoral vein
I82.421	Acute embolism and thrombosis of right iliac vein
I82.422	Acute embolism and thrombosis of left iliac vein
I82.423	Acute embolism and thrombosis of iliac vein, bilateral
I82.429	Acute embolism and thrombosis of unspecified iliac vein
I82.431	Acute embolism and thrombosis of right popliteal vein
I82.432	Acute embolism and thrombosis of left popliteal vein
I82.433	Acute embolism and thrombosis of popliteal vein, bilateral
I82.439	Acute embolism and thrombosis of unspecified popliteal vein
I82.441	Acute embolism and thrombosis of right tibial vein
I82.442	Acute embolism and thrombosis of left tibial vein
I82.443	Acute embolism and thrombosis of tibial vein, bilateral
I82.449	Acute embolism and thrombosis of unspecified tibial vein
I82.451	Acute embolism and thrombosis of right peroneal vein
I82.452	Acute embolism and thrombosis of left peroneal vein
I82.453	Acute embolism and thrombosis of peroneal vein, bilateral
I82.459	Acute embolism and thrombosis of unspecified peroneal vein
I82.461	Acute embolism and thrombosis of right calf muscular vein
I82.462	Acute embolism and thrombosis of left calf muscular vein
I82.463	Acute embolism and thrombosis of calf muscular vein, bilateral
I82.469	Acute embolism and thrombosis of unspecified calf muscular vein
I82.491	Acute embolism and thrombosis of other specified deep vein of right lower extremity
I82.492	Acute embolism and thrombosis of other specified deep vein of left lower extremity
I82.493	Acute embolism and thrombosis of other specified deep vein of lower extremity, bilateral
I82.499	Acute embolism and thrombosis of other specified deep vein of unspecified lower extremity
I82.4Y1	Acute embolism and thrombosis of unspecified deep veins of right proximal lower extremity
I82.4Y2	Acute embolism and thrombosis of unspecified deep veins of left proximal lower extremity
I82.4Y3	Acute embolism and thrombosis of unspecified deep veins of proximal lower extremity, bilateral
I82.4Y9	Acute embolism and thrombosis of unspecified deep veins of unspecified proximal lower extremity
I82.4Z1	Acute embolism and thrombosis of unspecified deep veins of right distal lower extremity
I82.4Z2	Acute embolism and thrombosis of unspecified deep veins of left distal lower extremity
I82.4Z3	Acute embolism and thrombosis of unspecified deep veins of distal lower extremity, bilateral
I82.4Z9	Acute embolism and thrombosis of unspecified deep veins of unspecified distal lower extremity
I82.501	Chronic embolism and thrombosis of unspecified deep veins of right lower extremity
I82.502	Chronic embolism and thrombosis of unspecified deep veins of left lower extremity
I82.503	Chronic embolism and thrombosis of unspecified deep veins of lower extremity, bilateral
I82.509	Chronic embolism and thrombosis of unspecified deep veins of unspecified lower extremity
I82.511	Chronic embolism and thrombosis of right femoral vein
I82.512	Chronic embolism and thrombosis of left femoral vein
I82.513	Chronic embolism and thrombosis of femoral vein, bilateral
I82.519	Chronic embolism and thrombosis of unspecified femoral vein
I82.521	Chronic embolism and thrombosis of right iliac vein
I82.522	Chronic embolism and thrombosis of left iliac vein
I82.523	Chronic embolism and thrombosis of iliac vein, bilateral
I82.529	Chronic embolism and thrombosis of unspecified iliac vein
I82.531	Chronic embolism and thrombosis of right popliteal vein
I82.532	Chronic embolism and thrombosis of left popliteal vein
I82.533	Chronic embolism and thrombosis of popliteal vein, bilateral
I82.539	Chronic embolism and thrombosis of unspecified popliteal vein
I82.541	Chronic embolism and thrombosis of right tibial vein
I82.542	Chronic embolism and thrombosis of left tibial vein
I82.543	Chronic embolism and thrombosis of tibial vein, bilateral
I82.549	Chronic embolism and thrombosis of unspecified tibial vein
I82.551	Chronic embolism and thrombosis of right peroneal vein
I82.552	Chronic embolism and thrombosis of left peroneal vein
I82.553	Chronic embolism and thrombosis of peroneal vein, bilateral

I82.559	Chronic embolism and thrombosis of unspecified peroneal vein

I82.561	Chronic embolism and thrombosis of right calf muscular vein

I82.562	Chronic embolism and thrombosis of left calf muscular vein


I82.563	Chronic embolism and thrombosis of calf muscular vein, bilateral

I82.569	Chronic embolism and thrombosis of unspecified calf muscular vein

I82.591	Chronic embolism and thrombosis of other specified deep vein of right lower extremity

I82.592	Chronic embolism and thrombosis of other specified deep vein of left lower extremity

I82.593	Chronic embolism and thrombosis of other specified deep vein of lower extremity, bilateral

I82.599	Chronic embolism and thrombosis of other specified deep vein of unspecified lower extremity

I82.5Y1	Chronic embolism and thrombosis of unspecified deep veins of right proximal lower extremity

I82.5Y2	Chronic embolism and thrombosis of unspecified deep veins of left proximal lower extremity

I82.5Y3	Chronic embolism and thrombosis of unspecified deep veins of proximal lower extremity, bilateral

I82.5Y9	Chronic embolism and thrombosis of unspecified deep veins of unspecified proximal lower extremity

I82.5Z1	Chronic embolism and thrombosis of unspecified deep veins of right distal lower extremity

I82.5Z2	Chronic embolism and thrombosis of unspecified deep veins of left distal lower extremity

I82.5Z3	Chronic embolism and thrombosis of unspecified deep veins of distal lower extremity, bilateral


 */
CREATE OR REPLACE TEMP TABLE PAT_ICD_DX AS 
SELECT *
FROM  TST_HEOR_RAW.PREMIER.PHD_PATICD_DIAG_2025JULY
WHERE ICD_VERSION =10 AND ICD_CODE IN ('I74.3','I74.4','I74.5','I74.8','I74.9','I75.021','I75.022','I75.023','I75.029'
,'I82.401','I82.402','I82.403','I82.409','I82.411','I82.412','I82.413','I82.419','I82.421','I82.422','I82.423','I82.429'
,'I82.431','I82.432','I82.433','I82.439','I82.441','I82.442','I82.443','I82.449','I82.451','I82.452','I82.453','I82.459'
,'I82.461','I82.462','I82.463','I82.469','I82.491','I82.492','I82.493','I82.499','I82.4Y1','I82.4Y2','I82.4Y3','I82.4Y9'
,'I82.4Z1','I82.4Z2','I82.4Z3','I82.4Z9','I82.501','I82.502','I82.503','I82.509','I82.511','I82.512','I82.513','I82.519'
,'I82.521','I82.522','I82.523','I82.529','I82.531','I82.532','I82.533','I82.539','I82.541','I82.542','I82.543','I82.549'
,'I82.551','I82.552','I82.553','I82.559','I82.561','I82.562','I82.563','I82.569','I82.591','I82.592','I82.593','I82.599'
,'I82.5Y1','I82.5Y2','I82.5Y3','I82.5Y9','I82.5Z1','I82.5Z2','I82.5Z3','I82.5Z9');


  
 /*ICD PCS identifier */
 /*Procedure Identification
ICD-10-PCS codes
Code	Description
04CC3ZZ 	Extirpation of Matter from Right Common Iliac Artery, Percutaneous Approach 
04CD3ZZ 	Extirpation of Matter from Left Common Iliac Artery, Percutaneous Approach 
04CE3ZZ 	Extirpation of Matter from Right Internal Iliac Artery, Percutaneous Approach 
04CF3ZZ 	Extirpation of Matter from Left Internal Iliac Artery, Percutaneous Approach 
04CH3ZZ 	Extirpation of Matter from Right External Iliac Artery, Percutaneous Approach 
04CJ3ZZ 	Extirpation of Matter from Left External Iliac Artery, Percutaneous Approach 
04CK3ZZ 	Extirpation of Matter from Right Femoral Artery, Percutaneous Approach 
04CL3ZZ 	Extirpation of Matter from Left Femoral Artery, Percutaneous Approach 
04CM3ZZ 	Extirpation of Matter from Right Popliteal Artery, Percutaneous Approach 
04CN3ZZ 	Extirpation of Matter from Left Popliteal Artery, Percutaneous Approach 
04CP3ZZ 	Extirpation of Matter from Right Anterior Tibial Artery, Percutaneous Approach 
04CQ3ZZ 	Extirpation of Matter from Left Anterior Tibial Artery, Percutaneous Approach 
04CR3ZZ 	Extirpation of Matter from Right Posterior Tibial Artery, Percutaneous Approach 
04CS3ZZ 	Extirpation of Matter from Left Posterior Tibial Artery, Percutaneous Approach 
04CT3ZZ 	Extirpation of Matter from Right Peroneal Artery, Percutaneous Approach 
04CU3ZZ 	Extirpation of Matter from Left Peroneal Artery, Percutaneous Approach 
04CV3ZZ 	Extirpation of Matter from Right Foot Artery, Percutaneous Approach 
04CW3ZZ 	Extirpation of Matter from Left Foot Artery, Percutaneous Approach 
04CY3ZZ 	Extirpation of Matter from Lower Artery, Percutaneous Approach 


Code	Description
06CC3ZZ 	Extirpation of Matter from Right Common Iliac Vein, Percutaneous Approach 
06CD3ZZ 	Extirpation of Matter from Left Common Iliac Vein, Percutaneous Approach 
06CF3ZZ 	Extirpation of Matter from Right External Iliac Vein, Percutaneous Approach 
06CG3ZZ 	Extirpation of Matter from Left External Iliac Vein, Percutaneous Approach 
06CH3ZZ 	Extirpation of Matter from Right Hypogastric Vein, Percutaneous Approach 
06CJ3ZZ 	Extirpation of Matter from Left Hypogastric Vein, Percutaneous Approach 
06CM3ZZ 	Extirpation of Matter from Right Femoral Vein, Percutaneous Approach 
06CN3ZZ 	Extirpation of Matter from Left Femoral Vein, Percutaneous Approach 
06CP3ZZ 	Extirpation of Matter from Right Saphenous Vein, Percutaneous Approach 
06CQ3ZZ 	Extirpation of Matter from Left Saphenous Vein, Percutaneous Approach 
06CT3ZZ 	Extirpation of Matter from Right Foot Vein, Percutaneous Approach 
06CV3ZZ 	Extirpation of Matter from Left Foot Vein, Percutaneous Approach 
06CY3ZZ 	Extirpation of Matter from Lower Vein, Percutaneous Approach 
 */


 CREATE OR REPLACE TEMP TABLE PAT_ICD_PCS AS 
 SELECT *
 FROM  TST_HEOR_RAW.PREMIER.PHD_PATICD_PROC_2025JULY
 WHERE ICD_VERSION =10 AND ICD_CODE IN ('04CC3ZZ','04CD3ZZ','04CE3ZZ','04CF3ZZ','04CH3ZZ','04CJ3ZZ'
 ,'04CK3ZZ','04CL3ZZ','04CM3ZZ','04CN3ZZ','04CP3ZZ','04CQ3ZZ','04CR3ZZ','04CS3ZZ','04CT3ZZ','04CU3ZZ','04CV3ZZ'
 ,'04CW3ZZ','04CY3ZZ','06CC3ZZ','06CD3ZZ','06CF3ZZ','06CG3ZZ','06CH3ZZ','06CJ3ZZ','06CM3ZZ','06CN3ZZ','06CP3ZZ'
 ,'06CQ3ZZ','06CT3ZZ','06CV3ZZ','06CY3ZZ') AND PROC_DATE BETWEEN $start_date AND $stop_date ;

  
 /*CPT identifier */
 /*Procedure Identification
CPT codes
Code	Description
37184	Primary percutaneous transluminal mechanical thrombectomy, noncoronary, non-intracranial, arterial or arterial bypass graft, including fluoroscopic guidance and intraprocedural pharmacological thrombolytic injection(s); initial vessel
37185	Primary percutaneous transluminal mechanical thrombectomy, noncoronary, non-intracranial, arterial or arterial bypass graft, including fluoroscopic guidance and intraprocedural pharmacological thrombolytic injection(s); second and all subsequent vessel(s) within the same vascular family (List separately in addition to code for primary mechanical thrombectomy procedure)
37186	Secondary percutaneous transluminal thrombectomy (eg, nonprimary mechanical, snare basket, suction technique), noncoronary, non-intracranial, arterial or arterial bypass graft, including fluoroscopic guidance and intraprocedural pharmacological thrombolytic injections, provided in conjunction with another percutaneous intervention other than primary mechanical thrombectomy (List separately in addition to code for primary procedure)
37187	Percutaneous transluminal mechanical thrombectomy, vein(s), including intraprocedural pharmacological thrombolytic injections and fluoroscopic guidance
37188	Percutaneous transluminal mechanical thrombectomy, vein(s), including intraprocedural pharmacological thrombolytic injections and fluoroscopic guidance, repeat treatment on subsequent day during course of thrombolytic therapy
 */
CREATE OR REPLACE TEMP TABLE PAT_CPT AS 
SELECT * 
FROM TST_HEOR_RAW.PREMIER.phd_patcpt_2025july
WHERE CPT_CODE IN ('37184','37185','37186','37187','37188') AND PROC_DATE BETWEEN $start_date AND $stop_date ;
 

 /*product identifier */
 /*Product Identification
Product Name(s)
Rotarex and Penumbra
Product SKUs
Code	Description
80236	Rotarex 6F x 110cm
80237	Rotarex 6F x 135 cm
80238	Rotarex 8F x 85 cm
80239	Rotarex 8F x 110 cm
CAT6	Penumbra Indigo CAT 6
CAT5	Indigo 5
CAT3	Indigo 3
LITNG7XTORQ130	Penumbra Indigo 7 XTORQ Tip + Lightning Aspiration Tubing
CAT7DKIT	Indigo 7D XTORQ Tip + Dynamic Aspiration Tubing
CAT8XTORQ115	Indigo 8 XTorq Tip
CAT8TORQ85	Indigo 8 Torq Tip
CAT8STR85	Indigo 8 Straight Tip
CATRXKIT	Indigo CAT RX +
CAT8XTORQ115KIT	Indigo 8 XTORQ Tip +
CAT8TORQ85KIT	Indigo 8 TORQ Tip +
CAT8STR85KIT	Indigo 8 Straight Tip
CAT6KIT	Indigo 6 +
CAT5KIT	Indigo 5 +
CAT3KIT	Indigo 3 +
*/	
	
	


CREATE OR REPLACE TEMP TABLE PAT_PRODUCT_rotarex AS 
SELECT DISTINCT a.PAT_KEY,
       b.HOSP_CHG_DESC,
       c.STD_CHG_DESC,
       c.CLIN_DTL_DESC,
       CASE WHEN lower(trim(b.HOSP_CHG_DESC)) LIKE '%rotarex%'
           THEN 'Rotarex' 
         ELSE NULL
       END AS PRODUCT_PLATFORM
FROM TST_HEOR_RAW.PREMIER.PHD_PATBILL_2025JULY AS a 
INNER JOIN TST_HEOR_RAW.PREMIER.PHD_HOSPCHG_2025JULY AS b ON a.HOSP_CHG_ID = b.HOSP_CHG_ID 
INNER JOIN TST_HEOR_RAW.PREMIER.PHD_CHGMSTR_2025JULY AS c ON a.std_chg_code = c.std_chg_code
WHERE lower(trim(b.HOSP_CHG_DESC)) LIKE '%rotarex%';

 
CREATE OR REPLACE TEMP TABLE PAT_PRODUCT_penumbra AS 
SELECT DISTINCT a.PAT_KEY,
       b.HOSP_CHG_DESC,
       c.STD_CHG_DESC,
       c.CLIN_DTL_DESC,
       CASE WHEN (
            (lower(trim(b.HOSP_CHG_DESC)) LIKE '%indigo%' AND
             (lower(trim(c.std_chg_desc)) LIKE '%thrombectomy%' OR lower(trim(c.std_chg_desc)) LIKE '%embolectomy%')
            )
           OR (lower(trim(b.HOSP_CHG_DESC)) LIKE '%indigo%' AND
             (lower(trim(b.HOSP_CHG_DESC)) LIKE '%dynamic aspiration%' OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%straight%')
             )

           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat3%'
                  
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat5%'
          
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat6%'
          
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat7%'

           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat8%'
           OR (lower(trim(b.HOSP_CHG_DESC)) LIKE '%torq%' AND lower(trim(c.std_chg_desc)) LIKE '%tip%')
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%litng7xtorq130%'
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%catrx%'
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%litng7xtorq130%'
           OR lower(trim(c.std_chg_desc)) LIKE '%supplies penumbra%'
             )
           THEN 'Penumbra'
         ELSE 'Other'
       END AS PRODUCT_PLATFORM
FROM TST_HEOR_RAW.PREMIER.PHD_PATBILL_2025JULY AS a 
INNER JOIN TST_HEOR_RAW.PREMIER.PHD_HOSPCHG_2025JULY AS b ON a.HOSP_CHG_ID = b.HOSP_CHG_ID 
INNER JOIN TST_HEOR_RAW.PREMIER.PHD_CHGMSTR_2025JULY AS c ON a.std_chg_code = c.std_chg_code
WHERE lower(trim(c.std_chg_desc)) LIKE '%supplies penumbra%' 
OR lower(trim(std_chg_desc)) LIKE '%catheter%' AND ( 
    lower(trim(b.HOSP_CHG_DESC)) LIKE '%indigo%'  

           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat3%'
                  
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat5%'
          
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat6%'
          
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat7%'

           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%cat8%'
           OR (lower(trim(b.HOSP_CHG_DESC)) LIKE '%torq%' AND lower(trim(c.std_chg_desc)) LIKE '%tip%')
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%litng7xtorq130%'
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%catrx%'
           OR lower(trim(b.HOSP_CHG_DESC)) LIKE '%litng7xtorq130%' 
           );

 
 
CREATE OR REPLACE TEMP TABLE PAT_PRODUCT AS
SELECT *
FROM PAT_PRODUCT_rotarex
WHERE product_platform = 'Rotarex'
UNION 
SELECT *
FROM PAT_PRODUCT_penumbra
WHERE product_platform = 'Penumbra';
 
 
/*
Product Category HCPCS Code(s)
Code	Description
C1757	Catheter, thrombectomy/embolectomy
 */
CREATE OR REPLACE TEMP TABLE PAT_HCPCS AS 
SELECT * 
FROM TST_HEOR_RAW.PREMIER.phd_patcpt_2025july
WHERE CPT_CODE IN ('C1757') AND PROC_DATE BETWEEN $start_date AND $stop_date ;

 
 /*Outcomes of Interest
1.	Provide a quantitative summary of episodes of care containing the specified diagnosis, procedure, and product codes.
2.	Create a waterfall table showing the number of patients with follow-up during the defined time period, by year by product platform 
    (Rotarex & Penumbra)
3.	Characterize the patient population and care setting (inpatient vs. outpatient) by product platform 

 */

CREATE OR REPLACE TEMP TABLE PAT_OUTCOMES AS
SELECT DISTINCT b.pat_key,
       b.medrec_key,
       b.admit_date,
       b.discharge_date,
       b.adm_year,
       b.i_o_ind,
       b.age,
       b.age_group,
       b.GENDER,
       b.LOS,
       b.PAYOR,
       b.URBAN_RURAL,
       b.BEDS_GRP,
       b.TEACHING,
       IFF(i.pat_key IS NOT NULL, 1, 0) AS has_icd_dx,
         IFF(pcs.pat_key IS NOT NULL, 1, 0) AS has_icd_pcs,
            IFF(c.pat_key IS NOT NULL, 1, 0) AS has_cpt,
               IFF(h.pat_key IS NOT NULL, 1, 0) AS has_hcpcs,
                  IFF(prod.product_platform = 'Rotarex',1,0) AS has_rotarex,
                     IFF(prod.product_platform = 'Penumbra',1,0) AS has_penumbra
FROM PAT_BASE b
LEFT JOIN PAT_ICD_DX i ON b.PAT_KEY = i.PAT_KEY
LEFT JOIN PAT_ICD_PCS pcs ON b.PAT_KEY = pcs.PAT_KEY
LEFT JOIN PAT_CPT c ON b.PAT_KEY = c.PAT_KEY
LEFT JOIN PAT_HCPCS h ON b.PAT_KEY = h.PAT_KEY
LEFT JOIN PAT_PRODUCT prod ON b.PAT_KEY = prod.PAT_KEY
;
 






CREATE OR REPLACE TEMP TABLE PAT_WATERFALL_ROTAREX AS
WITH ROTAREX_PATIENTS AS (
  SELECT DISTINCT PAT_KEY
  FROM PAT_PRODUCT
  WHERE PRODUCT_PLATFORM = 'Rotarex'
),
ROTAREX_INDEX AS (
  SELECT po.PAT_KEY,
         po.MEDREC_KEY,
         po.ADM_YEAR,
         'Rotarex' AS PRODUCT_PLATFORM,
         po.ADMIT_DATE,
         po.DISCHARGE_DATE,
         ROW_NUMBER() OVER (PARTITION BY po.MEDREC_KEY ORDER BY po.ADMIT_DATE, po.PAT_KEY) AS rn
  FROM PAT_OUTCOMES po
  JOIN ROTAREX_PATIENTS r ON po.PAT_KEY = r.PAT_KEY
  WHERE has_icd_dx = 1
    AND (has_icd_pcs = 1 OR has_cpt = 1 OR has_hcpcs = 1)
),
ROTAREX_FOLLOWUP AS (
  SELECT
    i.PAT_KEY,
    i.ADM_YEAR,
    i.PRODUCT_PLATFORM,
    MIN(DATEDIFF(day, i.DISCHARGE_DATE, f.ADMIT_DATE)) AS FIRST_FOLLOWUP_DAYS
  FROM ROTAREX_INDEX i
  JOIN PAT_OUTCOMES f
    ON i.MEDREC_KEY = f.MEDREC_KEY
   AND f.ADMIT_DATE > i.DISCHARGE_DATE
   AND f.ADMIT_DATE <= DATEADD(day, 730, i.DISCHARGE_DATE)
  WHERE i.rn = 1
  GROUP BY i.PAT_KEY, i.ADM_YEAR, i.PRODUCT_PLATFORM
)
SELECT
  i.ADM_YEAR,
  COUNT(DISTINCT i.PAT_KEY) AS N_INDEX_PATIENTS,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS IS NOT NULL, i.PAT_KEY, NULL)) AS N_PATIENTS_WITH_FOLLOWUP_2YRS,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 1 AND 183, i.PAT_KEY, NULL)) AS N_FOLLOWUP_1_183,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 184 AND 365, i.PAT_KEY, NULL)) AS N_FOLLOWUP_184_365,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 366 AND 548, i.PAT_KEY, NULL)) AS N_FOLLOWUP_366_548,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 549 AND 730, i.PAT_KEY, NULL)) AS N_FOLLOWUP_549_730
FROM ROTAREX_INDEX i
LEFT JOIN ROTAREX_FOLLOWUP f
  ON i.PAT_KEY = f.PAT_KEY
 AND i.ADM_YEAR = f.ADM_YEAR
 AND i.PRODUCT_PLATFORM = f.PRODUCT_PLATFORM
WHERE i.rn = 1
GROUP BY i.ADM_YEAR;



CREATE OR REPLACE TEMP TABLE PAT_WATERFALL_PENUMBRA AS
WITH PENUMBRA_PATIENTS AS (
  SELECT DISTINCT PAT_KEY
  FROM PAT_PRODUCT
  WHERE PRODUCT_PLATFORM = 'Penumbra'
),
PENUMBRA_INDEX AS (
  SELECT po.PAT_KEY,
         po.MEDREC_KEY,
         po.ADM_YEAR,
         'Penumbra' AS PRODUCT_PLATFORM,
         po.ADMIT_DATE,
         po.DISCHARGE_DATE,
         ROW_NUMBER() OVER (PARTITION BY po.MEDREC_KEY ORDER BY po.ADMIT_DATE, po.PAT_KEY) AS rn
  FROM PAT_OUTCOMES po
  JOIN PENUMBRA_PATIENTS p ON po.PAT_KEY = p.PAT_KEY
  WHERE has_icd_dx = 1
    AND (has_icd_pcs = 1 OR has_cpt = 1 OR has_hcpcs = 1)
),
PENUMBRA_FOLLOWUP AS (
  SELECT
    i.PAT_KEY,
    i.ADM_YEAR,
    i.PRODUCT_PLATFORM,
    MIN(DATEDIFF(day, i.DISCHARGE_DATE, f.ADMIT_DATE)) AS FIRST_FOLLOWUP_DAYS
  FROM PENUMBRA_INDEX i
  JOIN PAT_OUTCOMES f
    ON i.MEDREC_KEY = f.MEDREC_KEY
   AND f.ADMIT_DATE > i.DISCHARGE_DATE
   AND f.ADMIT_DATE <= DATEADD(day, 730, i.DISCHARGE_DATE)
  WHERE i.rn = 1
  GROUP BY i.PAT_KEY, i.ADM_YEAR, i.PRODUCT_PLATFORM
)
SELECT
  i.ADM_YEAR,
  COUNT(DISTINCT i.PAT_KEY) AS N_INDEX_PATIENTS,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS IS NOT NULL, i.PAT_KEY, NULL)) AS N_PATIENTS_WITH_FOLLOWUP_2YRS,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 1 AND 183, i.PAT_KEY, NULL)) AS N_FOLLOWUP_1_183,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 184 AND 365, i.PAT_KEY, NULL)) AS N_FOLLOWUP_184_365,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 366 AND 548, i.PAT_KEY, NULL)) AS N_FOLLOWUP_366_548,
  COUNT(DISTINCT IFF(f.FIRST_FOLLOWUP_DAYS BETWEEN 549 AND 730, i.PAT_KEY, NULL)) AS N_FOLLOWUP_549_730
FROM PENUMBRA_INDEX i
LEFT JOIN PENUMBRA_FOLLOWUP f
  ON i.PAT_KEY = f.PAT_KEY
 AND i.ADM_YEAR = f.ADM_YEAR
 AND i.PRODUCT_PLATFORM = f.PRODUCT_PLATFORM
WHERE i.rn = 1
GROUP BY i.ADM_YEAR;



CREATE OR REPLACE TEMP TABLE PAT_CHARACTERISTICS_ROTAREX AS
WITH ROTAREX_PATIENTS AS (
  SELECT DISTINCT PAT_KEY
  FROM PAT_PRODUCT
  WHERE PRODUCT_PLATFORM = 'Rotarex'
)
SELECT
  po.I_O_IND AS CARE_SETTING,
  po.AGE_GROUP,
  COALESCE(po.GENDER, 'Unknown') AS GENDER,
  CASE
    WHEN po.PAYOR IN ('COMMERCIAL', 'MANAGED CARE') THEN 'Commercial or Managed Care'
    WHEN po.PAYOR IN ('MEDICAID', 'MEDICARE') THEN 'Medicaid or Medicare'
    ELSE 'Other'
  END AS PAYOR_GROUP,
  COALESCE(po.TEACHING, 'Unknown') AS TEACHING,
  COALESCE(po.URBAN_RURAL, 'Unknown') AS URBAN_RURAL,
  COALESCE(po.BEDS_GRP, 'Unknown') AS BEDS_GRP,
  COUNT(DISTINCT po.PAT_KEY) AS N_PATIENTS
FROM PAT_OUTCOMES po
JOIN ROTAREX_PATIENTS rp ON po.PAT_KEY = rp.PAT_KEY
GROUP BY
  po.I_O_IND,
  po.AGE_GROUP,
  COALESCE(po.GENDER, 'Unknown'),
  CASE
    WHEN po.PAYOR IN ('COMMERCIAL', 'MANAGED CARE') THEN 'Commercial or Managed Care'
    WHEN po.PAYOR IN ('MEDICAID', 'MEDICARE') THEN 'Medicaid or Medicare'
    ELSE 'Other'
  END,
  COALESCE(po.TEACHING, 'Unknown'),
  COALESCE(po.URBAN_RURAL, 'Unknown'),
  COALESCE(po.BEDS_GRP, 'Unknown');
   
CREATE OR REPLACE TEMP TABLE PAT_CHARACTERISTICS_PENUMBRA AS
WITH PENUMBRA_PATIENTS AS (
  SELECT DISTINCT PAT_KEY
  FROM PAT_PRODUCT
  WHERE PRODUCT_PLATFORM = 'Penumbra'
)
SELECT
  po.I_O_IND AS CARE_SETTING,
  po.AGE_GROUP,
  COALESCE(po.GENDER, 'Unknown') AS GENDER,
  CASE
    WHEN po.PAYOR IN ('COMMERCIAL', 'MANAGED CARE') THEN 'Commercial or Managed Care'
    WHEN po.PAYOR IN ('MEDICAID', 'MEDICARE') THEN 'Medicaid or Medicare'
    ELSE 'Other'
  END AS PAYOR_GROUP,
  COALESCE(po.TEACHING, 'Unknown') AS TEACHING,
  COALESCE(po.URBAN_RURAL, 'Unknown') AS URBAN_RURAL,
  COALESCE(po.BEDS_GRP, 'Unknown') AS BEDS_GRP,
  COUNT(DISTINCT po.PAT_KEY) AS N_PATIENTS
FROM PAT_OUTCOMES po
JOIN PENUMBRA_PATIENTS pp ON po.PAT_KEY = pp.PAT_KEY
GROUP BY
  po.I_O_IND,
  po.AGE_GROUP,
  COALESCE(po.GENDER, 'Unknown'),
  CASE
    WHEN po.PAYOR IN ('COMMERCIAL', 'MANAGED CARE') THEN 'Commercial or Managed Care'
    WHEN po.PAYOR IN ('MEDICAID', 'MEDICARE') THEN 'Medicaid or Medicare'
    ELSE 'Other'
  END,
  COALESCE(po.TEACHING, 'Unknown'),
  COALESCE(po.URBAN_RURAL, 'Unknown'),
  COALESCE(po.BEDS_GRP, 'Unknown');
 
 
CREATE OR REPLACE TEMP TABLE PAT_CHAR_PIVOT_ROTAREX AS
WITH UNION_DATA AS (
  SELECT 'Age Group' AS CHARACTERISTIC_TYPE, AGE_GROUP AS CHARACTERISTIC_VALUE, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_ROTAREX
  UNION ALL
  SELECT 'Gender', GENDER, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_ROTAREX
  UNION ALL
  SELECT 'Payor', PAYOR_GROUP, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_ROTAREX
  UNION ALL
  SELECT 'Teaching', TEACHING, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_ROTAREX
  UNION ALL
  SELECT 'Urban/Rural', URBAN_RURAL, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_ROTAREX
  UNION ALL
  SELECT 'Bed Size', BEDS_GRP, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_ROTAREX
)
SELECT
  'Rotarex' AS PRODUCT,
  CHARACTERISTIC_TYPE,
  CHARACTERISTIC_VALUE,
  SUM(IFF(CARE_SETTING = 'I', N_PATIENTS, 0)) AS INPATIENT,
  SUM(IFF(CARE_SETTING = 'O', N_PATIENTS, 0)) AS OUTPATIENT,
  SUM(N_PATIENTS) AS TOTAL
FROM UNION_DATA
GROUP BY CHARACTERISTIC_TYPE, CHARACTERISTIC_VALUE
ORDER BY CHARACTERISTIC_TYPE, CHARACTERISTIC_VALUE;
 
CREATE OR REPLACE TEMP TABLE PAT_CHAR_PIVOT_PENUMBRA AS
WITH UNION_DATA AS (
  SELECT 'Age Group' AS CHARACTERISTIC_TYPE, AGE_GROUP AS CHARACTERISTIC_VALUE, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_PENUMBRA
  UNION ALL
  SELECT 'Gender', GENDER, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_PENUMBRA
  UNION ALL
  SELECT 'Payor', PAYOR_GROUP, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_PENUMBRA
  UNION ALL
  SELECT 'Teaching', TEACHING, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_PENUMBRA
  UNION ALL
  SELECT 'Urban/Rural', URBAN_RURAL, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_PENUMBRA
  UNION ALL
  SELECT 'Bed Size', BEDS_GRP, CARE_SETTING, N_PATIENTS FROM PAT_CHARACTERISTICS_PENUMBRA
)
SELECT
  'Penumbra' AS PRODUCT,
  CHARACTERISTIC_TYPE,
  CHARACTERISTIC_VALUE,
  SUM(IFF(CARE_SETTING = 'I', N_PATIENTS, 0)) AS INPATIENT,
  SUM(IFF(CARE_SETTING = 'O', N_PATIENTS, 0)) AS OUTPATIENT,
  SUM(N_PATIENTS) AS TOTAL
FROM UNION_DATA
GROUP BY CHARACTERISTIC_TYPE, CHARACTERISTIC_VALUE
ORDER BY CHARACTERISTIC_TYPE, CHARACTERISTIC_VALUE;



-- Tab 1 - Quantitative summary of episodes of care containing the specified diagnosis, procedure, and product codes.
SELECT COUNT(DISTINCT pat_key) AS N_PATIENTS,
            COUNT(DISTINCT IFF(has_icd_dx = 1, PAT_KEY,NULL)) AS N_WITH_ICD_DX,
            COUNT(DISTINCT IFF(has_icd_pcs = 1, PAT_KEY,NULL)) AS N_WITH_ICD_PCS,
            COUNT(DISTINCT IFF(has_cpt = 1, PAT_KEY,NULL)) AS N_WITH_CPT, 
            COUNT(DISTINCT IFF(has_hcpcs = 1,  PAT_KEY,NULL)) AS N_WITH_HCPCS,
            COUNT(DISTINCT IFF(has_rotarex = 1, PAT_KEY,NULL)) AS N_WITH_ROTAREX,
            COUNT(DISTINCT IFF(has_penumbra = 1, PAT_KEY,NULL)) AS N_WITH_PENUMBRA 
   FROM PAT_OUTCOMES;


SELECT COUNT(DISTINCT pat_key) AS N_PATIENTS,
            COUNT(DISTINCT IFF(has_icd_dx = 1, PAT_KEY,NULL)) AS N_WITH_ICD_DX,
            COUNT(DISTINCT IFF(has_icd_dx = 1 AND (has_icd_pcs=1 OR has_cpt=1 OR has_hcpcs=1), PAT_KEY,NULL)) AS N_WITH_DX_W_PCS_CPT_HCPCS,
            COUNT(DISTINCT IFF(has_icd_dx = 1 AND (has_icd_pcs=1 OR has_cpt=1 OR has_hcpcs=1) AND has_rotarex = 1, PAT_KEY,NULL)) AS N_WITH_DX_W_PCS_CPT_HCPCS_WITH_ROTAREX,
            COUNT(DISTINCT IFF(has_icd_dx = 1 AND (has_icd_pcs=1 OR has_cpt=1 OR has_hcpcs=1) AND has_penumbra = 1, PAT_KEY,NULL)) AS N_WITH_DX_W_PCS_CPT_HCPCS_WITH_PENUMBRA
   FROM PAT_OUTCOMES;

--Tab 2 - Waterfall table showing the number of patients with follow-up during the defined time period, by year by product platform (Rotarex & Penumbra)
SELECT * FROM PAT_WATERFALL_ROTAREX;
SELECT * FROM PAT_WATERFALL_PENUMBRA;


--Tab 3 - Characterization of the patient population and care setting (inpatient vs. outpatient) by product platform

SELECT * FROM PAT_CHAR_PIVOT_ROTAREX;
SELECT * FROM  PAT_CHAR_PIVOT_PENUMBRA ;