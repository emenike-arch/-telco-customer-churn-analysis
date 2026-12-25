
CREATE TABLE telco_churn (
    customerID VARCHAR(50),
    gender VARCHAR(10),
    SeniorCitizen INT,
    Partner VARCHAR(5),
    Dependents VARCHAR(5),
    tenure INT,
    PhoneService VARCHAR(5),
    MultipleLines VARCHAR(25),
    InternetService VARCHAR(25),
    OnlineSecurity VARCHAR(25),
    OnlineBackup VARCHAR(25),
    DeviceProtection VARCHAR(25),
    TechSupport VARCHAR(25),
    StreamingTV VARCHAR(25),
    StreamingMovies VARCHAR(25),
    Contract VARCHAR(25),
    PaperlessBilling VARCHAR(5),
    PaymentMethod VARCHAR(50),
    MonthlyCharges NUMERIC(10, 2),
    TotalCharges VARCHAR(50),
    Churn VARCHAR(5)
);



SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customerID) AS unique_customers
FROM telco_churn;



--Find & Fixing the Broken Money Column
--Step 1: Spot the Dirty Data

SELECT customerID, tenure, MonthlyCharges, TotalCharges
FROM telco_churn
WHERE TRIM(TotalCharges) = '';


--Step 2: Clean and Convert TotalCharges to Real Money

UPDATE telco_churn
SET TotalCharges = '0'
WHERE TRIM(TotalCharges) = '';

ALTER TABLE telco_churn
ALTER COLUMN TotalCharges TYPE NUMERIC(10, 2)
USING TotalCharges::NUMERIC(10, 2);


--Quick Verification Query (Proof Your Data Is Clean)

-- Verify that the 11 new customers (tenure = 0) now have 0.00 in TotalCharges
SELECT customerID, tenure, MonthlyCharges, TotalCharges
FROM telco_churn
WHERE tenure = 0;

-- QUESTION 1: What is our overall churn rate, and how much monthly revenue are we losing?
-- Question 1: Overall Churn Rate & Monthly Revenue Lost
SELECT 
    Churn,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS churn_percentage,
    SUM(MonthlyCharges) AS total_monthly_revenue
FROM telco_churn
GROUP BY Churn;

--Breakdown of the Functions:

--• GROUP BY Churn: Splits the 7,043 customers into two buckets (Yes = left the company, No = stayed).
--• COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(): Calculates the percentage of each bucket. SUM(COUNT(*)) OVER() is a window function that grabs the grand total (7,043) without collapsing the two rows. (Multiplying by 100.0 with a decimal prevents PostgreSQL from rounding percentages down to 0).
--• ROUND(..., 2): Rounds the messy decimal percentage to 2 decimal places (e.g., 26.54%).
--• SUM(MonthlyCharges): Adds up all the monthly bills for each group so leadership sees the exact dollar amount walking out the door every month.

-- Question 2: 
-- Question 2: Churn rate and lost revenue by Contract Type
SELECT 
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END) AS monthly_revenue_lost
FROM telco_churn
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

--• Breakdown:
	--• CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END: Acts like an IF formula in Excel. It assigns a 1 to every customer who left and a 0 to everyone who stayed, then SUM(...) adds up the 1s to count the churners inside each contract bucket.
	--• GROUP BY Contract: Groups the results into the 3 contract types (Month-to-month, One year, Two year).
	--• ORDER BY churn_rate_pct DESC: Sorts the table from the highest churn rate down to the lowest (DESC = descending).

-- Question 3: Churn rate by Internet Service Type

SELECT 
    InternetService,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_bill
FROM telco_churn
GROUP BY InternetService
ORDER BY churn_rate_pct DESC;

--• Breakdown:
	--• AVG(MonthlyCharges): Calculates the average monthly bill for each internet tier so we can see if high prices are pushing customers away.

-- Question 4: Churn rate by Customer Tenure (Loyalty Stage)
--(To find out how long customers stay before they quit (tenure). Leadership needs to know if people leave in the first few months or after several years.)
SELECT 
    CASE 
        WHEN tenure <= 12 THEN '0-1 Year (New)'
        WHEN tenure <= 24 THEN '1-2 Years'
        WHEN tenure <= 48 THEN '2-4 Years'
        ELSE '4+ Years (Loyal)'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_churn
GROUP BY tenure_group
ORDER BY churn_rate_pct DESC;


--Breakdown of the New Functions:
--• CASE WHEN ... END AS tenure_group: Creates custom buckets (just like grouping ages into ranges). Since tenure is measured in months, <= 12 puts everyone in their first 12 months into a '0-1 Year (New)' group.
--• ELSE '4+ Years (Loyal)': Catches everyone who didn't fit into the first three buckets (anyone over 48 months).
--• GROUP BY tenure_group: Tells PostgreSQL to group the counts and percentages using the new custom buckets we just created.

--SUMMARY:
1. Headline Problem: 26.54% churn rate costing $139,130.85/month.
2. Root Cause 1 (Contract): Month-to-month customers churn at 42.71% and drive $120.8K of that monthly loss.
3. Root Cause 2 (Product/Price): Fiber optic users churn at 41.89% while paying the highest average bill ($91.50/mo).
4. Root Cause 3 (Onboarding): 47.44% of new customers leave within their first 12 months.

