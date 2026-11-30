-- estimate historical wallet movements from successful transactions
with wallet_movements as (
    select acct_no as account_id,
           sum(
             case
               when upper(trim(status)) = 'SUCCESSFUL' then
                 case
                   when upper(trim(txn_type)) = 'DEPOSIT' then amount
                   when upper(trim(txn_type)) = 'WITHDRAWAL' then -amount
                   when upper(trim(txn_type)) = 'INVESTMENT_PURCHASE' then -amount
                   when upper(trim(txn_type)) = 'INVESTMENT_REDEMPTION' then amount
                   else 0
                 end
               else 0
             end
           ) as net_transaction_movement
    from public.wallet_transactions
    group by acct_no
), reconciliation as (
    select a.account_id,
           a.wallet_balance as recorded_balance,
           coalesce(w.net_transaction_movement, 0) as computed_movement,
           a.wallet_balance -
               coalesce(w.net_transaction_movement, 0) as signed_variance
    from public."Accounts_Master" a
    left join wallet_movements w on w.account_id = a.account_id
)
select account_id,
       round(recorded_balance, 2) as recorded_balance_ngn,
       round(computed_movement, 2) as historical_movement_ngn,
       round(signed_variance, 2) as variance_ngn,
       round(abs(signed_variance), 2) as absolute_variance_ngn,
       count(*) filter (where abs(signed_variance) > 0.01)
           over () as flagged_accounts,
       round(sum(abs(signed_variance)) over (), 2)
           as total_absolute_variance_ngn
from reconciliation
order by abs(signed_variance) desc nulls last;

-- this is a diagnostic, not a certified closing-balance reconciliation
-- opening balances and duplicate gateway retries must be confirmed
