create database BankingChurn

use bankingchurn

select * from Banking1

select 
count(CustomerId) as total_Customers
from Banking1

--display top 100 Customers
select top 100
*
from Banking1

--count total customers
select 
count(*) as total_customers
from Banking1

--Count churned and retained customers.
SELECT
    Exited,
    COUNT(*) AS CustomerCount
FROM Banking1
GROUP BY Exited;

--Find average credit score, age and balance.
SELECT
    AVG(CAST(CreditScore AS DECIMAL(10,2))) AS AvgCreditScore,
    AVG(CAST(Age AS DECIMAL(10,2))) AS AvgAge,
    AVG(CAST(Balance AS DECIMAL(18,2))) AS AvgBalance
FROM Banking1;

select
avg(creditscore) as avg_credit_score,
avg(age) as avg_age,
avg(balance) as avg_balance
from Banking1

--List customers who exited.
select 
CustomerId,
Geography,
age,
Balance
from Banking1
where Exited=1

--Find customers who have a credit card and are active.
select *
from Banking1
where HasCrCard = 1 and IsActiveMember =1

--Count customers by country.
select 
Geography,
count(*) as  total_customers
from Banking1
group by Geography
order by total_customers desc

--. Calculate the overall churn rate.
SELECT
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END) AS ChurnedCustomers,
    CAST(
        100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM Banking1;

--Find the churn rate by country.
SELECT
    Geography,
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        AS ChurnedCustomers,
    CAST(
        100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM Banking1
GROUP BY Geography
ORDER BY ChurnRatePct DESC;

--Compare active and inactive customer churn.
SELECT
    IsActiveMember,
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        AS ChurnedCustomers,
    CAST(
        100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM Banking1
GROUP BY IsActiveMember;

--Find the churn rate by age group.
SELECT
    CASE
        WHEN Age < 30 THEN 'Under 30'
        WHEN Age < 40 THEN '30-39'
        WHEN Age < 50 THEN '40-49'
        WHEN Age < 60 THEN '50-59'
        ELSE '60+'
    END AS AgeGroup,
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        AS ChurnedCustomers,
    CAST(
        100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM Banking1
GROUP BY
    CASE
        WHEN Age < 30 THEN 'Under 30'
        WHEN Age < 40 THEN '30-39'
        WHEN Age < 50 THEN '40-49'
        WHEN Age < 60 THEN '50-59'
        ELSE '60+'
    END
ORDER BY MIN(Age);

--Find the churn rate by number of products.
SELECT
    NumOfProducts,
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        AS ChurnedCustomers,
    CAST(
        100.0 * SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM Banking1
GROUP BY NumOfProducts
ORDER BY NumOfProducts;

--Find the average balance of churned versus retained customers.
SELECT
    Exited,
    COUNT(*) AS CustomerCount,
    AVG(CAST(Balance AS DECIMAL(18,2))) AS AvgBalance
FROM Banking1
GROUP BY Exited;

--Find countries with churn rates above the overall average.
WITH CountryChurn AS (
    SELECT
        Geography,
        COUNT(*) AS TotalCustomers,
        AVG(CAST(Exited AS DECIMAL(10,4))) AS ChurnRate
    FROM Banking1
    GROUP BY Geography
),
OverallChurn AS (
    SELECT AVG(CAST(Exited AS DECIMAL(10,4))) AS ChurnRate
    FROM Banking1
)
SELECT
    c.Geography,
    c.TotalCustomers,
    CAST(100.0 * c.ChurnRate AS DECIMAL(5,2)) AS ChurnRatePct
FROM CountryChurn c
CROSS JOIN OverallChurn o
WHERE c.ChurnRate > o.ChurnRate
ORDER BY c.ChurnRate DESC;

--Rank countries by churn rate using a window function.
WITH CountryStats AS (
    SELECT
        Geography,
        COUNT(*) AS TotalCustomers,
        AVG(CAST(Exited AS DECIMAL(10,4))) AS ChurnRate
    FROM Banking1
    GROUP BY Geography
)
SELECT
    Geography,
    TotalCustomers,
    CAST(100.0 * ChurnRate AS DECIMAL(5,2)) AS ChurnRatePct,
    DENSE_RANK() OVER (ORDER BY ChurnRate DESC) AS ChurnRank
FROM CountryStats;


--Find the highest-churn age group in each country.
WITH AgeCountryStats AS (
    SELECT
        Geography,
        CASE
            WHEN Age < 30 THEN 'Under 30'
            WHEN Age < 40 THEN '30-39'
            WHEN Age < 50 THEN '40-49'
            WHEN Age < 60 THEN '50-59'
            ELSE '60+'
        END AS AgeGroup,
        COUNT(*) AS TotalCustomers,
        AVG(CAST(Exited AS DECIMAL(10,4))) AS ChurnRate
    FROM Banking1
    GROUP BY Geography,
        CASE
            WHEN Age < 30 THEN 'Under 30'
            WHEN Age < 40 THEN '30-39'
            WHEN Age < 50 THEN '40-49'
            WHEN Age < 60 THEN '50-59'
            ELSE '60+'
        END
),
Ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY Geography
            ORDER BY ChurnRate DESC, TotalCustomers DESC
        ) AS rn
    FROM AgeCountryStats
)
SELECT
    Geography,
    AgeGroup,
    TotalCustomers,
    CAST(100.0 * ChurnRate AS DECIMAL(5,2)) AS ChurnRatePct
FROM Ranked
WHERE rn = 1;

--Find high-balance churned customers.
SELECT
    CustomerId,
    Geography,
    Age,
    Balance,
    NumOfProducts,
    IsActiveMember
FROM Banking1
WHERE Exited = 1
  AND Balance >= 100000
ORDER BY Balance DESC;

--Create a segment summary using multiple conditions.
SELECT
    Geography,
    IsActiveMember,
    NumOfProducts,
    COUNT(*) AS TotalCustomers,
    SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
        AS ChurnedCustomers,
    CAST(
        100.0 * AVG(CAST(Exited AS DECIMAL(10,4)))
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM Banking1
GROUP BY Geography, IsActiveMember, NumOfProducts
HAVING COUNT(*) >= 30
ORDER BY ChurnRatePct DESC;

--Find each customer's deviation from the average balance.
SELECT
    CustomerId,
    Balance,
    AVG(CAST(Balance AS DECIMAL(18,2))) OVER () AS OverallAvgBalance,
    Balance - AVG(CAST(Balance AS DECIMAL(18,2))) OVER ()
        AS DifferenceFromAverage
FROM Banking1

--Build a reusable summary with a CTE.
WITH ChurnSummary AS (
    SELECT
        Geography,
        COUNT(*) AS TotalCustomers,
        SUM(CASE WHEN Exited = 1 THEN 1 ELSE 0 END)
            AS ChurnedCustomers,
        AVG(CAST(Age AS DECIMAL(10,2))) AS AvgAge,
        AVG(CAST(Balance AS DECIMAL(18,2))) AS AvgBalance
    FROM Banking1
    GROUP BY Geography
)
SELECT
    *,
    CAST(
        100.0 * ChurnedCustomers
        / NULLIF(TotalCustomers, 0)
        AS DECIMAL(5,2)
    ) AS ChurnRatePct
FROM ChurnSummary
ORDER BY ChurnRatePct DESC;