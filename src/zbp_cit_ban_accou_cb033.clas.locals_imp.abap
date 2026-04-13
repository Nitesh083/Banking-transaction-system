" 1. GLOBAL BUFFER CLASS
" This holds the data temporarily before saving to the database
CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    CLASS-DATA: gt_account_create TYPE TABLE OF zcit_b_acc_033,
                gt_account_update TYPE TABLE OF zcit_b_acc_033,
                gt_account_delete TYPE TABLE OF zcit_b_acc_033,
                gt_txn_create     TYPE TABLE OF zcit_b_txn_033,
                gt_txn_update     TYPE TABLE OF zcit_b_txn_033,
                gt_txn_delete     TYPE TABLE OF zcit_b_txn_033.
ENDCLASS.

" ====================================================================
" HEADER BEHAVIOR HANDLER (ACCOUNT)
" ====================================================================
CLASS lhc_Account DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Account RESULT result.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Account.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Account.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Account.
    METHODS read FOR READ
      IMPORTING keys FOR READ Account RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Account.
    METHODS rba_Transactions FOR READ
      IMPORTING keys_rba FOR READ Account\_Transactions FULL result_requested RESULT result LINK association_links.
    METHODS cba_Transactions FOR MODIFY
      IMPORTING entities_cba FOR CREATE Account\_Transactions.
ENDCLASS.

CLASS lhc_Account IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    " Push new account data to the create buffer
    LOOP AT entities INTO DATA(ls_entity).
      APPEND VALUE #(
          account_id     = ls_entity-AccountId
          customer_name  = ls_entity-CustomerName
          account_type   = ls_entity-AccountType
          balance        = ls_entity-Balance
          currency       = ls_entity-Currency
          account_status = ls_entity-AccountStatus
      ) TO lcl_buffer=>gt_account_create.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    " Push updated account data to the update buffer
    LOOP AT entities INTO DATA(ls_entity).
      APPEND VALUE #(
          account_id     = ls_entity-AccountId
          customer_name  = ls_entity-CustomerName
          account_type   = ls_entity-AccountType
          balance        = ls_entity-Balance
          currency       = ls_entity-Currency
          account_status = ls_entity-AccountStatus
      ) TO lcl_buffer=>gt_account_update.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    " Push deleted account keys to the delete buffer
    LOOP AT keys INTO DATA(ls_key).
      APPEND VALUE #( account_id = ls_key-AccountId ) TO lcl_buffer=>gt_account_delete.
    ENDLOOP.
  ENDMETHOD.

  METHOD cba_Transactions.
    " Push new child transactions to the transaction create buffer
    LOOP AT entities_cba INTO DATA(ls_cba).
      LOOP AT ls_cba-%target INTO DATA(ls_target).
        APPEND VALUE #(
          txn_id     = ls_target-TxnId
          account_id = ls_cba-AccountId " Link parent ID to child
          txn_type   = ls_target-TxnType
          amount     = ls_target-Amount
          currency   = ls_target-Currency
          txn_date   = ls_target-TxnDate
        ) TO lcl_buffer=>gt_txn_create.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    " 1. Check if keys are provided to avoid reading the whole table
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    " 2. Fetch the active data from your database table
    SELECT * FROM zcit_b_acc_033
      FOR ALL ENTRIES IN @keys
      WHERE account_id = @keys-AccountId
      INTO TABLE @DATA(lt_accounts).

    " 3. Map the database fields back to the RAP result structure
    LOOP AT lt_accounts INTO DATA(ls_db).
      INSERT VALUE #(
        AccountId     = ls_db-account_id
        CustomerName  = ls_db-customer_name
        AccountType   = ls_db-account_type
        Balance       = ls_db-balance
        Currency      = ls_db-currency
        AccountStatus = ls_db-account_status
      ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD rba_Transactions.
  ENDMETHOD.

ENDCLASS.

" ====================================================================
" ITEM BEHAVIOR HANDLER (TRANSACTION)
" ====================================================================
CLASS lhc_Transaction DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Transaction.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Transaction.
    METHODS read FOR READ
      IMPORTING keys FOR READ Transaction RESULT result.
    METHODS rba_Account FOR READ
      IMPORTING keys_rba FOR READ Transaction\_Account FULL result_requested RESULT result LINK association_links.
ENDCLASS.

