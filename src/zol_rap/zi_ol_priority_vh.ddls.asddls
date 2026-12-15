@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Olist Priority Value Help'
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_OL_PRIORITY_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
    p_domain_name: 'ZD_OL_PRIORITY'
  )
{
  key cast( value_low as abap.char(1) ) as Priority,

      text as Description
}
where language = $session.system_language
