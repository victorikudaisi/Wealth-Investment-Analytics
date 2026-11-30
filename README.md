# AltSchool Africa - Wealth \& Investment Analytics

**Learner:** Victor Ikudaisi  
**AltSchool ID:** ALT/SOD/TIN/025/0021  
**Selected use cases:** 1, 2, 3, 4 and 8  
**Primary tools:** PostgreSQL, pgAdmin 4 and Microsoft Power BI

## Purpose

This ZIP is the supporting-work submission for the combined wealth and
investment analytics capstone. It provides original SQL, reproducible
analysis queries, reference DAX, source JSON records and calculation checks.
The separately submitted consolidated project report and dashboard PDF
remain the primary presentation deliverables.

## Folder guide

|Folder|Contents|
|-|-|
|SQL/original|Original PostgreSQL data-loading and EDA scripts provided or used in the project|
|SQL/analysis|Organized read-only queries for profiling, standardization and the five selected cases|
|SQL/reference\_only|Alternative project schema; supplied for context, not for execution|
|PowerBI|Reference DAX calculations for the date table and report measures|
|Data|The six original synthetic JSON datasets|
|Documentation|Metric definitions, validation findings and data-quality limitations|

## Safe reproduction sequence

1. **Use a new empty PostgreSQL database.** Inspect the original
SQL/original/investment\_data\_load.sql before running it. It starts with
DROP TABLE statements, including CASCADE, and will remove existing tables
with the indicated names. Never execute it in a database containing work
you need to preserve.
2. Verify the six source tables are loaded. The original loading script
creates them in dependency-safe order, then inserts the synthetic data.
3. Run SQL/original/wealth\_analytics\_eda.sql for the source exploratory audit
and SQL/analysis/01\_eda\_and\_integrity.sql for consolidated checks.
4. Inspect SQL/analysis/02\_cleaning\_and\_currency.sql. Its SELECT statements
demonstrate status, date, epoch and NGN standardization; they do not create
or overwrite cleaned tables.
5. Run SQL/analysis/03 through 06 for Use Cases 1-4. Case 1 remains a
diagnostic pending the opening-balance business rule; Case 3 uses a fixed
November 2026 review month for reproducibility.
6. Run SQL/analysis/07\_use\_case\_08\_dashboard\_support.sql for dashboard
supporting datasets.
7. In Power BI, import the required clean/source tables, establish
one-to-many relationships, create/mark the date table, and paste each
measure from PowerBI/power\_bi\_reference\_measures.dax **individually**.
Adjust table/column names to match the saved Power BI model; the DAX file
is a documented reconstruction, not an exported PBIX measure definition.
8. Compare results to Documentation/VALIDATION\_RESULTS.md and apply the
documented limitations before interpreting balances or AUM.

## Source table names and keys

The original PostgreSQL source tables include case-sensitive names:

* public."Accounts\_Master" (account\_id)
* public.wallet\_transactions (acct\_no -> account\_id)
* public.investment\_products ("Product\_ID")
* public."Portfolio\_Holdings" (account\_fk -> account\_id, prod\_code -> "Product\_ID")
* public.payment\_methods (user\_id -> account\_id)
* public.auto\_invest\_rules (account\_id; saved\_card\_ref -> card\_id)

Cleaned working copies used during Power BI preparation were named
accounts\_master\_clean and wallet\_transactions\_clean. The SQL analysis files
read the raw tables so they do not depend on a specific cleaned-table schema.

## Calculation rules

* All financial amounts are labelled **NGN**, as confirmed during the project.
No foreign-exchange conversion was performed.
* Successful deposits and investment redemptions increase wallet movement;
successful withdrawals and investment purchases decrease it.
* Investment exposure uses positive net units and proportional remaining
purchase principal. It is **not** a mark-to-market AUM valuation.
* Auto-invest adoption is measured against unique **saved-card customers**,
not all registered customers.
* The projected weekly auto-invest amount assumes every enabled rule runs:
7 x daily + weekly + (12/52) x monthly.
* Monthly wallet funding includes successful DEPOSIT and WITHDRAWAL
transactions only.

## Status and analytical cautions

1. **Use Case 1:** No original opening-wallet ledger was provided; the
difference between a recorded wallet snapshot and transaction movements
is provisional. Four duplicated payment references also require review.
2. **Use Case 2:** 806 account-product combinations have negative net units.
The principal estimate excludes those positions.
3. **Use Case 3:** The source draft's gross maturity totals included both
BUY and SELL records as positive principal. The refined maturity schedule
estimates remaining positive holdings, not contractual redemption cash.
4. **Use Case 4:** The correct saved-card denominator is 400 customers.
Scheduled weekly volume is an estimate, not settled payment volume.
5. **Use Case 8:** The two exported dashboard pages demonstrate broad wallet,
investment and payment analytics. A true historical monthly AUM valuation,
a KYC filter and scheduled-refresh proof cannot be established from the
supplied export alone.

### Important difference between schema files

SQL/reference\_only/Investment\_Business\_Schema.sql is an earlier illustrative
schema containing DROP statements and a unique-reference constraint. It is
**not interchangeable** with the actual data load because the dataset contains
duplicate gateway references. Do not execute this reference-only script.

## Evidence provenance

* SQL/original and Data contain original supplied files.
* SQL/analysis and PowerBI are consolidated or refined supporting scripts
based on the project's analytical logic. They are provided to support
reproducibility and may not be identical line-for-line to prior screenshots.
* Numeric summary checks were independently recalculated from the six source
JSON files with decimal arithmetic. The review did not change source data.
* No Python notebook or PBIX file is presented as an original working file.

## Submitted files

The ZIP includes a SHA-256 checksum manifest. The separate final methodology
PDF contains the SQL explanations, calculations, limitations and Power BI logic.