CLASS lhc_Transaction IMPLEMENTATION.

  METHOD update.
    LOOP AT entities INTO DATA(ls_entity).
      APPEND VALUE #(
          txn_id     = ls_entity-TxnId
          account_id = ls_entity-AccountId
          txn_type   = ls_entity-TxnType
          amount     = ls_entity-Amount
          currency   = ls_entity-Currency
          txn_date   = ls_entity-TxnDate
      ) TO lcl_buffer=>gt_txn_update.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_key).
      APPEND VALUE #( txn_id = ls_key-TxnId ) TO lcl_buffer=>gt_txn_delete.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    SELECT * FROM zcit_b_txn_033
      FOR ALL ENTRIES IN @keys
      WHERE txn_id = @keys-TxnId
      INTO TABLE @DATA(lt_txns).

    LOOP AT lt_txns INTO DATA(ls_db).
      INSERT VALUE #(
        TxnId      = ls_db-txn_id
        AccountId  = ls_db-account_id
        TxnType    = ls_db-txn_type
        Amount     = ls_db-amount
        Currency   = ls_db-currency
        TxnDate    = ls_db-txn_date
      ) INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_Account.
  ENDMETHOD.

ENDCLASS.

" ====================================================================
" SAVER CLASS (DATABASE COMMITS & LOGIC)
" ====================================================================
CLASS lsc_ZCIT_BAN_ACCOU_CB033 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_ZCIT_BAN_ACCOU_CB033 IMPLEMENTATION.

  METHOD save.
    " 1. Process Header (Accounts) Database Operations
    IF lcl_buffer=>gt_account_create IS NOT INITIAL.
      INSERT zcit_b_acc_033 FROM TABLE @lcl_buffer=>gt_account_create.
    ENDIF.

    IF lcl_buffer=>gt_account_update IS NOT INITIAL.
      UPDATE zcit_b_acc_033 FROM TABLE @lcl_buffer=>gt_account_update.
    ENDIF.

    IF lcl_buffer=>gt_account_delete IS NOT INITIAL.
      DELETE zcit_b_acc_033 FROM TABLE @lcl_buffer=>gt_account_delete.
    ENDIF.

    " 2. Process Items (Transactions) Database Operations
    IF lcl_buffer=>gt_txn_create IS NOT INITIAL.
      INSERT zcit_b_txn_033 FROM TABLE @lcl_buffer=>gt_txn_create.
    ENDIF.

    IF lcl_buffer=>gt_txn_update IS NOT INITIAL.
      UPDATE zcit_b_txn_033 FROM TABLE @lcl_buffer=>gt_txn_update.
    ENDIF.

    IF lcl_buffer=>gt_txn_delete IS NOT INITIAL.
      DELETE zcit_b_txn_033 FROM TABLE @lcl_buffer=>gt_txn_delete.
    ENDIF.

    " 3. The Bulletproof Balance Recalculation
    " Gather all accounts that had any transaction activity
    DATA: lt_affected_accounts TYPE TABLE OF sysuuid_x16.

    LOOP AT lcl_buffer=>gt_txn_create INTO DATA(ls_c).
      APPEND ls_c-account_id TO lt_affected_accounts.
    ENDLOOP.
    LOOP AT lcl_buffer=>gt_txn_update INTO DATA(ls_u).
      APPEND ls_u-account_id TO lt_affected_accounts.
    ENDLOOP.
    LOOP AT lcl_buffer=>gt_txn_delete INTO DATA(ls_d).
      APPEND ls_d-account_id TO lt_affected_accounts.
    ENDLOOP.

    " Remove duplicates so we only recalculate each account once
    SORT lt_affected_accounts.
    DELETE ADJACENT DUPLICATES FROM lt_affected_accounts.

" Recalculate balance from scratch for affected accounts
    LOOP AT lt_affected_accounts INTO DATA(lv_acc_id).
      DATA lv_new_balance TYPE zcit_b_acc_033-balance. " <-- Parentheses removed here!
      lv_new_balance = 0.

      " Read ALL active transactions for this specific account
      SELECT txn_type, amount
        FROM zcit_b_txn_033
        WHERE account_id = @lv_acc_id
        INTO TABLE @DATA(lt_all_txns).

      " Sum them up correctly
      LOOP AT lt_all_txns INTO DATA(ls_db_txn).
        IF ls_db_txn-txn_type = 'DEPOSIT'.
          lv_new_balance = lv_new_balance + ls_db_txn-amount.
        ELSEIF ls_db_txn-txn_type = 'WITHDRAW'.
          lv_new_balance = lv_new_balance - ls_db_txn-amount.
        ENDIF.
      ENDLOOP.

      " Update the header table with the perfectly accurate sum
      UPDATE zcit_b_acc_033 SET balance = @lv_new_balance WHERE account_id = @lv_acc_id.
    ENDLOOP.

  ENDMETHOD.

  METHOD cleanup.
    " Clear buffers after saving to prevent memory leaks
    CLEAR: lcl_buffer=>gt_account_create,
           lcl_buffer=>gt_account_update,
           lcl_buffer=>gt_account_delete,
           lcl_buffer=>gt_txn_create,
           lcl_buffer=>gt_txn_update,
           lcl_buffer=>gt_txn_delete.
  ENDMETHOD.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
