@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Olist Follow-up Interface View'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_OL_FOLLOWUP as select from zol_followup
association [1..1] to ZI_OL_ORDER as _ORDER on $projection.OrderId = _ORDER.OrderId
{
    key followup_uuid as FollowupUuid,
    order_id as OrderId,
    issue_type as IssueType,
    priority as Priority,
    status as Status,
    
    cast(
        case status
            when 'CANCELLED' then 1
            when 'IN_PROCESS' then 2
            when 'RESOLVED' then 3
            else 0
            end as abap.int4
         ) as StatusCriticality,
    
    description as Description,
    due_date as DueDate,
    
    @Semantics.user.createdBy: true    
    created_by as CreatedBy,
    
    @Semantics.systemDateTime.createdAt: true    
    created_at as CreatedAt,
    
    @Semantics.user.lastChangedBy: true
    last_changed_by as LastChangedBy,
    
    @Semantics.systemDateTime.lastChangedAt: true    
    last_changed_at as LastChangedAt,
    
    @Semantics.systemDateTime.localInstanceLastChangedAt: true    
    local_last_changed_at as LocalLastChangedAt,
    
    _ORDER
}
