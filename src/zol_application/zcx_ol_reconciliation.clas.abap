CLASS zcx_ol_reconciliation DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    DATA reason TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING
        reason TYPE string
        previous TYPE REF TO cx_root OPTIONAL.


ENDCLASS.



CLASS zcx_ol_reconciliation IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    me->reason = reason.


  ENDMETHOD.
ENDCLASS.
