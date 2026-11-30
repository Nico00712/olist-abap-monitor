INTERFACE zif_ol_delivery_policy
  PUBLIC.

  TYPES delivery_status TYPE c LENGTH 10.

  CONSTANTS:
      on_time TYPE delivery_status VALUE 'ON_TIME',
      late    TYPE delivery_status VALUE 'LATE',
      unknown TYPE delivery_status VALUE 'UNKNOWN'.

  METHODS evaluate
    IMPORTING
        delivered_date TYPE d
        estimated_date TYPE d
    RETURNING
        VALUE(status) TYPE delivery_status.


ENDINTERFACE.
