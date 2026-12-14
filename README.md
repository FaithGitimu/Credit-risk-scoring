Credit Risk Analysis and Prediction

1. Project Overview

This project focuses on analyzing customer credit data to identify patterns and features associated with borrowers' likelihood of experiencing financial distress. Using historical credit information, the project examines borrower features, repayment behaviour, credit utilization, and debt levels to understand the factors associated with loan delinquency.

The project follows an end-to-end data analytics workflow, incorporating SQL-based analysis, Python for exploratory data analysis and preprocessing, machine learning for predictive modelling, and Power BI for interactive reporting and visualization.

The objective is to transform raw credit data into meaningful insights that can support credit risk assessment and data-driven decision-making.

---------------------------------------
---------------------------------------

2. Dataset

Dataset Source: Kaggle – Give Me Some Credit.

The original training dataset contains 150,000 records and 12 columns, covering borrower demographics, credit utilization, repayment history, income, and debt-related information.

Data dictionary:
 
| Feature | Description |
| --- | --- |
| SeriousDlqin2yrs | Indicates whether the borrower experienced serious delinquency within the next two years (target variable) |
| RevolvingUtilizationOfUnsecuredLines | Total balance on credit cards and personal lines of credit relative to available credit limits |
| age | Borrower's age in years |
| NumberOfTime30-59DaysPastDueNotWorse | Number of times the borrower was 30-59 days past due |
| DebtRatio | Monthly debt payments and living expenses relative to monthly gross income |
| MonthlyIncome | Borrower's monthly income |
| NumberOfOpenCreditLinesAndLoans | Number of open loans and lines of credit |
| NumberOfTimes90DaysLate | Number of times the borrower was 90 or more days past due |
| NumberRealEstateLoansOrLines | Number of mortgage and real estate loans, including home equity lines of credit |
| NumberOfTime60-89DaysPastDueNotWorse | Number of times the borrower was 60-89 days past due |
| NumberOfDependents | Number of dependents in the borrower's household |



----------------------------------
-----------------------------------


3. Tools and Technologies

| Tool | Purpose |
| --- | --- |
|SQL Server (SSMS)| Data exploration and analytical querying|
|Python| Data cleaning, exploratory data analysis, preprocessing, and machine learning.
|Pandas | Data manipulation.
|Matplotlib & Seaborn| Data visualization.
|Scikit-learn| Machine learning and model evaluation.
|Power BI| Interactive dashboards and reporting.

------------------------------------
-----------------------------------

4. SQL Data Analysis

SQL Server was used to explore the dataset and examine default patterns across different customer segments.

Some of the analyticals questions answered:

1.  Number of Customers and Overall Default Rate

Question: What is the total number of customers, and what is the overall default rate?

Findings:

      Overall default rate: 6.7%
      Total customers: 149,391


The overall default rate establishes a baseline for evaluating credit risk and comparing default rates across different borrower segments.

2.  Default Rate by Age Group

Question: How does the default rate vary across different age groups?

Findings:

     age_group  customers default_rate
     Under 30	8610	    11.92
     30-39	    23138	    10.08
     40-49	    34339	    8.38
     50-59	    35231	    6.45

Insight:
Customers under the age of 30 are the riskiest

3.  Default Rates Based on Previous Payment Behaviour

Question: How does the default rate compare between customers who have never been late on a payment and those who have been late at least once?

Findings:

                  customers  default_rate
      never_late  119083	2.74
      late_once   30308	   22.27

Insight:
Customers with a history of late payments exhibit substantially higher default rates, highlighting the importance of historical repayment behaviour in credit risk assessment.

-----------------------------------
-------------------------------------

5. Python: Data Cleaning and Exploratory Data Analysis

Python was used for data preparation and exploring relationships between borrower characteristics and credit delinquency.

5.1 Data Cleaning and Preprocessing

The following preprocessing operations were performed:

- Removed the unnecessary index column.
- Removed 690 duplicate records.
- Investigated outliers using quantile-based analysis and applied capping where appropriate.
- Handled missing values in "MonthlyIncome" and "NumberOfDependents" using median imputation.

5.2 Exploratory Data Analysis

A correlation analysis was performed to examine relationships between numerical variables and the target variable.

Key findings:

| Feature | correlation with the target variable |
| --- | --- |
|NumberOfTimes90DaysLate    |            0.35 
NumberOfTime60-89DaysPastDueNotWorse |   0.29 
NumberOfTime30-59DaysPastDueNotWorse |   0.29
RevolvingUtilizationOfUnsecuredLines  |  0.28
DebtRatio                       |        0.05
NumberOfDependents               |       0.05
NumberRealEstateLoansOrLines    |       -0.02
NumberOfOpenCreditLinesAndLoans |       -0.03
MonthlyIncome                    |      -0.05
age                              |      -0.12


These findings suggest that repayment history and revolving credit utilization are positively correlated with default, meaning that as they increase so does the default.Age on the hand is negatively correlated, meaning older borrowers are less likely to default that the younger ones.

