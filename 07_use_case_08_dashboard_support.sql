-- monthly external wallet inflows and outflows
select date_trunc('month', to_date(value_date, 'DD/MM/YYYY'))::date as month_start,
       round(sum(amount) filter (
         where upper(trim(status)) = 'SUCCESSFUL'
           and upper(trim(txn_type)) = 'DEPOSIT'
       ), 2) as deposits_ngn,
       round(sum(amount) filter (
         where upper(trim(status)) = 'SUCCESSFUL'
           and upper(trim(txn_type)) = 'WITHDRAWAL'
       ), 2) as withdrawals_ngn,
       round(
         coalesce(sum(amount) filter (
           where upper(trim(status)) = 'SUCCESSFUL'
             and upper(trim(txn_type)) = 'DEPOSIT'
         ), 0)
         - coalesce(sum(amount) filter (
           where upper(trim(status)) = 'SUCCESSFUL'
             and upper(trim(txn_type)) = 'WITHDRAWAL'
         ), 0), 2
       ) as net_external_funding_ngn
from public.wallet_transactions
group by 1
order by month_start;

-- period investors are distinct accounts with a recorded trade in the month
select date_trunc('month', trade_timestamp)::date as month_start,
       count(distinct account_fk) as investors_trading_in_month
from public."Portfolio_Holdings"
group by 1
order by month_start;

-- buy less sell principal is net trade flow, not true market-valued aum
select date_trunc('month', h.trade_timestamp)::date as month_start,
       p.asset_class,
       round(sum(
         case when upper(trim(h.trade_type)) = 'BUY'
              then h.total_principal
              when upper(trim(h.trade_type)) = 'SELL'
              then -h.total_principal
              else 0 end
       ), 2) as monthly_net_trade_flow_ngn
from public."Portfolio_Holdings" h
join public.investment_products p on p."Product_ID" = h.prod_code
group by 1, 2
order by month_start, asset_class;

-- current open-position principal by asset class is a cost-basis proxy
with positions as (
    select account_fk, prod_code,
           sum(case when upper(trim(trade_type)) = 'BUY'
                    then units_quantity
                    when upper(trim(trade_type)) = 'SELL'
                    then -units_quantity else 0 end) as net_units,
           sum(case when upper(trim(trade_type)) = 'BUY'
                    then units_quantity else 0 end) as bought_units,
           sum(case when upper(trim(trade_type)) = 'BUY'
                    then total_principal else 0 end) as bought_principal
    from public."Portfolio_Holdings"
    group by account_fk, prod_code
)
select p.asset_class,
       count(distinct x.account_fk) as open_investor_accounts,
       round(sum(x.bought_principal * x.net_units
                 / nullif(x.bought_units, 0)), 2)
           as estimated_open_principal_ngn
from positions x
join public.investment_products p on p."Product_ID" = x.prod_code
where x.net_units > 0 and x.bought_units > 0
group by p.asset_class
order by estimated_open_principal_ngn desc;

-- true historical aum requires dated holdings and matching valuation prices
