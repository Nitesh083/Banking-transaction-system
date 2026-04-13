@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Transaction Interface View'
define view entity ZCIT_BAN_TRANSA_CB033 
  as select from zcit_b_txn_033
  association to parent Zcit_Ban_Accou_CB033 as _Account 
    on $projection.AccountId = _Account.AccountId
{
  key txn_id as TxnId,
  account_id as AccountId,
  txn_type as TxnType,
  @Semantics.amount.currencyCode: 'Currency'
  amount as Amount,
  currency as Currency,
  txn_date as TxnDate,

  /* Add the logic here in the base view! */
  case txn_type
    when 'DEPOSIT' then 3
    when 'WITHDRAW' then 1
    else 0
  end as AmountCriticality,

  /* Associations */
  _Account
}
