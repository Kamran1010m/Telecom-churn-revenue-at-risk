# Telecom Churn & Revenue at Risk

**Which customers are leaving, how much value leaves with them, and is a targeted retention offer worth paying for?**

End-to-end customer analytics project on a real telecom dataset (3,150 customers, UCI, CC BY 4.0), built the way a commercial finance / analytics team would work: data quality in Python, KPIs in Oracle SQL, statistical testing in SPSS, a break-even business case in Excel and an interactive dashboard in Power BI.

![Overview dashboard](images/01_overview.png)

---

## 1. Business question

A telecom operator loses about 1 in 6 customers a year. Management wants to know:

1. **Who churns?** Which customer behaviours are most strongly associated with churn?
2. **What is at risk?** How much customer value is lost, and in which value segments?
3. **What should we do?** Does a retention offer to the highest-risk segment pay back, and under what conditions?

## 2. Executive summary

| # | Finding | Type |
|---|---------|------|
| 1 | Overall churn is **15.65%** (446 of 2,850 customers). | Fact |
| 2 | Customers who complained churn at **82.6%** vs **9.8%** for others (≈8.5×). They are 8.1% of the base but **42.6% of all churners**. χ²(1) = 849.8, p < .001, φ = .55. | Fact + statistical test |
| 3 | **Non-active** customers churn at **47.5%** vs 5.6% for active ones and make up 72.6% of churners. | Fact |
| 4 | Churn is highest in the lowest-value decile (41%), but **51% of lost value sits in the mid-value deciles 4–6**. | Fact |
| 5 | Churners used the service far less: 31 vs 78 calls, 17 vs 84 SMS, 1,649 vs 5,070 seconds (all p < .001). | Fact + statistical test |
| 6 | In a logistic regression, complaining is associated with **≈50× higher odds** of churn and being non-active with ≈4.3× higher odds, holding other factors constant. Tariff plan is not significant. | Association, not causation |
| 7 | A 20 AZN retention offer to the 230 complainers returns **≈1,555 AZN net (34% ROI)** if 30% of would-be churners are saved; break-even is a **22.4%** success rate. | Model under illustrative assumptions |

**Recommendation in one line:** treat a customer complaint as a commercial event, not just a service ticket. Route complainers into a fast-resolution + retention workflow, and pilot the offer with a control group before scaling.

📄 **[Read the 4-page CFO briefing (PDF)](reports/cfo_briefing.pdf)**: decision requested, business case, pilot KPIs and confidence levels.

## 3. Data

| | |
|---|---|
| Source | [Iranian Churn Dataset](https://archive.ics.uci.edu/dataset/563/iranian+churn+dataset), UCI Machine Learning Repository, DOI [10.24432/C5JW3Z](https://doi.org/10.24432/C5JW3Z) |
| Licence | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): sharing and adaptation allowed with attribution |
| Size | 3,150 rows × 14 columns (2,850 after removing duplicates) |
| Grain | One row per customer, randomly sampled from an Iranian operator's database over 12 months |
| Timing | Behavioural features are aggregated over **months 1–9**; the churn label is the status at **month 12** (a 3-month planning gap) |
| Key fields | Complains, Call Failure, Subscription Length, Seconds/Frequency of Use, Frequency of SMS, Status (active/non-active), Tariff Plan (pay-as-you-go/contractual), Customer Value, Churn |

`Customer Value` is a calculated score provided by the source with no currency unit. All monetary figures in AZN in this project are **illustrative assumptions**, not data from any real operator.

## 4. Tools and approach

| Step | Tool | Output |
|------|------|--------|
| Data quality & cleaning | Python (pandas, JupyterLab) | [`notebooks/01_data_quality.ipynb`](notebooks/01_data_quality.ipynb) |
| Load, reconcile and KPIs | Oracle 18c XE, SQL Developer | [`sql/01_create_and_validate.sql`](sql/01_create_and_validate.sql), [`sql/02_kpis.sql`](sql/02_kpis.sql) |
| Statistical testing | IBM SPSS Statistics 26 (syntax) | [`spss/01_statistical_tests.sps`](spss/01_statistical_tests.sps), [output PDF](spss/01_statistical_tests_output.pdf) |
| Retention business case | Excel (Inputs / Model / Sensitivity) | [`excel/retention_break_even.xlsx`](excel/retention_break_even.xlsx) |
| Dashboard | Power BI (DAX, what-if parameters) | [`dashboards/telecom_churn_dashboard.pbix`](dashboards/telecom_churn_dashboard.pbix) |
| Management report | CFO briefing (4 pages) | [`reports/cfo_briefing.pdf`](reports/cfo_briefing.pdf) |

