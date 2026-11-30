-- normalize customer status while preserving the original values
select account_id, user_ref_no, full_name, wallet_balance, created_on,
       "KYC_Status" as kyc_status_raw,
       upper(trim("KYC_Status")) as kyc_status_clean
from public."Accounts_Master";

-- convert wallet dates and standardize labels for analysis
select transaction_id, acct_no, reference_code, amount,
       txn_type, upper(trim(txn_type)) as txn_type_clean,
       status, upper(trim(status)) as status_clean,
       value_date, to_date(value_date, 'DD/MM/YYYY') as transaction_date,
       'NGN'::varchar(3) as reporting_currency
from public.wallet_transactions;

-- identify malformed wallet dates before relying on conversion
select transaction_id, value_date
from public.wallet_transactions
where case
        when value_date is null then true
        when value_date !~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$' then true
        when substring(value_date, 1, 2)::int not between 1 and 31
          or substring(value_date, 4, 2)::int not between 1 and 12
          or substring(value_date, 7, 4)::int not between 1 and 9999
          then true
        else to_char(to_date(value_date, 'DD/MM/YYYY'), 'DD/MM/YYYY') <> value_date
      end;

-- normalize recurring-rule flags and the stored unix timestamp
select rule_id, account_id, saved_card_ref, target_product,
       upper(trim(frequency)) as frequency_clean,
       recurring_amount,
       lower(trim(is_enabled)) = 'true' as enabled_flag,
       to_timestamp(next_run_epoch) as next_run_timestamp
from public.auto_invest_rules;

-- preserve meaningful missing values; null nav is valid for term products
select asset_class, count(*) as products,
       count(*) filter (where nav_per_unit is null) as missing_nav,
       count(*) filter (where maturity_date is null) as open_ended_products
from public.investment_products
group by asset_class
order by asset_class;

-- report values in ngn; attaching the label does not change the numbers
select 'NGN'::varchar(3) as reporting_currency,
       round(sum(wallet_balance), 2) as recorded_wallet_balance_ngn
from public."Accounts_Master";
