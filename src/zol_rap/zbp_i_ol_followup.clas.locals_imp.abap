
Class lhc_followup DEFINITION
    INHERITING FROM cl_abap_behavior_handler.

    PRIVATE SECTION.

        METHODS checkOrder FOR VALIDATE ON SAVE IMPORTING keys FOR Followup~checkOrder.

        METHODS checkIssueType FOR VALIDATE ON SAVE IMPORTING keys FOR Followup~checkIssueType.

        METHODS setInitialStatus FOR DETERMINE ON MODIFY IMPORTING keys FOR Followup~setInitialStatus.

        METHODS startProcessing FOR MODIFY IMPORTING keys FOR ACTION Followup~startProcessing RESULT result.

        METHODS resolveIssue FOR MODIFY IMPORTING keys FOR ACTION Followup~resolveIssue RESULT result.

        METHODS cancelIssue FOR MODIFY IMPORTING keys FOR ACTION Followup~cancelIssue RESULT result.

        METHODS get_instance_features FOR INSTANCE FEATURES IMPORTING keys REQUEST requested_features FOR Followup RESULT result.

ENDCLASS.

CLASS lhc_followup IMPLEMENTATION.

    METHOD checkOrder.

        " Read follow-ups from the buffer
        READ ENTITIES OF zi_ol_followup IN LOCAL MODE
        ENTITY Followup
        FIELDS ( OrderId )
        WITH CORRESPONDING #( keys )
        RESULT DATA(followups).

        " Retrieve existing order IDs
        SELECT From zi_ol_order WITH PRIVILEGED ACCESS
            FIELDS OrderId
            INTO TABLE @DATA(orders).

        LOOP AT followups INTO DATA(followup).
            IF NOT line_exists(
                    orders[ OrderId = followup-OrderId ]
                ).

                " Reject invalid follow-up
                APPEND VALUE #( %tky = followup-%tky ) TO failed-followup.

                " Report validation error
                APPEND VALUE #( %tky = followup-%tky
                                %msg = new_message_with_text(
                                    severity = if_abap_behv_message=>severity-error
                                    text = |Order { followup-OrderId } does not exist|
                                )

                                %element-OrderId = if_abap_behv=>mk-on

                ) TO reported-followup.

            ENDIF.
       ENDLOOP.
    ENDMETHOD.

    METHOD checkIssueType.
        READ ENTITIES OF zi_ol_followup IN LOCAL MODE
            ENTITY Followup
            FIELDS ( IssueType )
            WITH CORRESPONDING #( keys )
            RESULT DATA(followups).

        LOOP AT followups INTO DATA(followup).
            IF followup-IssueType <> 'DELIVERY' AND followup-IssueType <> 'PAYMENT' AND followup-IssueType <> 'QUALITY' AND followup-IssueType <> 'OTHER'.

                " Reject invalid follow-up
                APPEND VALUE #(
                    %tky = followup-%tky
                ) TO failed-followup.

                " Report validation error
                APPEND VALUE #(
                    %tky = followup-%tky

                    %msg = new_message_with_text(
                        severity = if_abap_behv_message=>severity-error
                        text = 'Invalid issue type'
                    )

                %element-IssueType = if_abap_behv=>mk-on
                ) TO reported-followup.

            ENDIF.
        ENDLOOP.


    ENDMETHOD.


    METHOD setinitialstatus.

        " Set initial Status for new follow-ups
        MODIFY ENTITIES OF zi_ol_followup IN LOCAL MODE
            ENTITY Followup
            UPDATE FIELDS ( Status )
            WITH VALUE #(
                FOR key IN keys (
                    %tky = key-%tky
                    Status = 'OPEN'
                )
            )
        REPORTED DATA(messages).

        reported = CORRESPONDING #( DEEP messages ).

    ENDMETHOD.

    METHOD startProcessing.

        " Read current follow-up status
        READ ENTITIES OF zi_ol_followup IN LOCAL MODE
            ENTITY FOLLOWUP
            FIELDS ( STATUS ) WITH CORRESPONDING #( keys )
            RESULT DATA(followups)
            FAILED failed.

       " As per usual, validate the status

       LOOP AT followups INTO DATA(followup).
            IF followup-Status <> 'OPEN'.

            APPEND VALUE #(
                %tky = followup-%tky
                ) TO failed-followup.

            APPEND VALUE #(
                    %tky = followup-%tky
                    %msg = new_message_with_text(
                    severity = if_abap_behv_message=>severity-error
                    text = 'Only open follow-ups can be started'
                    )

                %element-Status = if_abap_behv=>mk-on
           ) TO reported-followup.
           ENDIF.

       ENDLOOP.

       " Now update the valid follow-ups
       MODIFY ENTITIES OF zi_ol_followup IN LOCAL MODE
            ENTITY Followup
            UPDATE FIELDS ( Status ) WITH VALUE #(
             FOR followup_to_update IN followups
             WHERE ( Status = 'OPEN' )
             (
                %tky = followup_to_update-%tky
                Status = 'IN_PROCESS'
             )
           )

          FAILED DATA(update_failed)
          REPORTED DATA(messages).

          APPEND LINES OF update_failed-followup TO failed-followup.

          APPEND LINES OF messages-followup TO reported-followup.

          " Read updated follow-ups
          READ ENTITIES OF zi_ol_followup IN LOCAL MODE
            ENTITY Followup
            ALL FIELDS
            WITH CORRESPONDING #( followups )
            RESULT DATA(updated_followups).

          " Return successful action results
          result = VALUE #(
            FOR updated_followup IN updated_followups
            WHERE ( Status = 'IN_PROCESS' )
            (
              %tky   = updated_followup-%tky
              %param = updated_followup
            )
          ).

          " Exclude failed action instances
          LOOP AT failed-followup INTO DATA(failed_followup).
            DELETE result WHERE %tky = failed_followup-%tky.
          ENDLOOP.
   ENDMETHOD.


    METHOD resolveIssue.

        " Always read the current follow-up status
        READ ENTITIES OF zi_ol_followup IN LOCAL MODE
            ENTITY Followup
            FIELDS ( STATUS ) WITH CORRESPONDING #( keys )
            RESULT DATA(followups)
            FAILED failed.

        " Validate current status (this time, IN_PROCESS)
          LOOP AT followups INTO DATA(followup).

            IF followup-Status <> 'IN_PROCESS'.

              APPEND VALUE #(
                %tky = followup-%tky
              ) TO failed-followup.

              APPEND VALUE #(
                %tky = followup-%tky
                %msg = new_message_with_text(
                  severity = if_abap_behv_message=>severity-error
                  text = 'Only follow-ups in process can be resolved'
                )

                %element-Status = if_abap_behv=>mk-on

              ) TO reported-followup.

            ENDIF.

           " Update valid follow-ups
           MODIFY ENTITIES OF zi_ol_followup IN LOCAL MODE
                ENTITY Followup
                UPDATE FIELDS ( Status )
                WITH VALUE #(
                  FOR followup_to_update IN followups
                  WHERE ( Status = 'IN_PROCESS' )
                  (
                    %tky   = followup_to_update-%tky
                    Status = 'RESOLVED'
                  )
                )
                FAILED DATA(update_failed)
                REPORTED DATA(messages).

              APPEND LINES OF update_failed-followup
                TO failed-followup.

              APPEND LINES OF messages-followup
                TO reported-followup.

              " Read updated follow-ups
              READ ENTITIES OF zi_ol_followup IN LOCAL MODE
                ENTITY Followup
                ALL FIELDS
                WITH CORRESPONDING #( followups )
                RESULT DATA(updated_followups).

              " Return successful action results
              result = VALUE #(
                FOR updated_followup IN updated_followups
                WHERE ( Status = 'RESOLVED' )
                (
                  %tky   = updated_followup-%tky
                  %param = updated_followup
                )
              ).

              " Exclude failed action instances
              LOOP AT failed-followup INTO DATA(failed_followup).
                DELETE result WHERE %tky = failed_followup-%tky.
              ENDLOOP.

        ENDLOOP.
    ENDMETHOD.

    METHOD cancelIssue.

      READ ENTITIES OF zi_ol_followup IN LOCAL MODE
        ENTITY Followup
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
        RESULT DATA(followups)
        FAILED failed.

      LOOP AT followups INTO DATA(followup).

        IF followup-Status <> 'IN_PROCESS'.

          APPEND VALUE #(
            %tky = followup-%tky
          ) TO failed-followup.

          APPEND VALUE #(
            %tky = followup-%tky

            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = 'Only follow-ups in process can be cancelled'
            )

            %element-Status = if_abap_behv=>mk-on

          ) TO reported-followup.

        ENDIF.

      ENDLOOP.

      MODIFY ENTITIES OF zi_ol_followup IN LOCAL MODE
        ENTITY Followup
        UPDATE FIELDS ( Status )
        WITH VALUE #(
          FOR followup_to_update IN followups
          WHERE ( Status = 'IN_PROCESS' )
          (
            %tky   = followup_to_update-%tky
            Status = 'CANCELLED'
          )
        )
        FAILED DATA(update_failed)
        REPORTED DATA(messages).

      APPEND LINES OF update_failed-followup
        TO failed-followup.

      APPEND LINES OF messages-followup
        TO reported-followup.

      READ ENTITIES OF zi_ol_followup IN LOCAL MODE
        ENTITY Followup
        ALL FIELDS
        WITH CORRESPONDING #( followups )
        RESULT DATA(updated_followups).

      result = VALUE #(
        FOR updated_followup IN updated_followups
        WHERE ( Status = 'CANCELLED' )
        (
          %tky   = updated_followup-%tky
          %param = updated_followup
        )
      ).

      LOOP AT failed-followup INTO DATA(failed_followup).
        DELETE result WHERE %tky = failed_followup-%tky.
      ENDLOOP.

    ENDMETHOD.


    METHOD get_instance_features.

    " Read current follow-up status
    READ ENTITIES OF zi_ol_followup IN LOCAL MODE
    ENTITY Followup
    FIELDS ( Status )
    WITH CORRESPONDING #( keys )
    RESULT DATA(followups)
    FAILED failed.

    " Determine available actions
    result = VALUE #(
    FOR followup IN followups
    (
      %tky = followup-%tky

      %action-startProcessing = COND #(
        WHEN followup-Status = 'OPEN'
        THEN if_abap_behv=>fc-o-enabled
        ELSE if_abap_behv=>fc-o-disabled
      )

      %action-resolveIssue = COND #(
        WHEN followup-Status = 'IN_PROCESS'
        THEN if_abap_behv=>fc-o-enabled
        ELSE if_abap_behv=>fc-o-disabled
      )

      %action-cancelIssue = COND #(
        WHEN followup-Status = 'IN_PROCESS'
        THEN if_abap_behv=>fc-o-enabled
        ELSE if_abap_behv=>fc-o-disabled
      )
    )
  ).

ENDMETHOD.


ENDCLASS.