Every headline number was **reconciled across tools**: 2,850 customers, 446 churners and 15.65% churn match in Python, SQL, SPSS and Power BI; the Power BI what-if result matches the Excel model.

## 5. Data preparation

- **0 missing values** across all columns.
- **300 exact duplicate rows** removed (3,150 → 2,850). The dataset has no customer ID, so it cannot be proven these are repeated records rather than identical customers; removal is a stated assumption. Impact on churn rate is small (15.71% → 15.65%).
- **Column names** cleaned (double spaces removed).
- **Charge Amount** contains the value 10 for 7 customers, although the source documentation describes a 0–9 scale. The values were kept and flagged; the field is not used in the main analysis.
- Coded categories decoded for reporting: Complains (0/1), Status (1 = active, 2 = non-active), Tariff Plan (1 = pay-as-you-go, 2 = contractual).

## 6. Findings

### 6.1 Complaints are the strongest churn signal

| Segment | Customers | Churn rate | Share of all churn |
|---|---:|---:|---:|
| Complained | 230 | 82.6% | 42.6% |
| No complaint | 2,620 | 9.8% | 57.4% |

Chi-square test: χ²(1) = 849.8, p < .001, φ = .55 (strong association); no cells with expected count < 5.

### 6.2 Inactivity and tariff

| Tariff × Activity | Customers | Churn rate |
|---|---:|---:|
| Pay-as-you-go, non-active | 683 | 47.4% |
| Pay-as-you-go, active | 1,938 | 6.0% |
| Contractual, active | 228 | 2.2% |
| Contractual, non-active | 1 | n too small to interpret |

### 6.3 Where the value is lost

Customers ranked into 10 equal deciles by Customer Value (1 = highest).

| Decile | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Churn rate | 0% | 1.1% | 0.7% | 8.8% | 14.4% | 17.2% | 16.5% | 23.9% | 33.0% | 41.1% |
| Share of value lost | 0% | 4.9% | 3.0% | 15.5% | 18.5% | 17.0% | 12.8% | 13.6% | 11.3% | 3.4% |

Churners hold only **4.35%** of total customer value. The lowest-value decile churns most but accounts for just 3.4% of lost value; **deciles 4–6 account for 51%**. Retention spend should therefore not simply follow the churn rate.

### 6.4 Usage before churn (independent-samples t-tests)

| Metric (months 1–9) | Churned (n = 446) | Stayed (n = 2,404) | p |
|---|---:|---:|---:|
| Seconds of use | 1,649 | 5,070 | < .001 |
| Number of calls | 30.7 | 77.9 | < .001 |
| Number of SMS | 16.9 | 84.4 | < .001 |
| Customer Value | 132 | 539 | < .001 |
| Subscription length (months) | 31.7 | 32.6 | .043 |

The subscription-length gap (0.9 months) is statistically significant but too small to matter in practice. Welch's correction used where Levene's test showed unequal variances.

### 6.5 Logistic regression (what matters when factors are combined)

Model: Churn ~ Complains + Status + Tariff Plan + Call Failure + Subscription Length + Frequency of Use + Frequency of SMS (SPSS, Enter method).

| Predictor | Odds ratio | Interpretation |
|---|---:|---|
| Complained (vs not) | 49.6 (95% CI 28.5–86.1) | Much higher odds of churn |
| Non-active (vs active) | 4.32 (3.0–6.2) | Higher odds of churn |
| Each call failure | 1.085 | +8.5% odds per failure |
| Each subscription month | 0.969 | −3.1% odds per month |
| Each call | 0.971 | −2.9% odds per call |
| Each SMS | 0.989 | −1.1% odds per SMS |
| Tariff plan | n.s. (p = .214) | No independent effect |

Fit: Nagelkerke R² = .59; accuracy 89.3% vs 84.4% baseline; at a 0.5 cut-off the model catches 43.9% of churners with ≈78% precision. Lowering the cut-off catches more churners at the cost of more false alarms, which is exactly the trade-off the business case below prices.

## 7. Retention business case

Scenario: send a retention offer to all **230 customers who complained**.

| Assumption (illustrative, not real operator data) | Value |
|---|---:|
| Expected churn without action | 82.6% (from data) |
| Monthly ARPU | 15 AZN |
| Gross margin | 60% |
| Retention horizon | 12 months |
| Offer cost per customer | 20 AZN |
| Offer success rate (share of would-be churners saved) | 30% |

