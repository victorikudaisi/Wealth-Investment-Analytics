-- inspect the six loaded source tables
select 'accounts' as entity, count(*) as row_count from public."Accounts_Master"
union all select 'wallet_transactions', count(*) from public.wallet_transactions
union all select 'investment_products', count(*) from public.investment_products
union all select 'portfolio_holdings', count(*) from public."Portfolio_Holdings"
union all select 'payment_methods', count(*) from public.payment_methods
union all select 'auto_invest_rules', count(*) from public.auto_invest_rules;

-- inspect loaded column names and types
select table_name, column_name, data_type, is_nullable
from information_schema.columns
where table_schema = 'public'
  and table_name in (
    'Accounts_Master', 'wallet_transactions', 'investment_products',
    'Portfolio_Holdings', 'payment_methods', 'auto_invest_rules'
  )
order by table_name, ordinal_position;

-- check required fields without changing the raw tables
select 'accounts' as entity, count(*) as rows_checked,
       count(*) filter (where "KYC_Status" is null) as missing_status_or_date,
       count(*) filter (where wallet_balance is null) as missing_amount_or_key
from public."Accounts_Master"
union all
select 'wallet_transactions', count(*),
       count(*) filter (where value_date is null or status is null),
       count(*) filter (where acct_no is null or amount is null)
from public.wallet_transactions
union all
select 'investment_products', count(*),
       count(*) filter (where asset_class is null),
       count(*) filter (where "Product_ID" is null)
from public.investment_products
union all
select 'portfolio_holdings', count(*),
       count(*) filter (where trade_timestamp is null),
       count(*) filter (where account_fk is null or prod_code is null)
from public."Portfolio_Holdings"
union all
select 'payment_methods', count(*),
       count(*) filter (where expiry_dt is null),
       count(*) filter (where user_id is null)
from public.payment_methods
union all
select 'auto_invest_rules', count(*),
       count(*) filter (where is_enabled is null or next_run_epoch is null),
       count(*) filter (where account_id is null or saved_card_ref is null)
from public.auto_invest_rules;

-- profile transaction types and statuses
select upper(trim(txn_type)) as transaction_type,
       upper(trim(status)) as transaction_status,
       count(*) as transactions,
       round(sum(amount), 2) as recorded_amount_ngn
from public.wallet_transactions
group by 1, 2
order by 1, 2;

-- identify duplicate payment references without deleting evidence
select reference_code, count(*) as occurrences,
       count(distinct (to_jsonb(t) - 'transaction_id')) as distinct_payloads
from public.wallet_transactions t
group by reference_code
having count(*) > 1
order by occurrences desc, reference_code;

-- validate account and product joins
select count(*) filter (where a.account_id is null) as unknown_wallet_accounts
from public.wallet_transactions t
left join public."Accounts_Master" a on a.account_id = t.acct_no;

select count(*) filter (where a.account_id is null) as unknown_holding_accounts,
       count(*) filter (where p."Product_ID" is null) as unknown_products
from public."Portfolio_Holdings" h
left join public."Accounts_Master" a on a.account_id = h.account_fk
left join public.investment_products p on p."Product_ID" = h.prod_code;

-- identify transaction value mismatches in the investment ledger
select count(*) as trade_records,
       count(*) filter (
         where abs(total_principal - units_quantity * unit_price) > 0.01
       ) as principal_discrepancies
from public."Portfolio_Holdings";

-- inspect impossible open positions requiring additional business rules
select count(*) as negative_account_product_positions
from (
  select account_fk, prod_code,
         sum(case when upper(trim(trade_type)) = 'BUY' then units_quantity
                  when upper(trim(trade_type)) = 'SELL' then -units_quantity
                  else 0 end) as net_units
  from public."Portfolio_Holdings"
  group by account_fk, prod_code
) p
where p.net_units < 0;
