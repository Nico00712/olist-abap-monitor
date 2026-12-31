# Data Model

The Olist Fulfillment Monitor consists of nine business data tables and one additional application-specific table for follow-up management.

The order header serves as the central entity connection customers, order items, payments, reviews and operational follow-ups.

## Entity Relationship Diagram

```mermaid
erDiagram

    ZOL_CUST {
        string customer_id PK
        string person_id
        string zip_prefix
        string city
        string state_code
    }

    ZOL_ORD {
        string order_id PK
        string customer_id FK
        string order_status
        date purchase_date
        date delivered_date
        date estimated_date
    }

    ZOL_ITEM {
        string order_id PK,FK
        int item_no PK
        string product_id FK
        string seller_id FK
        decimal price
        decimal freight
        string currency
    }

    ZOL_PRODUCT {
        string product_id PK
        string category FK
        int weight_g
        int length_cm
        int height_cm
        int width_cm
    }

    ZOL_SELLER {
        string seller_id PK
        string zip_prefix
        string city
        string state_code
    }

    ZOL_PAY {
        string order_id PK,FK
        int payment_no PK
        string method
        int installments
        decimal paid_value
        string currency
    }

    ZOL_REV {
        string order_id PK,FK
        string review_id PK
        int score
        timestamp created_at
        timestamp answered_at
    }

    ZOL_CAT {
        string category_code PK
        string category_name_en
    }

    ZOL_GEO {
        string zip_prefix PK
        string state_code PK
        decimal latitude
        decimal longitude
        int point_count
    }

    ZOL_FOLLOWUP {
        uuid followup_uuid PK
        string order_id FK
        string issue_type
        int priority
        string status
        string description
        date due_date
    }

    ZOL_CUST ||--o{ ZOL_ORD : places
    ZOL_ORD ||--o{ ZOL_ITEM : contains
    ZOL_PRODUCT ||--o{ ZOL_ITEM : appears_in
    ZOL_SELLER ||--o{ ZOL_ITEM : sells
    ZOL_ORD ||--o{ ZOL_PAY : has
    ZOL_ORD ||--o{ ZOL_REV : receives
    ZOL_CAT o|--o{ ZOL_PRODUCT : categorizes
    ZOL_GEO o|--o{ ZOL_CUST : locates
    ZOL_GEO o|--o{ ZOL_SELLER : locates
    ZOL_ORD ||--o{ ZOL_FOLLOWUP : has
```

## Design Decisions

- Composite key support multiple items, payments and reviews per order.
- Geographic information is associated using postal prefix and state.
- Optional associations accommodate missing geographic and category data.
- Financial amounts are stored alongside their currency codes.
- Follow-ups management extends the original dataset with a transactional RAP business object.
- Item, payment and review data are aggregated separately to prevent duplicate totals. 

## Technical Notes
The diagram represents the logical data model using simplified data types and selected business fields.
Technical client fields, administrative timestamps and some RAP tables are omitted for readbility.

[Back to README](https://github.com/Nico00712/olist-abap-monitor/blob/main/README.md)