| Result | Value |
|---|---:|
| Customers saved | 57 |
| Margin retained | 6,155 AZN |
| Campaign cost | 4,600 AZN |
| **Net benefit** | **≈1,555 AZN (ROI 34%)** |
| Break-even success rate | 22.4% |
| Maximum affordable offer cost at 30% success | 26.76 AZN |

The **Sensitivity** sheet shows net benefit for success rates of 10–40% and offer costs of 10–30 AZN. At 30 AZN the offer needs ≈33% success to break even. Power BI shows 1,556 vs 1,555 in Excel only because Excel uses the rounded 82.6% churn rate and Power BI the exact 190/230.

## 8. Dashboard

Three pages in Power BI ([`.pbix`](dashboards/telecom_churn_dashboard.pbix)):

| Page | Purpose |
|---|---|
| Overview | Headline KPIs and churn by complaint and activity status |
| Churn Drivers | Churn rate vs share of value lost by decile; tariff × activity matrix |
| Retention What-if | Sliders for offer success rate and cost; net benefit, customers saved, cost and break-even update live |

![Churn drivers](images/02_churn_drivers.png)
![Retention what-if](images/03_retention_what_if.png)

## 9. Recommendations

1. **Complaint-to-retention workflow.** Every complaint triggers a resolution SLA and a retention contact. Track post-resolution satisfaction and 90-day churn.
2. **Pilot before scaling.** Run the offer on a random half of complainers and compare churn with the other half. This turns the 30% success rate from an assumption into a measured number.
3. **Reactivation for non-active pay-as-you-go customers.** This group churns at 47% and is the largest pool of churners; test low-cost usage incentives.
4. **Prioritise by value, not only by risk.** Focus retention budget on mid-value customers (deciles 4–6), where half of the lost value sits.
5. **Monitor network quality.** Each additional call failure is associated with higher churn odds; share the signal with the network team.

## 10. Assumptions and limitations

- **Association, not causation.** All findings are observational. Complaints may be a symptom of an earlier decision to leave rather than a cause.
- **Timing helps but does not prove cause.** Features cover months 1–9 and churn is measured at month 12, so the signals precede the outcome. That supports using them as early-warning indicators, but a controlled pilot is still needed.
- **Model evaluated in-sample.** The logistic regression was fitted and assessed on the same data; no train/test split or cross-validation. Performance on new customers would likely be lower.
- **Monetary values are illustrative.** ARPU, margin, offer cost and success rate are assumptions chosen to show the method; `Customer Value` itself has no currency unit.
- **Duplicates.** 300 identical rows were removed without a customer ID to confirm they were repeats.
- **Context.** Data comes from one Iranian operator; results may not transfer to other markets or periods.

## 11. Repository structure and how to reproduce

```
├── data/
│   ├── raw/customer_churn.csv              # original UCI file
│   └── processed/customer_churn_clean.csv  # 2,850 rows after cleaning
├── notebooks/01_data_quality.ipynb         # Python data-quality checks and cleaning
├── sql/
│   ├── 01_create_and_validate.sql          # Oracle table + reconciliation
│   └── 02_kpis.sql                         # complaint, value-decile and tariff × status KPIs
├── spss/
│   ├── 01_statistical_tests.sps            # chi-square, t-tests, logistic regression
│   └── 01_statistical_tests_output.pdf
├── excel/retention_break_even.xlsx         # Inputs / Model / Sensitivity
├── dashboards/telecom_churn_dashboard.pbix # Power BI, 3 pages
├── reports/cfo_briefing.pdf                # 4-page management briefing
└── images/                                 # dashboard screenshots
```

1. Run `notebooks/01_data_quality.ipynb` to rebuild `data/processed/customer_churn_clean.csv`.
2. In Oracle, run `sql/01_create_and_validate.sql`, import the clean CSV into `CUSTOMER_CHURN`, then run `sql/02_kpis.sql`.
3. Open the clean CSV in SPSS and run `spss/01_statistical_tests.sps`.
4. Open `excel/retention_break_even.xlsx` and change the yellow input cells.
5. Open the `.pbix` in Power BI Desktop; if prompted, point the data source to your local `data/processed/customer_churn_clean.csv`.

---

**Author:** Kamran · Finance & Data Analytics
Data: Iranian Churn Dataset, UCI Machine Learning Repository (CC BY 4.0), DOI 10.24432/C5JW3Z.
