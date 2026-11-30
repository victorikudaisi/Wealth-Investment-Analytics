-- adoption denominator is customers with at least one saved card
with saved_card_customers as (
    select distinct user_id as account_id
    from public.payment_methods
), enabled_customers as (
    select distinct account_id
    from public.auto_invest_rules
    where lower(trim(is_enabled)) = 'true'
)
select count(distinct s.account_id) as customers_with_saved_card,
       count(distinct e.account_id) as saved_card_customers_with_enabled_rule,
       round(
         count(distinct e.account_id) * 100.0
         / nullif(count(distinct s.account_id), 0), 2
       ) as adoption_rate_percent
from saved_card_customers s
left join enabled_customers e on e.account_id = s.account_id;

-- normalize daily weekly and monthly debits to an average week
with enabled_rules as (
    select upper(trim(frequency)) as frequency_clean,
           recurring_amount
    from public.auto_invest_rules
    where lower(trim(is_enabled)) = 'true'
)
select coalesce(frequency_clean, 'TOTAL') as frequency,
       count(*) as enabled_rules,
       round(sum(recurring_amount), 2) as amount_per_run_ngn,
       round(sum(
         recurring_amount * case
           when frequency_clean = 'DAILY' then 7.0
           when frequency_clean = 'WEEKLY' then 1.0
           when frequency_clean = 'MONTHLY' then 12.0 / 52.0
           else 0
         end
       ), 2) as projected_average_weekly_ngn
from enabled_rules
group by rollup(frequency_clean)
order by grouping(frequency_clean), frequency;

-- validate that each enabled rule uses a card belonging to its account
select r.rule_id, r.account_id, r.saved_card_ref, c.user_id as card_owner
from public.auto_invest_rules r
join public.payment_methods c on c.card_id = r.saved_card_ref
where lower(trim(r.is_enabled)) = 'true'
  and r.account_id <> c.user_id;

-- forecast assumes all enabled debits succeed; it is not settled cash flow
