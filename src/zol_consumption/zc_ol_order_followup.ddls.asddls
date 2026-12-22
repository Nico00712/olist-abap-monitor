@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Olist Related Follow-up View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZC_OL_ORDER_FOLLOWUP
  as select from ZI_OL_FOLLOWUP
{

  key FollowupUuid,

      OrderId,
      IssueType,
      Priority,
      Status,
      StatusCriticality,
      Description,
      DueDate,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt

}
