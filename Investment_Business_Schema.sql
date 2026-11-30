-- ==========================================
-- Business 2: Wealth Management & Investment Platform (Updated)
-- Schema: PostgreSQL
-- ==========================================

DROP TABLE IF EXISTS auto_invest_rules;
DROP TABLE IF EXISTS payment_methods;
DROP TABLE IF EXISTS Portfolio_Holdings;
DROP TABLE IF EXISTS investment_products;
DROP TABLE IF EXISTS wallet_transactions;
DROP TABLE IF EXISTS Accounts_Master;

-- 1. Accounts_Master (User & Wallet Management)
CREATE TABLE Accounts_Master (
    account_id BIGSERIAL PRIMARY KEY,
    user_ref_no VARCHAR(50) UNIQUE NOT NULL, -- e.g., 'USR-88219'
    full_name VARCHAR(150) NOT NULL,
    wallet_balance NUMERIC(15, 2) NOT NULL DEFAULT 0.00, -- Flaw: Denormalized ledger sum
    KYC_Status VARCHAR(20) NOT NULL DEFAULT 'Pending', -- Flaw: Mixed casing ('VERIFIED', 'Pending', 'rejected')
    created_on DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 2. wallet_transactions (Wallet Cash Flow & Transfers)
-- NOTE: Uses UUID primary key, string value_date, and withdrawal payout destination columns.
CREATE TABLE wallet_transactions (
    transaction_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    acct_no BIGINT NOT NULL, -- Flaw: Misnamed FK to Accounts_Master(account_id)
    txn_type VARCHAR(30) NOT NULL, -- 'DEPOSIT', 'WITHDRAWAL', 'INVESTMENT_PURCHASE', 'INVESTMENT_REDEMPTION'
    payment_source VARCHAR(40) NOT NULL, -- 'CARD', 'BANK_TRANSFER', 'INTRA_CUSTOMER_TRANSFER', 'WALLET'
    amount NUMERIC(15, 2) NOT NULL,
    value_date VARCHAR(10) NOT NULL, -- Flaw: Stored as 'DD/MM/YYYY' text instead of DATE
    reference_code VARCHAR(100) UNIQUE NOT NULL,
    dest_bank_code VARCHAR(20), -- Populated on WITHDRAWAL (e.g., '058' for GTB, '011' for FirstBank)
    dest_account_no VARCHAR(20), -- Populated on WITHDRAWAL (e.g., '0123456789')
    status VARCHAR(20) NOT NULL DEFAULT 'SUCCESSFUL', -- 'SUCCESSFUL', 'FAILED', 'PENDING'
    CONSTRAINT fk_wallet_account FOREIGN KEY (acct_no) REFERENCES Accounts_Master(account_id)
);

-- 3. investment_products (Asset Catalog)
CREATE TABLE investment_products (
    Product_ID VARCHAR(50) PRIMARY KEY, -- e.g., 'TB-91D-2026', 'EQ-MTN-01'
    asset_class VARCHAR(40) NOT NULL, -- 'TBILLS', 'FIXED_INCOME', 'MUTUAL_FUNDS', 'SAVINGS', 'COMMERCIAL_PAPER', 'EQUITY'
    product_name VARCHAR(150) NOT NULL,
    interest_rate_pa NUMERIC(6, 4), -- e.g., 0.1450 for 14.5% (Null for Equity)
    nav_per_unit NUMERIC(12, 4), -- Price/Unit for Funds & Equity
    maturity_date DATE
);

-- 4. Portfolio_Holdings (Investments Engine)
CREATE TABLE Portfolio_Holdings (
    holding_id BIGSERIAL PRIMARY KEY,
    account_fk BIGINT NOT NULL, -- Flaw: Misnamed FK to Accounts_Master(account_id)
    prod_code VARCHAR(50) NOT NULL, -- Flaw: Misnamed FK to investment_products(Product_ID)
    trade_type VARCHAR(10) NOT NULL, -- 'BUY', 'SELL'
    units_quantity NUMERIC(15, 4) NOT NULL,
    unit_price NUMERIC(12, 4) NOT NULL,
    total_principal NUMERIC(15, 2) NOT NULL,
    trade_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_holding_account FOREIGN KEY (account_fk) REFERENCES Accounts_Master(account_id),
    CONSTRAINT fk_holding_product FOREIGN KEY (prod_code) REFERENCES investment_products(Product_ID)
);

-- 5. payment_methods (Saved Cards & Mandates)
CREATE TABLE payment_methods (
    card_id SERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL, -- FK to Accounts_Master(account_id)
    card_token VARCHAR(255) NOT NULL,
    masked_pan VARCHAR(20) NOT NULL, -- e.g., '411111******1111'
    expiry_dt VARCHAR(5) NOT NULL, -- Flaw: Stored as 'MM/YY' text
    is_active INT NOT NULL DEFAULT 1, -- Flaw: Integer flag (1/0) instead of BOOLEAN
    CONSTRAINT fk_card_user FOREIGN KEY (user_id) REFERENCES Accounts_Master(account_id)
);

-- 6. auto_invest_rules (Recurring Investments Engine)
CREATE TABLE auto_invest_rules (
    rule_id SERIAL PRIMARY KEY,
    account_id BIGINT NOT NULL, -- FK to Accounts_Master(account_id)
    saved_card_ref INT NOT NULL, -- FK to payment_methods(card_id)
    target_product VARCHAR(50) NOT NULL, -- FK to investment_products(Product_ID)
    frequency VARCHAR(20) NOT NULL, -- 'DAILY', 'WEEKLY', 'MONTHLY'
    recurring_amount NUMERIC(12, 2) NOT NULL,
    next_run_epoch BIGINT NOT NULL, -- Flaw: Stored as Unix Epoch timestamp
    is_enabled VARCHAR(5) NOT NULL DEFAULT 'TRUE', -- Flaw: Stored as string 'TRUE'/'FALSE'
    CONSTRAINT fk_rule_account FOREIGN KEY (account_id) REFERENCES Accounts_Master(account_id),
    CONSTRAINT fk_rule_card FOREIGN KEY (saved_card_ref) REFERENCES payment_methods(card_id),
    CONSTRAINT fk_rule_product FOREIGN KEY (target_product) REFERENCES investment_products(Product_ID)
);