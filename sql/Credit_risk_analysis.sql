
--	QUESTION 1: What is the number of customers and overall default rate?

WITH DuplicateCTE AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY
                   SeriousDlqin2yrs,
                   RevolvingUtilizationOfUnsecuredLines,
                   age,
                   NumberOfTime30_59DaysPastDueNotWorse,
                   DebtRatio,
                   MonthlyIncome,
                   NumberOfOpenCreditLinesAndLoans,
                   NumberOfTimes90DaysLate,
                   NumberRealEstateLoansOrLines,
                   NumberOfTime60_89DaysPastDueNotWorse,
                   NumberOfDependents
               ORDER BY age
           ) AS rn
    FROM dbo.[creditrisk]
)
DELETE FROM DuplicateCTE
WHERE rn > 1;

SELECT count(*) as total_customers,
CAST(SUM( CASE WHEN SeriousDlqin2yrs = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS decimal(5,2)) AS overall_default_rate
FROM dbo.[creditrisk];

       --FINDING: 149391 customers and overall default rate is 6.7% 
       --Meaning - (about 1 in 15 customers default)


--	QUESTION 2: What is the default rate by age group?

WITH CTE AS (
       SELECT * , 
		   CASE 
           WHEN age < 30 THEN 'Under 30'
		   WHEN age < 40 THEN '30-39'
		   WHEN age < 50 THEN '40-49'
		   WHEN age < 60 THEN '50-59'
		   WHEN age < 70 THEN '60-69'
		   WHEN age < 80 THEN '70-79'

		   ELSE '80+'
	   END AS age_group

from dbo.[creditrisk]

)
SELECT age_group,count(*) as numberOfcustomers,
CAST(SUM(CASE WHEN SeriousDlqin2yrs = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS  DECIMAL(5,2)) AS default_rate

FROM CTE
GROUP BY age_group
ORDER BY default_rate desc

       --FINDING: As age increases default rate decreases - defaults by age groups (i)under 30: 11.92% (ii) 30-39: 10.08% (iii) 40-49: 8.38%
	   --Meaning: Customers under the age of 30 are the riskiest


--  QUESTION 3: What is the average number of open credit lines and average monthly income for defaulters and non-defaulters

SELECT SeriousDlqin2yrs,
AVG(NumberOfOpenCreditLinesAndLoans) as avg_open_credit_lines , 
ROUND(AVG(MonthlyIncome),2) AS average_income
FROM dbo.[creditrisk]
GROUP BY SeriousDlqin2yrs

      --FINDING: Non-defaulters earn more on average(6753 vs 5632) and there is almost no difference in open credit lines(8 vs 7)
	  --Meaning: Number of credit lines does not really explain default.


--  QUESTION 4: What percentage of all defaults come from customers with Revolving utilization over 75%


SELECT SUM(
          CASE WHEN RevolvingUtilizationOfUnsecuredLines > = 0.75 THEN 1 ELSE 0 END) * 100.0 /COUNT(*) AS pct 

FROM dbo.[creditrisk]
WHERE SeriousDlqin2yrs = 1 

     --FINDING: 56.2% of all defaults come from customers with a high-utilization of over 75%


--  QUESTION 5: What is the default rate for customers who are both under 35 and have utilization over 80%?
 
SELECT CAST(
           SUM(
		   CASE WHEN 
		            SeriousDlqin2yrs = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS default_rate

FROM dbo.[creditrisk]
WHERE age < 35 and RevolvingUtilizationOfUnsecuredLines > = 0.8

     --FINDING: 23.5% default rate for customers who are below 35 and have a utilization of 0ver 80%
	 --Meaning: A Combination of young age and high utilization increases the default rate significantly.


-- QUESTION 6: How many customers have never been late(30-59 days, 60-89 days and 90+ days are 0) and their default rate compared to customers who have been late at least once?

SELECT COUNT(*) AS customers,
        CAST(
           SUM(
		   CASE WHEN 
		            SeriousDlqin2yrs = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS default_rate

FROM dbo.[creditrisk]
WHERE NumberOfTime30_59DaysPastDueNotWorse = 0 AND NumberOfTimes90DaysLate = 0 AND NumberOfTime60_89DaysPastDueNotWorse = 0
 
UNION ALL 

SELECT COUNT(*) AS customers,
        CAST(
           SUM(
		   CASE WHEN 
		            SeriousDlqin2yrs = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS default_rate

FROM dbo.[creditrisk]
WHERE NumberOfTime30_59DaysPastDueNotWorse >= 1 OR NumberOfTimes90DaysLate >= 1 OR NumberOfTime60_89DaysPastDueNotWorse >= 1

    --FINDING: 119,083 customers were never late on their payment with a default rate is 2.74% compared to 30,308 customers who were late at least once with a default rate of 22.27% 
	--Meaning: Customers who have been late even once are 8x more likely to default.