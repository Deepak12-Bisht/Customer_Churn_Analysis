-- ============================================================
-- BANK CUSTOMER CHURN ANALYSIS
-- Author: Deepak Bisht
-- Tool: MySQL Workbench
-- Purpose: Ten business questions and their SQL solutions
-- ============================================================
-- Run against the completed and validated clean tables.
-- Exited: 1 = churned, 0 = retained.
-- High-value threshold: Balance >= 100000 monetary units.
-- Original business query logic preserved. Redundant SELECT *
-- preview statements have been omitted.
-- Q1 and Q5 assume valid binary indicators; Q10's SUM without
-- ELSE 0 can return NULL for a segment with no matching exits.

USE bank_churn_analysis;


-- Question 1: What percentage of customers have left the bank, and what percentage have been retained?

select round(sum(case when Exited=0 then 1 else 0 end)/count(CustomerId)*100,2) as customer_perc_retained,
round(sum(case when Exited=0 then 0 else 1 end)/count(CustomerId)*100,2) as customer_perc_left
 from clean_account_info;


-- Question 2: Which country has the highest customer churn rate?

select c.Geography, count(a.CustomerId) as Total_Customer, 
sum(case when a.Exited=1 then 1 else 0 end) as Churned_Customer,
sum(case when a.Exited=1 then 1 else 0 end)/count(a.CustomerId)*100 as churned_perc_rate
from clean_account_info as a
join clean_customer_info as c
on c.CustomerId=a.CustomerId
group by c.Geography
order by churned_perc_rate desc;


-- Question 3: Which age group has the highest customer churn rate?

select CASE
    WHEN c.Age BETWEEN 18 AND 30 THEN 'Young Adults (18-30)'
    WHEN c.Age BETWEEN 31 AND 45 THEN 'Middle-aged (31-45)'
    WHEN c.Age BETWEEN 46 AND 60 THEN 'Mature Adults (46-60)'
    WHEN c.Age >= 61 THEN 'Senior Citizens (61+)'
END AS Age_Group,count(a.CustomerId) as Total_Customer, 
sum(case when a.Exited=1 then 1 else 0 end) as Churned_Customer,
round(sum(case when a.Exited=1 then 1 else 0 end)/count(a.CustomerId)*100,2) as churned_perc_rate
from clean_account_info as a
join clean_customer_info as c
on c.CustomerId=a.CustomerId
WHERE c.Age IS NOT NULL
group by Age_Group
order by churned_perc_rate desc;


-- Question 4: Are customers holding multiple banking products less likely to leave the bank than customers holding a single product?

select NumOfProducts as total_product,COUNT(CustomerId) AS Total_Customer,
sum(case when Exited=1 then 1 else 0 end) as churn_customer,
sum(case when Exited=1 then 1 else 0 end)/COUNT(CustomerId)*100 as churn_perc_rate
from clean_account_info
group by NumOfProducts
order by churn_perc_rate desc;


-- Question 5: Are inactive customers more likely to leave the bank compared to active customers?

select case when IsActiveMember=1 then 'Active' else 'Inactive' end  as Customer_status,
count(CustomerId) as Total_customer, 
sum(case when Exited=1 then 1 else 0 end) as churn_customer,
sum(case when Exited=0 then 1 else 0 end) as retained_customer,
round(sum(case when Exited=1 then 1 else 0 end)/count(CustomerId)*100,2) as churn_rate
from clean_account_info
group by Customer_status;


-- Question 6: How does account balance influence customer churn, and which balance segment represents the greatest potential financial exposure?

select case when Balance=0 then 'Zero Balance'
        when Balance between 0 and 50000 then 'Low Balance'
        when Balance between 50000 and 100000 then 'Medium Balance'
        when Balance between 100000 and 150000 then 'high Balance'
        else 'Very High Balance' end as Balance_category,
count(CustomerId) as Total_customer,
sum(case when Exited=1 then 1 else 0 end) as churn_customer,
round(sum(case when Exited=1 then 1 else 0 end)/count(CustomerId)*100,2) as churn_rate,
SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END) AS Churned_Balance
from clean_account_info
group by Balance_category;


-- Question 7: How does a customer's credit score relate to their likelihood of leaving the bank?

select CASE
    WHEN c.CreditScore <580 then 'Poor (<580)'
    WHEN c.CreditScore BETWEEN 580 AND 669 THEN 'Fair (580-669)'
    WHEN c.CreditScore BETWEEN 670 AND 739 THEN 'Good (670-739)'
    WHEN c.CreditScore BETWEEN 740 AND 799 THEN 'very Good (740-799)'
    else 'Excellent (800+)'
END AS Credit_Score,count(a.CustomerId) as Total_Customer, 
sum(case when a.Exited=1 then 1 else 0 end) as Churned_Customer,
round(sum(case when a.Exited=1 then 1 else 0 end)/count(a.CustomerId)*100,2) as Churn_Rate
from clean_account_info as a
join clean_customer_info as c
on c.CustomerId=a.CustomerId
WHERE c.CreditScore IS NOT NULL
group by Credit_Score
order by Churn_Rate desc;


-- Question 8: Does the length of a customer's relationship with the bank influence their likelihood of leaving?

select CASE
    WHEN Tenure BETWEEN 0 AND 2 then 'New Customers'
    WHEN Tenure BETWEEN 3 AND 5 THEN 'Established Customers'
    WHEN Tenure BETWEEN 6 AND 8 THEN 'Long-term Customers'
    else 'Loyal Customers' END AS Tenure_category,
count(CustomerId) as Total_Customer, 
sum(case when Exited=1 then 1 else 0 end) as Churned_Customer,
sum(case when Exited=0 then 1 else 0 end) as Retained_Customer,
round(sum(case when Exited=1 then 1 else 0 end)/count(CustomerId)*100,2) as Churn_Rate
from clean_account_info
group by Tenure_category
order by Churn_Rate desc;


-- Question 9: Bank management wants to identify which country has experienced the highest financial impact due to high-value customers leaving the bank.

select count(c.CustomerId) as Total_cust_count,c.Geography,sum(a.Balance) as Total_amount from clean_customer_info as c
join clean_account_info as a
on c.CustomerId = a.CustomerId
where a.Balance>=100000 and a.Exited=1
group by c.Geography,a.Exited
order by  Total_amount desc;


-- Question 10: High-Value Customer Churn Rate by Geography

select c.Geography,count(c.CustomerId) as Total_customer,
sum(case when a.Exited=1 then 1 end) as churned,
sum(case when a.Exited=0 then 1 end) as retained,
round(sum(case when a.Exited=1 then 1 end) /count(c.CustomerId)*100,2) as churn_rate
from clean_customer_info as c
join clean_account_info as a
on c.CustomerId = a.CustomerId
where a.Balance>=100000
group by c.Geography
order by churn_rate desc;
