SELECT *
FROM Customers
--SQL KPI
--Count Total Customers
SELECT COUNT(CustomerID) AS TotalCustomers
FROM Customers

--Count Churn Customers
SELECT COUNT(*) AS ChurnedCustomers
FROM Customers
WHERE Churn = 'Yes'

--Churn Rate
SELECT 
	COUNT(CASE WHEN Churn = 'Yes' THEN 1 END) * 100.0/ COUNT(*) AS ChurnedRate
FROM Customers

--Business Analysis Queries
--Churn by Gender
SELECT 
	Gender,
	COUNT(*) Customers,
	SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) Churned
FROM Customers
GROUP BY Gender

--Churned By Contact Type
WITH ChurnByContract AS (
SELECT 
	ContractType,
	COUNT(*) Customers,
	SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) Churned
FROM Customers
GROUP BY ContractType
)
SELECT ContractType,
	Customers,
	Churned,
	ROUND(
        CAST(Churned AS DECIMAL(10,2)) / Customers * 100,
        2
    ) AS ChurnRate
FROM ChurnByContract

--Churned By Region
WITH ChurnByRegion AS (
SELECT 
	Region,
	COUNT(*) Customers,
	SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) Churned
FROM Customers
GROUP BY Region
)
SELECT Region,
	Customers,
	Churned,
	ROUND(
        CAST(Churned AS DECIMAL(10,2)) / Customers * 100,
        2
    ) AS ChurnRate
FROM ChurnByRegion

--Average of Monthly Charges
SELECT 
	Churn,
	AVG(MonthlyCharges) AS AverageCharge
FROM Customers
GROUP BY Churn

--CTE Analysis
--Customers above average spending who churned
WITH AvgSpending AS 
(
	SELECT 
	AVG(MonthlyCharges) AS AverageCharge
	FROM Customers
	)
SELECT *
FROM Customers
WHERE MonthlyCharges >
	(
		SELECT AverageCharge
		FROM AvgSpending
	)
AND Churn = 'Yes'

--Churned By Age Group
WITH AgeGroups AS
(
SELECT Churn,Age, CustomerID,
	CASE
		WHEN Age >= 18 AND Age <= 30 THEN 'Young-Age'
		WHEN Age > 30 AND Age <= 60 THEN 'Middle-Age'
		ELSE 'Old-Age'
	END AS AgeGroup
FROM Customers
)
SELECT AgeGroup, COUNT(CustomerID) AS Customers, COUNT(AgeGroup) AS Churned
FROM AgeGroups
WHERE Churn = 'Yes'
GROUP BY AgeGroup


--Window Function
--Highest Spending Customers
SELECT 
	CustomerID,
	MonthlyCharges,
	RANK() OVER (ORDER BY MonthlyCharges DESC) AS HighSpending
FROM Customers
		
--Region Ranking
SELECT 
	Region,
	COUNT(*) ChurnedCustomers,
	RANK() OVER (ORDER BY COUNT(*) DESC) AS RegionRank
FROM Customers
WHERE Churn = 'Yes'
GROUP BY Region

--Store Procedure
CREATE PROCEDURE HighRiskCustomers
AS
BEGIN

SELECT *
FROM Customers
WHERE
    ContractType='Monthly'
    AND Churn='Yes'

END

EXEC HighRiskCustomers


SELECT * FROM Customers


