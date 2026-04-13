@EndUserText.label: 'Bank Account Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@UI: {
  headerInfo: { typeName: 'Account', 
                typeNamePlural: 'Accounts', 
                title: { type: #STANDARD, value: 'CustomerName' },
                description: { type: #STANDARD, value: 'AcctType' } } /* <- Updated here */
}
define root view entity ZC_CIT_BAN_ACC_CB033 
  provider contract transactional_query
  as projection on Zcit_Ban_Accou_CB033
{
  @UI.facet: [
    { id: 'HeaderBalance', purpose: #HEADER, type: #DATAPOINT_REFERENCE, targetQualifier: 'BalanceData' },
    { id: 'AccountInfo', type: #IDENTIFICATION_REFERENCE, label: 'Account Details', position: 10 },
    { id: 'Transactions', type: #LINEITEM_REFERENCE, targetElement: '_Transactions', label: 'Transaction History', position: 20 }
  ]

  @UI.hidden: true
  key AccountId,

@EndUserText.label: 'Customer Name'    /* <-- Add this line! */
  @UI: { lineItem: [{ position: 10 }], identification: [{ position: 10 }] }
  CustomerName,

  @EndUserText.label: 'Account Type'
  @UI: { lineItem: [{ position: 20 }], identification: [{ position: 20 }] }
  AccountType as AcctType,   /* <- Aliased here to fix the crash! */

  @UI: { lineItem: [{ position: 30 }], 
         dataPoint: { qualifier: 'BalanceData', title: 'Current Balance' } }
  Balance,
  Currency,

  @UI: { lineItem: [{ position: 40 }] }
  AccountStatus,

  /* Associations */
  _Transactions : redirected to composition child ZC_CIT_BAN_TXN_CB033
}
