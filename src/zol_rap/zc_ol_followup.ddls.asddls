@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Olist Follow-up Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_OL_FOLLOWUP provider contract transactional_query as projection on ZI_OL_FOLLOWUP // the purpose of our projection view (this case, service and transactions applications)
{
    key FollowupUuid,

    @Consumption.valueHelpDefinition: [{
      entity: {
        name: 'ZI_OL_ORDER_VH',
        element: 'OrderId'
      }
    }]
    OrderId,
      
    @Consumption.valueHelpDefinition: [{
      entity: {
        name: 'ZI_OL_ISSUE_TYPE_VH',
        element: 'IssueType'
      }
    }]
    IssueType,

    @Consumption.valueHelpDefinition: [{
      entity: {
        name: 'ZI_OL_PRIORITY_VH',
        element: 'Priority'
      }
    }]    
    Priority,
    Status,
    StatusCriticality,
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
