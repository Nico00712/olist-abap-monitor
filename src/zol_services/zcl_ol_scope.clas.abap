CLASS zcl_ol_scope DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ol_scope IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

  " Create an instance of the scoping API
  DATA(scope_api) = cl_aps_bc_scope_change_api=>create_instance(  ).

  " Enable the launchpad page and space templates
  scope_api->scope(
    EXPORTING
        it_object_scope = VALUE #(

            pgmid = if_aps_bc_scope_change_api=>gc_tadir_pgmid-r3tr

            scope_state = if_aps_bc_scope_change_api=>gc_scope_state-on

            " Launchpad Page Template
            ( object = if_aps_bc_scope_change_api=>gc_tadir_object-uipg
              obj_name = 'ZOL_MONITOR_PAGE'
            )

            ( object = if_aps_bc_scope_change_api=>gc_tadir_object-uist
              obj_name = 'ZOL_MONITOR_SPACE'
            )

        )

        iv_simulate = abap_false
        iv_force = abap_false

        IMPORTING
            et_object_result = DATA(results)
            et_message = DATA(messages)
  ).

  out->write( 'Olist Launchpad Scoping Results' ).
  out->write( results ).

  out->write( 'Messages' ).
  out->write( messages ).

  ENDMETHOD.
ENDCLASS.
