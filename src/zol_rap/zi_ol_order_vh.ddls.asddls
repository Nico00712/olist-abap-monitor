@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Search.searchable: true

define view entity ZI_OL_ORDER_VH as select from ZI_OL_ORDER
{
    @Search.defaultSearchElement: true
    @EndUserText.label: 'Order ID'
    key OrderId,

    @EndUserText.label: 'Customer ID'
    CustomerId,

    OrderStatus,
    PurchaseDate,
    DeliveryStatus,
    DeliveryDelayDays
}
