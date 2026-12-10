@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Olist Follow-up Projection View'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_OL_FOLLOWUP provider contract transactional_query as projection on ZI_OL_FOLLOWUP // the purpose of our projection view (this case, service and transactions applications)
{
    key FollowupUuid,
    OrderId,
    IssueType,
    Priority,
    Status,
    Description,
    DueDate,
    
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    LocalLastChangedAt,
    
    /* Associations */
    _ORDER
}
