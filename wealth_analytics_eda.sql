-- Verify table names and record counts
SELECT
    relname AS table_name,
    n_live_tup AS estimated_rows
FROM pg_stat_user_tables
ORDER BY relname;


-- Verify exact record counts for all six tables
SELECT 'Accounts_Master' AS table_name, COUNT(*) AS total_rows
FROM "Accounts_Master"

UNION ALL
SELECT 'wallet_transactions', COUNT(*)
FROM wallet_transactions

UNION ALL
SELECT 'investment_products', COUNT(*)
FROM investment_products

UNION ALL
SELECT 'Portfolio_Holdings', COUNT(*)
FROM "Portfolio_Holdings"

UNION ALL
SELECT 'payment_methods', COUNT(*)
FROM payment_methods

UNION ALL
SELECT 'auto_invest_rules', COUNT(*)
FROM auto_invest_rules;

-- Identify foreign key relationships
SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.constraint_schema = kcu.constraint_schema
JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
    AND tc.constraint_schema = ccu.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
ORDER BY tc.table_name, kcu.column_name;


-- Inspect columns and data types across all six tables
SELECT
    table_name,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;

-- Check missing values in customer accounts
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE user_ref_no IS NULL) AS missing_user_ref,
    COUNT(*) FILTER (WHERE full_name IS NULL) AS missing_names,
    COUNT(*) FILTER (WHERE wallet_balance IS NULL) AS missing_balances,
    COUNT(*) FILTER (WHERE "KYC_Status" IS NULL) AS missing_kyc,
    COUNT(*) FILTER (WHERE created_on IS NULL) AS missing_dates
FROM "Accounts_Master";


-- Check missing values in wallet transactions
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE acct_no IS NULL) AS missing_accounts,
    COUNT(*) FILTER (WHERE txn_type IS NULL) AS missing_txn_type,
    COUNT(*) FILTER (WHERE amount IS NULL) AS missing_amount,
    COUNT(*) FILTER (WHERE value_date IS NULL) AS missing_dates,
    COUNT(*) FILTER (WHERE reference_code IS NULL) AS missing_references,
    COUNT(*) FILTER (WHERE status IS NULL) AS missing_status
FROM wallet_transactions;

-- Check missing values in investment products
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE asset_class IS NULL) AS missing_asset_class,
    COUNT(*) FILTER (WHERE product_name IS NULL) AS missing_names,
    COUNT(*) FILTER (WHERE interest_rate_pa IS NULL) AS missing_rates,
    COUNT(*) FILTER (WHERE nav_per_unit IS NULL) AS missing_nav,
    COUNT(*) FILTER (WHERE maturity_date IS NULL) AS missing_maturity
FROM investment_products;

-- Check missing values in portfolio holdings
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE account_fk IS NULL) AS missing_accounts,
    COUNT(*) FILTER (WHERE prod_code IS NULL) AS missing_products,
    COUNT(*) FILTER (WHERE trade_type IS NULL) AS missing_trade_type,
    COUNT(*) FILTER (WHERE units_quantity IS NULL) AS missing_units,
    COUNT(*) FILTER (WHERE unit_price IS NULL) AS missing_prices,
    COUNT(*) FILTER (WHERE total_principal IS NULL) AS missing_principal,
    COUNT(*) FILTER (WHERE trade_timestamp IS NULL) AS missing_dates
FROM "Portfolio_Holdings";

-- Check missing values in payment methods
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_users,
    COUNT(*) FILTER (WHERE expiry_dt IS NULL) AS missing_expiry,
    COUNT(*) FILTER (WHERE is_active IS NULL) AS missing_status
FROM payment_methods;


-- Check missing values in auto-invest rules
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE account_id IS NULL) AS missing_accounts,
    COUNT(*) FILTER (WHERE saved_card_ref IS NULL) AS missing_cards,
    COUNT(*) FILTER (WHERE target_product IS NULL) AS missing_products,
    COUNT(*) FILTER (WHERE next_run_epoch IS NULL) AS missing_run_dates,
    COUNT(*) FILTER (WHERE is_enabled IS NULL) AS missing_status
FROM auto_invest_rules;

-- Identify duplicate customer reference numbers
SELECT
    user_ref_no,
    COUNT(*) AS duplicate_count
FROM "Accounts_Master"
GROUP BY user_ref_no
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Investigate duplicate customer reference
SELECT *
FROM "Accounts_Master"
WHERE user_ref_no = 'USR-92394';


-- Identify duplicate wallet transaction references
SELECT
    reference_code,
    COUNT(*) AS duplicate_count
FROM wallet_transactions
GROUP BY reference_code
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- Examine transactions sharing the same reference code
SELECT *
FROM wallet_transactions
WHERE reference_code IN (
    SELECT reference_code
    FROM wallet_transactions
    GROUP BY reference_code
    HAVING COUNT(*) > 1
)
ORDER BY reference_code;

-- Compare all transaction fields except the unique transaction ID

SELECT
    reference_code,
    COUNT(*) AS occurrences,
    COUNT(
        DISTINCT (to_jsonb(t) - 'transaction_id')
    ) AS distinct_records
FROM wallet_transactions AS t
GROUP BY reference_code
HAVING COUNT(*) > 1
ORDER BY reference_code;


-- Examine transaction statuses and their frequencies

SELECT
    txn_type,
    status,
    COUNT(*) AS transaction_count
FROM wallet_transactions
GROUP BY
    txn_type,
    status
ORDER BY
    txn_type,
    transaction_count DESC;

-- CHECK TRANSACTION STATUS CONSISTENCY
SELECT
    status,
    COUNT(*) AS transaction_count,
    UPPER(TRIM(status)) AS standardized_status
FROM wallet_transactions
GROUP BY status
ORDER BY transaction_count DESC;


-- check transaction type consistency
SELECT
    txn_type,
    COUNT(*) AS transaction_count,
    UPPER(TRIM(txn_type)) AS standardized_type
FROM wallet_transactions
GROUP BY txn_type
ORDER BY transaction_count DESC;

-- check invalid transaction amounts
SELECT
    txn_type,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (WHERE amount <= 0) AS invalid_amounts
FROM wallet_transactions
GROUP BY txn_type
ORDER BY txn_type;

