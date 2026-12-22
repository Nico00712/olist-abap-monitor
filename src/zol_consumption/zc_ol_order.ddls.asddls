@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Olist Order Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZC_OL_ORDER as select from ZI_OL_ORDER as O
    left outer join ZI_OL_ITEM_TOTAL as I on O.OrderId = I.OrderId and I.Currency = 'BRL'
    left outer join ZI_OL_PAY_TOTAL as P on O.OrderId = P.OrderId and P.Currency = 'BRL'
    left outer join ZI_OL_REV_TOTAL as R on O.OrderId = R.OrderId
    association [0..*] to ZC_OL_ITEM as _OrderItems on $projection.OrderId = _OrderItems.OrderId
    association [0..*] to ZC_OL_ORDER_FOLLOWUP as _Followups on $projection.OrderId = _Followups.OrderId
    
{
    @Search.defaultSearchElement: true
    @EndUserText.label: 'Order ID'
    key O.OrderId,
    
    // Customer Information
    @Search.defaultSearchElement: true
    @EndUserText.label: 'Customer ID'
    O.CustomerId,
    
    @Search.defaultSearchElement: true
    @EndUserText.label: 'Customer City'
    O._CUSTOMER.City as CustomerCity,
    O._CUSTOMER.StateCode as CustomerState,
    
    // Order and delivery information
    O.OrderStatus,
    O.PurchaseDate,
    O.DeliveredDate,
    O.EstimatedDate,
    O.DeliveryStatus,
    O.DeliveryDelayDays,
    
    cast(
        case O.DeliveryStatus
            when 'LATE' then 1
            when 'ON_TIME' then 3
            else 0
        end as abap.int4
    ) as DeliveryCriticality,
    
    
    // Currency
    cast( 'BRL' as abap.cuky ) as Currency,
    
    // Order item information
    coalesce( I.ItemCount, 0 ) as ItemCount,

    @Semantics.amount.currencyCode: 'Currency'
    I.TotalPrice as TotalPrice,

    @Semantics.amount.currencyCode: 'Currency'
    I.TotalFreight as TotalFreight,

    @Semantics.amount.currencyCode: 'Currency'
    I.TotalOrderAmount as TotalOrderAmount,

    // Payment Information
    coalesce( P.PaymentCount, 0 ) as PaymentCount,
    
    
    @Semantics.amount.currencyCode: 'Currency'
    curr_to_decfloat_amount(
        P.TotalPaidAmount
    ) as TotalPaidAmount,
   
      // Payment Reconciliation

    @Semantics.amount.currencyCode: 'Currency'
    coalesce(
        get_numeric_value( I.TotalOrderAmount ),
        abap.decfloat34'0'
        )-coalesce(
            get_numeric_value( P.TotalPaidAmount ),
            abap.decfloat34'0'
        ) as PaymentDifference,

        case
            when $projection.ItemCount = 0 and coalesce(
                get_numeric_value( P.TotalPaidAmount ),
                abap.decfloat34'0' ) = 0
            then 'NO-ITEMS'

            when $projection.PaymentDifference = 0
            then 'MATCHED'

            when coalesce(
            get_numeric_value( P.TotalPaidAmount ),
            abap.decfloat34'0' ) = 0
            then 'UNPAID'

            when $projection.PaymentDifference > 0
            then 'UNDERPAID'

            else 'OVERPAID'

        end as PaymentStatus,

        cast(
            case $projection.PaymentStatus
            when 'MATCHED'   then 3
            when 'UNPAID'    then 1
            when 'UNDERPAID' then 1
            when 'OVERPAID'  then 2
            else 0
            end as abap.int4
        ) as PaymentCriticality,   
  
    
    // Review Information
    coalesce( R.ReviewCount, 0 ) as ReviewCount,
    coalesce( R.AverageScore, 0 ) as AverageScore,
    coalesce( R.ValidReviewCount, 0 ) as ValidReviewCount,
    coalesce( R.PositiveReviewCount, 0 ) as PositiveReviewCount,
    coalesce( R.NeutralReviewCount, 0 ) as NeutralReviewCount,
    coalesce( R.NegativeReviewCount, 0 ) as NegativeReviewCount,    

    // Existing Associations
    O._CUSTOMER,
    O._ITEMS,
    O._PAYMENTS,
    O._REVIEWS,
    _OrderItems,
    _Followups
}
