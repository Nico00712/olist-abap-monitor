CLASS zcl_ol_followup_eml DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.

ENDCLASS.


CLASS zcl_ol_followup_eml IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " Find an open follow-up
    SELECT FROM zi_ol_followup
      FIELDS FollowupUUID
      WHERE OrderId = 'O001'
        AND Status = 'OPEN'
      ORDER BY CreatedAt DESCENDING, FollowupUUID
      INTO TABLE @DATA(followups)
      UP TO 1 ROWS.

    IF followups IS INITIAL.
      out->write( 'No open follow-up found' ).
      RETURN.
    ENDIF.

    DATA(uuid) = followups[ 1 ]-FollowupUUID.

    " Execute start processing action
    MODIFY ENTITIES OF zi_ol_followup
      ENTITY Followup
      EXECUTE startProcessing
      FROM VALUE #(
        (
          FollowupUUID = uuid
          %is_draft = if_abap_behv=>mk-off
        )
      )
      RESULT DATA(start_result)
      FAILED DATA(start_failed)
      REPORTED DATA(start_reported).

    IF start_failed IS NOT INITIAL.

      out->write( 'Start processing failed' ).
      out->write( start_failed ).
      out->write( start_reported ).

      ROLLBACK ENTITIES.
      RETURN.

    ENDIF.

    out->write( 'Start processing result:' ).
    out->write( start_result ).

    " Execute resolve action
    MODIFY ENTITIES OF zi_ol_followup
      ENTITY Followup
      EXECUTE resolveIssue
      FROM VALUE #(
        (
          FollowupUUID = uuid
          %is_draft = if_abap_behv=>mk-off
        )
      )
      RESULT DATA(resolve_result)
      FAILED DATA(resolve_failed)
      REPORTED DATA(resolve_reported).

    IF resolve_failed IS NOT INITIAL.

      out->write( 'Resolve issue failed' ).
      out->write( resolve_failed ).
      out->write( resolve_reported ).

      ROLLBACK ENTITIES.
      RETURN.

    ENDIF.

    out->write( 'Resolve issue result:' ).
    out->write( resolve_result ).

    " Save changes
    COMMIT ENTITIES RESPONSE OF zi_ol_followup
      FAILED DATA(commit_failed)
      REPORTED DATA(commit_reported).

    IF commit_failed IS NOT INITIAL.

      out->write( 'Save failed' ).
      out->write( commit_failed ).
      out->write( commit_reported ).

      ROLLBACK ENTITIES.
      RETURN.

    ENDIF.

    " Read final follow-up status
    READ ENTITIES OF zi_ol_followup
      ENTITY Followup
      ALL FIELDS
      WITH VALUE #(
        (
          FollowupUUID = uuid
          %is_draft = if_abap_behv=>mk-off
        )
      )
      RESULT DATA(final_result)
      FAILED DATA(read_failed)
      REPORTED DATA(read_reported).

    IF read_failed IS NOT INITIAL.
      out->write( read_failed ).
      out->write( read_reported ).
      RETURN.
    ENDIF.

    out->write( 'Final follow-up:' ).
    out->write( final_result ).

  ENDMETHOD.

ENDCLASS.
