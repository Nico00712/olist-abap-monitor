CLASS ltc_reconciliation DEFINITION FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    DATA reconciliation TYPE REF TO zcl_ol_reconciliation.

    METHODS setup.

    METHODS matched FOR TESTING
      RAISING zcx_ol_reconciliation.

    METHODS underpaid FOR TESTING
      RAISING zcx_ol_reconciliation.

    METHODS overpaid FOR TESTING
      RAISING zcx_ol_reconciliation.

    METHODS unpaid FOR TESTING
      RAISING zcx_ol_reconciliation.

    METHODS no_items FOR TESTING
      RAISING zcx_ol_reconciliation.

ENDCLASS.


CLASS ltc_reconciliation IMPLEMENTATION.

  METHOD setup.

    reconciliation = NEW zcl_ol_reconciliation( ).

  ENDMETHOD.


  METHOD matched.

    DATA(result) = reconciliation->reconcile(
      order_id     = 'TEST001'
      currency     = 'BRL'
      order_amount = 150
      paid_amount  = 150
      item_count   = 3
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-status
      exp = 'MATCHED'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-difference
      exp = 0
    ).

  ENDMETHOD.


  METHOD underpaid.

    DATA(result) = reconciliation->reconcile(
      order_id     = 'TEST002'
      currency     = 'BRL'
      order_amount = 150
      paid_amount  = 100
      item_count   = 3
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-status
      exp = 'UNDERPAID'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-difference
      exp = 50
    ).

  ENDMETHOD.


  METHOD overpaid.

    DATA(result) = reconciliation->reconcile(
      order_id     = 'TEST003'
      currency     = 'BRL'
      order_amount = 150
      paid_amount  = 200
      item_count   = 3
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-status
      exp = 'OVERPAID'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-difference
      exp = -50
    ).

  ENDMETHOD.


  METHOD unpaid.

    DATA(result) = reconciliation->reconcile(
      order_id     = 'TEST004'
      currency     = 'BRL'
      order_amount = 150
      paid_amount  = 0
      item_count   = 3
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-status
      exp = 'UNPAID'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-difference
      exp = 150
    ).

  ENDMETHOD.


  METHOD no_items.

    DATA(result) = reconciliation->reconcile(
      order_id     = 'TEST005'
      currency     = 'BRL'
      order_amount = 0
      paid_amount  = 0
      item_count   = 0
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-status
      exp = 'NO_ITEMS'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = result-difference
      exp = 0
    ).

  ENDMETHOD.

ENDCLASS.


CLASS ltc_reconciliation_errors DEFINITION FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    DATA reconciliation TYPE REF TO zcl_ol_reconciliation.

    METHODS setup.

    METHODS missing_order_id FOR TESTING.
    METHODS missing_currency FOR TESTING.
    METHODS negative_order_amount FOR TESTING.
    METHODS negative_paid_amount FOR TESTING.
    METHODS negative_item_count FOR TESTING.

ENDCLASS.


CLASS ltc_reconciliation_errors IMPLEMENTATION.

  METHOD setup.

    reconciliation = NEW zcl_ol_reconciliation( ).

  ENDMETHOD.


  METHOD missing_order_id.

    TRY.

        reconciliation->reconcile(
          order_id     = ''
          currency     = 'BRL'
          order_amount = 150
          paid_amount  = 150
          item_count   = 3
        ).

        cl_abap_unit_assert=>fail(
          msg = 'Expected exception was not raised'
        ).

      CATCH zcx_ol_reconciliation INTO DATA(error).

        cl_abap_unit_assert=>assert_equals(
          act = error->reason
          exp = 'Order ID must not be empty'
        ).

    ENDTRY.

  ENDMETHOD.


  METHOD missing_currency.

    TRY.

        reconciliation->reconcile(
          order_id     = 'TEST001'
          currency     = ''
          order_amount = 150
          paid_amount  = 150
          item_count   = 3
        ).

        cl_abap_unit_assert=>fail(
          msg = 'Expected exception was not raised'
        ).

      CATCH zcx_ol_reconciliation INTO DATA(error).

        cl_abap_unit_assert=>assert_equals(
          act = error->reason
          exp = 'Currency must not be empty'
        ).

    ENDTRY.

  ENDMETHOD.


  METHOD negative_order_amount.

    TRY.

        reconciliation->reconcile(
          order_id     = 'TEST001'
          currency     = 'BRL'
          order_amount = -150
          paid_amount  = 150
          item_count   = 3
        ).

        cl_abap_unit_assert=>fail(
          msg = 'Expected exception was not raised'
        ).

      CATCH zcx_ol_reconciliation INTO DATA(error).

        cl_abap_unit_assert=>assert_equals(
          act = error->reason
          exp = 'Order amount must not be negative'
        ).

    ENDTRY.

  ENDMETHOD.


  METHOD negative_paid_amount.

    TRY.

        reconciliation->reconcile(
          order_id     = 'TEST001'
          currency     = 'BRL'
          order_amount = 150
          paid_amount  = -100
          item_count   = 3
        ).

        cl_abap_unit_assert=>fail(
          msg = 'Expected exception was not raised'
        ).

      CATCH zcx_ol_reconciliation INTO DATA(error).

        cl_abap_unit_assert=>assert_equals(
          act = error->reason
          exp = 'Paid amount must not be negative'
        ).

    ENDTRY.

  ENDMETHOD.


  METHOD negative_item_count.

    TRY.

        reconciliation->reconcile(
          order_id     = 'TEST001'
          currency     = 'BRL'
          order_amount = 150
          paid_amount  = 150
          item_count   = -1
        ).

        cl_abap_unit_assert=>fail(
          msg = 'Expected exception was not raised'
        ).

      CATCH zcx_ol_reconciliation INTO DATA(error).

        cl_abap_unit_assert=>assert_equals(
          act = error->reason
          exp = 'Item count must not be negative'
        ).

    ENDTRY.

  ENDMETHOD.

ENDCLASS.
