-- estimate principal still allocated to positive open positions
with investment_positions as (
    select account_fk, prod_code,
           sum(case when upper(trim(trade_type)) = 'BUY'
                    then units_quantity
                    when upper(trim(trade_type)) = 'SELL'
                    then -units_quantity else 0 end) as net_units,
           sum(case when upper(trim(trade_type)) = 'BUY'
                    then units_quantity else 0 end) as purchased_units,
           sum(case when upper(trim(trade_type)) = 'BUY'
                    then total_principal else 0 end) as purchase_principal
    from public."Portfolio_Holdings"
    group by account_fk, prod_code
)
select upper(trim(a."KYC_Status")) as kyc_status,
       count(distinct p.account_fk) as affected_accounts,
       round(sum(p.purchase_principal * p.net_units
                 / nullif(p.purchased_units, 0)), 2)
           as estimated_outstanding_principal_ngn
from investment_positions p
join public."Accounts_Master" a on a.account_id = p.account_fk
where p.net_units > 0
  and p.purchased_units > 0
group by upper(trim(a."KYC_Status"))
order by estimated_outstanding_principal_ngn desc;

-- the estimate uses average purchase cost, not current market value
-- negative net positions are excluded and must be reviewed separately