Feature Distributions

Histograms were used to check distributions of certain features to understand borrower characteristics and identify patterns in the data.

i). Revolving Credit Utilization Distribution - most borrowers use a small proportion of their available credit, distribution concentrated near 0, while a small group have fully utilized their available credit.

![alt text](images/image-1.png)

ii) Open Credit Lines Distribution - most borrowers have a small number of open credit lines, with a right-skewed distribution, while a small group has high numbers of credit lines.

![alt text](images/image-2.png)

5.4 Analytical Insights

Insight 1: Where does the default risk actually increase significantly for the revolving utilization?

Credit utilization was grouped into intervals to examine how default rates changed across different utilization levels.

Finding:     
                 
            Default rates increases noticeably around the 90% utilization level, rising from approximately 16% to 24%.

Default Rate by Credit Utilization

![alt text](images/image.png)

Insight 2: Do customers who have been late at least once and have a high utilization default more?

Finding:  Customers with both a history of late payments and high credit utilization has the highest default rate of 38.73%.

              Has_been_late  is_maxed   default_rate
             False          False       2.14
                            True        8.80
             True           False      15.18
                            True       38.73



Default Rate by Payment History and Credit Utilization

![alt text](images/image-4.png)


----------------------------------------------------------------
---------------------------------------------------------------


6. Modelling for the credit default prediction

Steps:
1. Split: The original training data was split 80/20 into train and test sets, stratified on the target to preserve the 6.68 percent default rate in both sets.
2. Preprocessing: Features were scaled using StandardScaler inside a Pipeline to prevent data leakage
3. Handling Imbalance: (class_weight = balanced for logistic and scale_pos_weight for xgboost) was used because the data is highly imbalanced (only 6.68 percent defaults) so the model doesn't ingnore the minority.
4. Validation: stratifiedKFold Cross-Validation was performed on the training set.

 Model 1: Logistic Regression

Logistic Regression was used as the baseline model. The goal was to set a benchmark to compare against XGBoost and see if a more complex model performs better.


The model was evaluated ROC-AUC as the primary metric.

evaluation metrics:

     ROC-AUC: 0.8618689052198729
     Classification report:
                    precision    recall  f1-score   support
     
                0       0.98      0.81      0.89     27961
                1       0.22      0.75      0.34      2005
     
         accuracy                           0.81     29966
        macro avg       0.60      0.78      0.61     29966
     weighted avg       0.93      0.81      0.85     29966
     
     Confusion matrix:
      [[22611  5350]
      [  493  1512]]

1. ROC-AUC of 0.86 : Means that the model ranks a random defaulter higher than a random non-defaulter 86% of the time.

2. Confusion Matrix:

- TN (Actual No Default, Predicted No Default): 22611

- FP (Actual No Default, Predicted Default): 5350

- FN (Actual Default, Predicted No Default): 493

- TP (Actual Default, Predicted Default): 1512

3. Classification Report:
For Defaulters (Class 1): Precision 0.22, Recall 0.75, F1-Score 0.34 and For Non-Defaulters (Class 0): Precision 0.98, Recall 0.81, F1-Score 0.89

Basically, the model catches 75% of all real defaulters (Recall). The trade-off is a low precision of 0.22, meaning many flagged customers do not actually default.

Model 2: XGBOOST (Extreme Gradient Boosting)

RandomsearchCV was used to find the best hyperparameters for the model.

Evaluation metrics:
      
      
      Test auc score: 0.8695860577446622
      classification report:
                     precision    recall  f1-score   support
      
                 0       0.98      0.81      0.88     27961
                 1       0.22      0.78      0.35      2005
      
          accuracy                           0.80     29966
         macro avg       0.60      0.79      0.62     29966
      weighted avg       0.93      0.80      0.85     29966
      
      confusion_matrix:
       [[22547  5414]
       [  448  1557]]

1. ROC-AUC of 0.87 : Means that the model ranks a random defaulter higher than a random non-defaulter 87% of the time.

2. Confusion Matrix:

- TN (Actual No Default, Predicted No Default): 22547

- FP (Actual No Default, Predicted Default): 5414

- FN (Actual Default, Predicted No Default): 448

- TP (Actual Default, Predicted Default): 1557

3. Classification Report:
For Defaulters (Class 1): Precision 0.22, Recall 0.78, F1-Score 0.35
For Non-Defaulters (Class 0): Precision 0.98, Recall 0.81, F1-Score 0.88

Basically, the model catches 78% of all real defaulters (Recall). The trade-off is a low precision of 0.22, meaning many flagged customers do not actually default.

Comparison:

Logistic regression achieved a auc score of 0.86 while XGBoost achieved a score of 0.87

Both models have the same precision of 0.22 for defaulters, but XGBoost has a higher recall(0.78 vs 0.75).

Overall, XGBoost performed slightly better than the baseline by catching more defaulters , with a higher recall and fewer missed defaulters.

-------------------------------
------------------------------

7. POWER BI DASHBOARD


![alt text](powerbi/Dashboard.png) 