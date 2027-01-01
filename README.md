# Bank Customer Churn Analysis | SQL

An end-to-end data analytics project that uses MySQL to investigate customer churn, assess potential deposit exposure, and support data-driven customer retention decisions in the banking sector.

**Author:** Deepak Bisht  
**Tools:** MySQL · MySQL Workbench  
**Project scope:** Data cleaning, data validation, reconciliation, exploratory analysis, and business recommendations

## Project Overview

Customer churn is a major challenge for banks because it can affect customer relationships, deposits, and long-term business performance. This project explores how customer demographics, banking products, activity status, account balances, credit scores, and tenure are associated with customer attrition.

The objective is to transform raw customer and account information into reliable, actionable business insights that can help management identify higher-risk customer segments and prioritize retention initiatives.

## Dataset

The project uses two related banking datasets, each containing 10,000 customer records after cleaning, as recorded during the project.

| Table | Key attributes |
|---|---|
| `clean_customer_info` | CustomerId, Surname, CreditScore, Geography, Gender, Age, Tenure, EstimatedSalary |
| `clean_account_info` | CustomerId, Balance, NumOfProducts, HasCrCard, Tenure, IsActiveMember, Exited |

Both tables are connected through `CustomerId`, with an intended one-to-one relationship. The `Exited` column represents customer status: **1 = churned**, **0 = retained**.

## Project Workflow

```mermaid
flowchart LR
    A[Data Import] --> B[Data Profiling]
    B --> C[Data Cleaning]
    C --> D[Data Validation]
    D --> E[Data Reconciliation]
    E --> F[Business Analysis]
    F --> G[Management Recommendations]
```

### 1. Data Cleaning and Transformation

- Preserved the original datasets by creating separate cleaning tables.
- Identified and removed duplicate records.
- Assessed missing values and handled missing surnames and ages appropriately.
- Standardized column names, geography values, and categorical fields.
- Cleaned account balance and estimated salary fields, preserving decimal precision.
- Converted numeric and binary fields into appropriate data types.

### 2. Data Validation and Reconciliation

- Checked total record counts and unique customer identifiers.
- Verified missing values, duplicate records, and field formats.
- Compared customer and account information using the shared customer identifier.
- Reconciled the tenure field across both datasets.
- Reviewed data quality before conducting business analysis.

### 3. Business Analysis

Developed ten SQL analyses to answer the following business questions:

| # | Business Question |
|---|---|
| 1 | What percentage of customers have left the bank and what percentage have been retained? |
| 2 | Which country has the highest customer churn rate? |
| 3 | Which age group experiences the highest customer churn rate? |
| 4 | How does the number of banking products relate to customer churn? |
| 5 | Are inactive customers more likely to leave the bank than active customers? |
| 6 | How does account balance relate to churn, and which segment represents the greatest potential deposit exposure? |
| 7 | How does credit score relate to a customer's likelihood of leaving the bank? |
| 8 | How does customer tenure relate to customer churn? |
| 9 | Which geography has the greatest potential deposit exposure from churned high-value customers? |
| 10 | Which geography has the highest churn rate among high-value customers? |

## Key Performance Indicators (KPIs)

| KPI | Definition |
|---|---|
| Total Customers | Number of customers in the eligible analysis population |
| Churned Customers | Customers with `Exited = 1` |
| Retained Customers | Customers with `Exited = 0` |
| Churn Rate | Churned Customers ÷ Total Customers × 100 |
| Retention Rate | Retained Customers ÷ Total Customers × 100 |
| High-Value Customers | Customers with an account balance of at least 100,000 monetary units |
| Churned Balance | Sum of recorded balances associated with customers who left |
| High-Value Churn Rate | Churned High-Value Customers ÷ Total High-Value Customers × 100 |

The high-value balance threshold is a project-specific assumption. Churned balance represents potential deposit exposure, not confirmed cash outflow, revenue loss, or profit loss.

## Business Insights and Management Recommendations

The analysis provides a framework for identifying retention opportunities and evaluating the financial significance of customer churn.

| Analytical Focus | Recommended Management Action |
|---|---|
| Geographic churn | Investigate regions with elevated churn rates and prioritize retention efforts where warranted. |
| Customer demographics | Research the service needs of higher-churn segments without assuming demographic attributes cause churn. |
| Product usage | Evaluate product suitability, engagement, and customer experience across product-count segments. |
| Customer activity | Assess whether targeted outreach and engagement programs can improve retention among inactive customers. |
| Account balance | Monitor potential deposit exposure and investigate the needs of high-value customers. |
| Credit score and tenure | Examine differences in retention performance and identify opportunities for relationship management. |
| High-value customer churn | Compare relative churn rates with associated balances and customer counts to guide retention priorities. |

These recommendations should be prioritized using the actual SQL result sets, customer segment sizes, and relevant business context. Specific numerical findings can be added after the query outputs are verified.

## SQL Skills Demonstrated

- SQL joins and relational data analysis
- Data profiling, cleaning, and standardization
- Duplicate detection and missing-value handling
- Common table expressions (CTEs)
- String functions and regular expressions
- Data type conversion and primary keys
- Conditional aggregation using CASE WHEN
- GROUP BY, HAVING, and aggregate functions
- Data validation and cross-table reconciliation
- Customer segmentation and business KPI reporting

## How to Run

1. Create the `bank_churn_analysis` database in MySQL Workbench.
2. Import the two source CSV datasets as `raw_customer_info` and `raw_account_info`.
3. Execute the data profiling and cleaning sections of the SQL project.
4. Complete validation and reconciliation before running the business analysis.
5. Execute the ten business queries and review their aggregate result sets.

For an existing cleaned database, run the validation and analysis queries without recreating the clean tables. Use a fresh schema when reproducing the full cleaning workflow to avoid overwriting existing work.

## Limitations and Future Enhancements

- The dataset represents a customer snapshot; observed relationships do not establish the causes of churn.
- Historical balances, transaction data, customer feedback, and timestamps would support deeper analysis.
- Future enhancements include an interactive Power BI dashboard, time-based churn monitoring, and more detailed customer segmentation.

## Conclusion

This project demonstrates a complete SQL analytics workflow, from raw data preparation and quality assurance to business-oriented customer churn analysis. It highlights the importance of combining technical SQL skills with business understanding, accurate KPI definitions, and actionable recommendations for banking stakeholders.
