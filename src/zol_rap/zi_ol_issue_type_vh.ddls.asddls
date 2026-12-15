@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Olist Issue Type Value Help'
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_OL_ISSUE_TYPE_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
    p_domain_name: 'ZD_OL_ISSUE_TYPE'
  )
{
  key cast( value_low as abap.char(10) ) as IssueType,

      text as Description
}
where language = $session.system_language
