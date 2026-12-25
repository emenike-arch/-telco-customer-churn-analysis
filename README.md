# Telco Customer Churn & Revenue Retention Analysis
End-to-end SQL and Power BI analysis identifying churn drivers and $139K in monthly revenue loss.

![Executive Dashboard](dashboard.png)

## 1. Business Problem
A telecommunications company is experiencing a high customer cancellation rate, losing significant recurring monthly revenue. Leadership needed to identify **who is churning, why they are leaving, and how to retain high-value subscribers**.

## 2. Tools & Skills Used
* **PostgreSQL:** Data cleaning (handling missing values and data type casting), customer segmentation, and revenue aggregation (`CASE WHEN`, `GROUP BY`, Window Functions).
* **Power BI Desktop:** Interactive data visualization and executive dashboard reporting.

## 3. Key Findings
* **Overall Revenue Impact:** Out of 7,043 total customers, **26.54% (1,869 customers) churned**, costing **$139,130.85 in monthly recurring revenue** (30.5% of the company's $456.12K total monthly revenue).
* **Contract Vulnerability:** **Month-to-month subscribers churn at 42.71%**, accounting for **$120,847.10** (nearly 87%) of all monthly revenue lost. Two-year contract customers churn at under 3%.
* **Service & Pricing Friction:** **Fiber optic users churn at 41.89%** while paying the highest average monthly bill (**$91.50/month**), pointing to potential service reliability issues or price sensitivity.
* **First-Year Drop-off:** **47.44% of new customers leave within their first 12 months**, whereas customers who stay past 4 years drop to a 9.51% churn rate.

## 4. Actionable Recommendations
1. **Incentivize Contract Upgrades:** Offer a 10–15% loyalty discount or free add-on (like Online Security) to Month-to-month customers who switch to a 1-year contract at Month 3.
2. **Audit Fiber Optic Quality & Pricing:** Investigate technical support tickets for Fiber optic users and introduce an entry-level Fiber tier to reduce bill shock.
3. **Launch a 90-Day Onboarding Program:** Introduce proactive customer check-ins during the first 6 months to push new subscribers past the high-risk first-year mark.
