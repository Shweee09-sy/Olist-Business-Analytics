# Table Relationships and Data Model Notes

## PostgreSQL relational database

The project report documents six foreign-key relationships validated with zero unmatched references in the validation checks:

| Child table | Child column | Parent table | Parent column |
|---|---|---|---|
| orders | customer_id | customers | customer_id |
| order_item | order_id | orders | order_id |
| order_item | product_id | products | product_id |
| order_item | seller_id | sellers | seller_id |
| payments | order_id | orders | order_id |
| reviews | order_id | orders | order_id |

### Documented primary and composite keys

| Table | Key documented in the project |
|---|---|
| customers | customer_id |
| orders | order_id |
| order_item | (order_id, order_item_id) |
| products | product_id |
| sellers | seller_id |
| payments | (order_id, payment_sequential) |
| reviews | (review_id, order_id) |
| category_translation | product_category_name |
| geolocation | No primary key; ZIP prefixes repeat |

## Power BI semantic-model relationships

The PBIP semantic model includes relationships beyond the six PostgreSQL foreign keys. These include the order-item relationships to orders/products/sellers, payment-to-order and review-to-order relationships, product-category translation, customer/order relationships, date-table relationships and geolocation ZIP-prefix relationships.

The actual relationship definitions are stored in:
`06_PowerBI/Olist_Business_Analytics.SemanticModel/definition/relationships.tmdl`

### Important modelling notes

- PostgreSQL foreign-key relationships and Power BI semantic-model relationships are not identical concepts and are documented separately.
- The Power BI model includes multiple hidden local date tables created for date columns.
- The cohort retention matrix uses a local date table in the supplied model.
- `Customer Purchase Summary` is linked to customer identity through `customer_unique_id`.
- Geolocation ZIP prefixes repeat; they should not be treated as unique row identifiers.
- Some analytical tables (including RFM and cohort outputs) have their own grain and should not be assumed to filter every other table automatically.

## Validation status

The comprehensive project report documents six PostgreSQL foreign-key checks with zero unmatched references. The source SQL script contains the corresponding unmatched-record checks and foreign-key inspection query. This document records the reported validation outcome; it does not rerun the database checks.
