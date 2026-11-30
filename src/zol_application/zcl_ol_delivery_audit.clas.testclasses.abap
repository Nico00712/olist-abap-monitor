CLASS ltc_delivery_policy DEFINITION FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    DATA strict_policy TYPE REF TO zif_ol_delivery_policy.
    DATA tolerant_policy TYPE REF TO zif_ol_delivery_policy.

    METHODS setup.

    METHODS early_delivery FOR TESTING.
    METHODS exact_delivery FOR TESTING.
    METHODS one_day_late FOR TESTING.
    METHODS two_days_late FOR TESTING.
    METHODS three_days_late FOR TESTING.
    METHODS missing_delivery_date FOR TESTING.
    METHODS missing_estimated_date FOR TESTING.

ENDCLASS.


CLASS ltc_delivery_policy IMPLEMENTATION.

  METHOD setup.

    strict_policy = NEW lcl_strict_policy( ).
    tolerant_policy = NEW lcl_tolerant_policy( ).

  ENDMETHOD.


  METHOD early_delivery.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '20180304'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>on_time
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '20180304'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>on_time
    ).

  ENDMETHOD.


  METHOD exact_delivery.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '20180305'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>on_time
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '20180305'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>on_time
    ).

  ENDMETHOD.


  METHOD one_day_late.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '20180306'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>late
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '20180306'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>on_time
    ).

  ENDMETHOD.


  METHOD two_days_late.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '20180307'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>late
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '20180307'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>on_time
    ).

  ENDMETHOD.


  METHOD three_days_late.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '20180308'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>late
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '20180308'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>late
    ).

  ENDMETHOD.


  METHOD missing_delivery_date.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '00000000'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>unknown
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '00000000'
        estimated_date = '20180305'
      )
      exp = zif_ol_delivery_policy=>unknown
    ).

  ENDMETHOD.


  METHOD missing_estimated_date.

    cl_abap_unit_assert=>assert_equals(
      act = strict_policy->evaluate(
        delivered_date = '20180305'
        estimated_date = '00000000'
      )
      exp = zif_ol_delivery_policy=>unknown
    ).

    cl_abap_unit_assert=>assert_equals(
      act = tolerant_policy->evaluate(
        delivered_date = '20180305'
        estimated_date = '00000000'
      )
      exp = zif_ol_delivery_policy=>unknown
    ).

  ENDMETHOD.

ENDCLASS.
