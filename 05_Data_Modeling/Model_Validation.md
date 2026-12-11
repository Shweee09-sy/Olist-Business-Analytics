# Model Validation Record

## PostgreSQL referential-integrity checks

The supplied final project report records six foreign-key relationships and reports zero unmatched references for the validation checks.

The SQL script includes left-join checks for:
1. Orders without matching customers.
2. Order items without matching orders.
3. Order items without matching products.
4. Order items without matching sellers.
5. Payments without matching orders.
6. Reviews without matching orders.

The SQL script also queries `information_schema` to inspect foreign-key constraints.

## Reported outcome

- Six foreign-key relationships established.
- Zero unmatched references reported across the six checks.
- Geolocation was retained without a primary key because ZIP-prefix values repeat.

## Important distinction

This is a record of the validation results documented in the supplied project report. The database itself was not available as a live PostgreSQL connection during preparation of this portfolio package, so the checks were not re-executed here.

## Known analytical caveats to disclose

- The source project identifies repeated ZIP-prefix values and geolocation duplicates.
- Delivery metrics depend on valid purchase, estimated and actual delivery timestamps.
- RFM analysis covers its eligible classified customer population, not necessarily every customer in the overall dataset.
- Sales based on order-item price and payment transaction value are different measures.
- The report previously documented a one-order difference between SQL delayed-order count (6,534) and the Power BI delayed-order KPI (6,535). Retain this as a documented discrepancy unless reconciled from the final measure and filter context.
