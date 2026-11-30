
CLASS lcl_strict_policy DEFINITION FINAL.
    PUBLIC SECTION.
        INTERFACES zif_ol_delivery_policy.
ENDCLASS.

CLASS lcl_strict_policy IMPLEMENTATION.

    METHOD zif_ol_delivery_policy~evaluate.
        IF delivered_date IS INITIAL OR estimated_date IS INITIAL.
            status = zif_ol_delivery_policy=>unknown.
        ELSEIF delivered_date > estimated_date.
            status = zif_ol_delivery_policy=>late.
        ELSE.
            status = zif_ol_delivery_policy=>on_time.
        ENDIF.

     ENDMETHOD.
ENDCLASS.


CLASS lcl_tolerant_policy DEFINITION FINAL.
    PUBLIC SECTION.
        INTERFACES zif_ol_delivery_policy.

    PRIVATE SECTION.
        CONSTANTS tolerance_days TYPE i VALUE 2.
ENDCLASS.


CLASS lcl_tolerant_policy IMPLEMENTATION.
    METHOD zif_ol_delivery_policy~evaluate.
        IF delivered_date IS INITIAL OR estimated_date IS INITIAL.
            status = zif_ol_delivery_policy=>unknown.
        ELSEIF delivered_date - estimated_date > tolerance_days.
            status = zif_ol_delivery_policy=>late.
        ELSE.
            status = zif_ol_delivery_policy=>on_time.
        ENDIF.
     ENDMETHOD.
ENDCLASS.



