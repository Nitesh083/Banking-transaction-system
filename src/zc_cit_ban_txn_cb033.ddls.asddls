@EndUserText.label: 'Transaction Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@UI: { headerInfo: { typeName: 'Transaction', typeNamePlural: 'Transactions' } }
define view entity ZC_CIT_BAN_TXN_CB033 
  as projection on ZCIT_BAN_TRANSA_CB033
{
  /* 1. Add the Facet to create the "Form Box" on the screen */
  @UI.facet: [
    { id: 'TransactionDetails', type: #IDENTIFICATION_REFERENCE, label: 'Transaction Information', position: 10 }
  ]

  @UI.hidden: true
  key TxnId,
  
  @UI.hidden: true
  AccountId,

  /* 2. Add identification annotations and labels to all fields */
  @EndUserText.label: 'Transaction Date'
  @UI: { lineItem: [{ position: 10 }], identification: [{ position: 10 }] }
  TxnDate,

  @EndUserText.label: 'Type (DEPOSIT or WITHDRAW)'
  @UI: { lineItem: [{ position: 20 }], identification: [{ position: 20 }] }
  TxnType,

  @EndUserText.label: 'Transaction Amount'
  @UI: { lineItem: [{ position: 30, criticality: 'AmountCriticality' }], identification: [{ position: 30 }] }
  Amount,
  
  @EndUserText.label: 'Currency'
  @UI: { identification: [{ position: 40 }] }
  Currency,

  @UI.hidden: true 
  AmountCriticality,

  /* Associations */
  _Account : redirected to parent ZC_CIT_BAN_ACC_CB033
}
