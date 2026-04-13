@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Account Interface View'
define root view entity Zcit_Ban_Accou_CB033 
  as select from ZCIT_B_ACC_033
  composition [0..*] of ZCIT_BAN_TRANSA_CB033 as _Transactions
{
  key account_id as AccountId,
  customer_name as CustomerName,
  account_type as AccountType,
  @Semantics.amount.currencyCode: 'Currency'
  balance as Balance,
  currency as Currency,
  account_status as AccountStatus,
  
  /* Admin Data */
  created_at as CreatedAt,
  last_changed_at as LastChangedAt,

  /* Associations */
  _Transactions
}
