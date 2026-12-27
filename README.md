# sba-loan-risk-analysis
# Where Is the Loan Book Losing Money?
### Lender performance and credit risk in SBA 7(a) lending (FY2010–FY2019)

End-to-end analysis of US Small Business Administration 7(a) loans using **Python (pandas)**, **MySQL** and **Power BI**.

## Business questions
- How large is the funded book, and how much has been charged off?
- Which industries, loan sizes, terms and approval years carry more risk?
- Which segments should be reviewed for tightening, repricing or growth?
- Which lenders do worse than their loan mix would predict?

## Headline results
| Metric | Value |
|---|---|
| Funded loans | 478,651 |
| Funded value (gross approval) | $180.22bn |
| Gross charge-off amount | $5.37bn |
| Charge-off value rate, to date | 2.98% |
| 5-year charge-off rate (by count) | 3.9% |

- **Four industries make up 53% of charge-off value:** Accommodation & Food, Retail, Manufacturing and Construction.
- **Smaller loans lose more per dollar:** 6.59% up to $50K and 6.37% at $50K–150K, against 2.00% above $1M.
- **Shorter terms show higher loss rates:** 11.73% for terms up to 5 years, against 0.59% above 20 years. This is an association, not proof of cause.
- **Approval years differ:** the 5-year rate fell from 4.9% (FY2010) to 3.1% (FY2013), then rose to 4.7% (FY2018).

## Dashboard
![Portfolio overview](images/portfolio_overview.png)
![Risk analysis](images/risk_analysis.png)
![Lender performance](images/lender_performance.png)

## Method
1. **Cleaning (Python):** 545,751 raw rows, 1,139 exact duplicates removed, 544,612 kept.
2. **Loading (MySQL):** row, funded-loan and charge-off counts reconciled with pandas.
3. **Analysis (SQL):** portfolio KPIs, segment risk, loss concentration and a leave-one-lender-out peer benchmark.
4. **Reporting (Power BI):** portfolio, risk and lender pages.

## Definitions
| Term | Meaning |
|---|---|
| Funded loan | Status `PIF`, `CHGOFF` or `EXEMPT` |
| 5-year charge-off rate | Share of funded loans charged off within 5 years of approval |
| Charge-off value rate | Gross charge-off amount ÷ gross approval, to date |
| Expected charge-offs | Rate of other lenders' loans in the same industry, size, approval year and processing type, applied to each lender's mix |
| A/E ratio | Actual ÷ expected. Above 1.2 is *Worse*, below 0.8 is *Better* (lenders with at least 5 expected charge-offs) |

## Repository structure
```
├── README.md
├── PROJECT_REPORT.md
├── notebooks/data_cleaning.ipynb
├── sql/01_portfolio.sql
├── sql/02_risk.sql
├── sql/03_lenders.sql
├── dashboard/            # .pbix or PDF export
└── images/               # dashboard screenshots
```

## Reproduce
1. Download the FY2010–FY2019 7(a) file (as of 30 September 2026) from the [SBA FOIA dataset page](https://data.sba.gov/dataset/7a-504-foia). The data is not stored in this repository.
2. `pip install pandas numpy matplotlib sqlalchemy pymysql`
3. Create the database: `CREATE DATABASE IF NOT EXISTS sba_project3;`
4. Set the file path in the notebook and run all cells.
5. Run the SQL files, then refresh the Power BI report.

## Limitations
- US data; the findings do not describe Indian lending.
- `EXEMPT` loans are disbursed loans whose detailed status is withheld; they are counted as not charged off.
- Gross charge-off includes the SBA-guaranteed portion, so it is not the lender's net loss.
- COVID-era SBA payment relief may have lowered defaults in some approval years.
- The benchmark controls only for the factors listed. Lender flags are prompts for review, not judgments about a lender.
