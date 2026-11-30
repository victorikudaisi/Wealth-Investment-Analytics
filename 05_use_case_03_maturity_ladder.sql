-- as-of month is fixed to reproduce the november 2026 review
with settings as (
    select date '2026-11-01' as first_month
), months as (
    select generate_series(
             s.first_month::timestamp,
             s.first_month::timestamp + interval '5 months',
             interval '1 month'
           )::date as month_start
    from settings s
), positions as (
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
), due as (
    select date_trunc('month', i.maturity_date)::date as month_start,
           i.asset_class,
           count(*) as open_account_product_positions,
           round(sum(p.purchase_principal * p.net_units
                     / nullif(p.purchased_units, 0)), 2)
               as estimated_principal_due_ngn
    from positions p
    join public.investment_products i
      on i."Product_ID" = p.prod_code
    cross join settings s
    where p.net_units > 0
      and p.purchased_units > 0
      and i.maturity_date >= s.first_month
      and i.maturity_date < s.first_month + interval '6 months'
    group by date_trunc('month', i.maturity_date)::date, i.asset_class
)
select to_char(m.month_start, 'YYYY-MM') as maturity_month,
       coalesce(d.asset_class, 'NO_MATURITY') as asset_class,
       coalesce(d.open_account_product_positions, 0) as open_positions,
       coalesce(d.estimated_principal_due_ngn, 0) as principal_due_ngn
from months m
left join due d on d.month_start = m.month_start
order by m.month_start, d.asset_class;

-- scheduled principal uses open-position purchase cost
-- it is not a verified redemption liability or actual payout schedule
