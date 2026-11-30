CLASS zcl_ol_reconciliation DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .

    TYPES: BEGIN OF reconciliation_result,
                order_id TYPE zde_ol_id,
                currency TYPE c LENGTH 5,
                order_amount TYPE decfloat34 ,
                paid_amount TYPE decfloat34,
                difference TYPE decfloat34,
                status TYPE c LENGTH 15,
    END OF reconciliation_result.


    METHODS reconcile
        IMPORTING
            order_id TYPE zde_ol_id
            currency TYPE csequence
            order_amount TYPE decfloat34
            paid_amount TYPE decfloat34
            item_count TYPE i
        RETURNING
            VALUE(result) TYPE reconciliation_result
        RAISING
            zcx_ol_reconciliation.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ol_reconciliation IMPLEMENTATION.

    METHOD reconcile.

        " Validate input parameters
        IF order_id IS INITIAL.
            RAISE EXCEPTION NEW zcx_ol_reconciliation(
                reason = 'Order ID must not be empty'
            ).
        ENDIF.

        IF currency IS INITIAL.
            RAISE EXCEPTION NEW zcx_ol_reconciliation(
                reason = 'Currency must not be empty'
            ).
        ENDIF.

        IF order_amount < 0.
            RAISE EXCEPTION NEW zcx_ol_reconciliation(
                reason = 'Order amount must not be negative'
            ).
        ENDIF.

        IF paid_amount < 0.
            RAISE EXCEPTION NEW zcx_ol_reconciliation(
                reason = 'Paid amount must not be negative'
            ).
        ENDIF.

        IF item_count < 0.
            RAISE EXCEPTION NEW zcx_ol_reconciliation(
                reason = 'Item count must not be negative'
            ).
        ENDIF.

        " Calculate reconciliation result
        result = VALUE #(
            order_id = order_id
            currency = currency
            order_amount = order_amount
            paid_amount = paid_amount
            difference = order_amount - paid_amount
        ).

        IF item_count = 0 AND paid_amount = 0.
            result-status = 'NO_ITEMS'.
        ELSEIF result-difference = 0.
            result-status = 'MATCHED'.
        ELSEIF paid_amount = 0.
            result-status = 'UNPAID'.
        ELSEIF result-difference > 0.
            result-status = 'UNDERPAID'.
        ELSE.
            result-status = 'OVERPAID'.
        ENDIF.

    ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    " Retrieve aggregated order and payment data
    SELECT FROM zc_ol_order
    FIELDS OrderId, Currency, ItemCount, TotalOrderAmount, TotalPaidAmount
    ORDER BY OrderId
    INTO TABLE @DATA(orders).

  DATA results TYPE TABLE OF reconciliation_result WITH EMPTY KEY.

  " Reconcile each order
  LOOP AT orders INTO DATA(order).
      TRY.
            APPEND reconcile(
                order_id = order-OrderId
                currency     = order-Currency
                order_amount = order-TotalOrderAmount
                paid_amount  = order-TotalPaidAmount
                item_count   = order-ItemCount
            ) TO results.
           CATCH zcx_ol_reconciliation INTO DATA(error).
                out->write( |Order { order-OrderId }: { error->reason }| ).
       ENDTRY.
   ENDLOOP.

   out->write( 'Olist Payment Reconciliation' ).
   out->write( results ).
   out->write( |Reconciled orders: { lines( results ) } | ).


  ENDMETHOD.
ENDCLASS.
