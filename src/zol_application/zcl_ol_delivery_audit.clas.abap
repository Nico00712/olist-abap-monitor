CLASS zcl_ol_delivery_audit DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES: BEGIN OF audit_result,
           order_id TYPE zde_ol_id,
           delivered_date TYPE d,
           estimated_date TYPE d,
           strict_status TYPE zif_ol_delivery_policy=>delivery_status,
           tolerant_status TYPE zif_ol_delivery_policy=>delivery_status,
    END OF audit_result.

ENDCLASS.



CLASS zcl_ol_delivery_audit IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    " Retrieve order Data from CDS View
    SELECT FROM ZI_OL_ORDER
    FIELDS OrderId, DeliveredDate, EstimatedDate
    ORDER BY OrderId
    INTO TABLE @DATA(orders).

    " Create policy references and instantiate local classes
    DATA strict_policy TYPE REF TO zif_ol_delivery_policy.
    DATA tolerant_policy TYPE REF TO zif_ol_delivery_policy.
    strict_policy = NEW lcl_strict_policy(  ).
    tolerant_policy = NEW lcl_tolerant_policy(  ).

    " Create result Table
    DATA results TYPE TABLE of audit_result WITH EMPTY KEY.

    " Evaluate each order
    LOOP AT orders INTO DATA(order).
        APPEND VALUE #(
            order_id = order-OrderId
            delivered_date = order-DeliveredDate
            estimated_date = order-EstimatedDate

            strict_status = strict_policy->evaluate(
                delivered_date = order-DeliveredDate
                estimated_date = order-EstimatedDate
                )
            tolerant_status = tolerant_policy->evaluate(
                delivered_date = order-DeliveredDate
                estimated_date = order-EstimatedDate
                )

            ) TO results.
    ENDLOOP.

    out->write( '--- Delivery Audit ---' ).
    out->write( results ).
    out->write( |Evaluated orders: { lines( results ) }| ).

  ENDMETHOD.
ENDCLASS.
