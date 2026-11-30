# Wealth & Investment Analytics

### Understanding wallet activity, investment exposure and recurring investment behaviour

**PostgreSQL · Power BI · DAX · Power Query**

Developed by **Victor Ikudaisi** as an AltSchool Africa School of Data capstone project using synthetic financial data.

## Project Overview

A wealth platform needs a clear view of how customers fund their wallets, allocate investments and participate in recurring investment plans. That view depends on consistent calculations and an understanding of what the underlying records can reliably explain.

This project combines PostgreSQL analysis with Power BI reporting to investigate wallet movements, investment exposure, maturity profiles and auto-invest behaviour.

The work connects data preparation, quality checks, financial calculations and interactive reporting, with assumptions documented alongside the results.

[View Dashboard Report](PowerBI/Exported_Dashboard_Pages.pdf) ·
[Explore SQL Analysis](SQL/analysis) ·
[Review Validation Findings](Documentation/VALIDATION_RESULTS.md)

## Business Questions

- How do recorded wallet balances compare with movements in the transaction history?
- What investment principal is associated with customers at different KYC levels?
- How are estimated remaining holdings distributed across maturity periods?
- How widely is auto-invest used among customers with saved payment cards?
- What patterns emerge across wallet funding, investment activity and payment outcomes?

## Data & Tools

The analysis uses six synthetic datasets representing a wealth and investment platform. All financial amounts are treated as **Nigerian naira (NGN)**.

| Dataset | Analytical role |
|---|---|
| Accounts Master | Customer accounts, wallet snapshots and KYC attributes |
| Wallet Transactions | Wallet movements and transaction outcomes |
| Investment Products | Product characteristics and investment terms |
| Portfolio Holdings | Investment activity and customer-product positions |
| Payment Methods | Saved payment cards and customer relationships |
| Auto-Invest Rules | Investment schedules, amounts and rule status |

| Tool | Purpose |
|---|---|
| PostgreSQL | Data loading, validation, transformation and analysis |
| pgAdmin 4 | SQL execution and database inspection |
| Power Query | Data preparation for reporting |
| Power BI | Data modelling and interactive dashboards |
| DAX | Report measures, KPIs and date-based analysis |

## Analytical Approach

### Data Preparation & Quality

Profiled the source tables and checked identifiers, relationships, transaction references, dates, statuses and financial fields.

Standardisation queries address inconsistent representations while preserving the original source records.

### Wallet Reconciliation

Compared recorded wallet snapshots with net movements from successful transactions:

- Deposits and investment redemptions increase wallet movement.
- Withdrawals and investment purchases decrease wallet movement.

The result is a reconciliation diagnostic. A missing opening-balance ledger prevents a definitive reconstruction of wallet balances.

### Investment Exposure & KYC

Estimated remaining investment principal using positive net units and proportional purchase principal, then examined exposure by customer KYC attributes.

This measure represents estimated remaining principal rather than current market value.

### Maturity Analysis

Organised estimated remaining positive holdings into a maturity schedule to explore the timing of investment exposure.

The SQL uses a fixed November 2026 review month for reproducibility. The schedule does not represent guaranteed redemption cash flows.

### Auto-Invest Behaviour

Examined enabled recurring investment rules and adoption among customers with saved cards.

Estimated weekly scheduled volume uses:

**7 × daily amounts + weekly amounts + (12 ÷ 52) × monthly amounts**

This is a scheduling estimate rather than a measure of completed payments.

### Dashboard Development

Built two Power BI report pages covering wallet, investment and transaction activity.

The reports provide views of balances, investment principal, asset allocation, transaction trends, purchases, redemptions and wallet inflows and outflows.

## Findings & Interpretation

| Finding | Why it matters |
|---|---|
| Four duplicated payment references require review | Reference-level duplication should be investigated before using references as unique transaction identifiers. |
| 806 account-product combinations have negative net units | These positions require investigation and are excluded from the positive-holdings principal estimate. |
| 400 customers have saved payment cards | This is the denominator used for saved-card auto-invest adoption. |
| An opening-wallet ledger is unavailable | Differences between wallet snapshots and transaction movements remain provisional. |

These findings demonstrate why data validation and metric definitions are essential to interpreting financial dashboards.

## Reporting Principles

- **Preserve currency meaning:** Financial amounts remain in NGN; no foreign-exchange conversion is applied.
- **Distinguish stocks from flows:** Wallet snapshots and transaction movements are interpreted separately.
- **Separate estimates from realised activity:** Scheduled investments and estimated remaining principal are labelled accordingly.
- **Document limitations:** Unresolved source issues remain visible rather than being hidden through presentation.

## Repository Guide

| Location | Contents |
|---|---|
| [Data](Data) | Original synthetic datasets |
| [SQL/original](SQL/original) | Source data-loading and exploratory SQL |
| [SQL/analysis](SQL/analysis) | Organised validation and business-analysis queries |
| [SQL/reference_only](SQL/reference_only) | Illustrative schema retained for context |
| [PowerBI](PowerBI) | Dashboard export and reference DAX |
| [Documentation](Documentation) | Validation results and analytical limitations |

## Reproducing the Analysis

1. Create a new, empty PostgreSQL database.
2. Review and execute `SQL/original/investment_data_load.sql`.
3. Run `SQL/analysis/01_eda_and_integrity.sql` to inspect data quality.
4. Review `SQL/analysis/02_cleaning_and_currency.sql` for standardisation logic.
5. Run analysis files `03` through `06` for wallet reconciliation, KYC exposure, maturity analysis and auto-invest behaviour.
6. Run `SQL/analysis/07_use_case_08_dashboard_support.sql` for reporting datasets.
7. Prepare the Power BI model, establish relationships and create a marked date table.
8. Use `PowerBI/power_bi_reference_measures.dax` as a reference, adapting table and column names to the model.
9. Compare results with `Documentation/VALIDATION_RESULTS.md`.

**Database setup:** The loading script contains `DROP TABLE` statements, including `CASCADE`. Execute it only in a dedicated project database.

The standardisation SQL contains demonstration queries; it does not automatically create persistent cleaned tables.

## Scope & Limitations

- The project uses synthetic data and does not represent a production financial institution.
- Investment principal estimates are not mark-to-market assets under management.
- Maturity estimates are not contractual cash-flow forecasts.
- Auto-invest schedules do not establish that payments were executed.
- The exported dashboards alone do not verify historical monthly AUM, a KYC filter or scheduled refresh.
- The DAX reference contains documented supporting calculations and is not a direct export of the saved Power BI model.

The illustrative schema in `SQL/reference_only` is not interchangeable with the actual loading script and should not be used to initialise the project database.

## Author

**Victor Ikudaisi**  
Data Analyst | SQL, Python & Power BI

Developed as part of the **AltSchool Africa School of Data capstone**, demonstrating financial analysis, data validation and business intelligence reporting.

[GitHub](https://github.com/victorikudaisi) ·
[Email](mailto:abayomivictor61@gmail.com)
