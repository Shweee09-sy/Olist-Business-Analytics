# DAX Measures Reference

**Measures extracted from the supplied Power BI semantic-model TMDL files: 27.**

The formulas below are transcribed from the supplied PBIP source. They are not recalculated or silently altered. Review the source TMDL files for the authoritative model definition.

## Customer Purchase Count

Source table file: `Calendar.tmdl`

```dax
CALCULATE(
			    DISTINCTCOUNT('public orders'[order_id]),
			    ALLEXCEPT(
			        'public customers',
			        'public customers'[customer_unique_id]
			    )
			)
```

## Customer Type

Source table file: `Calendar.tmdl`

```dax
BLANK()
```

## Delayed Orders

Source table file: `public orders.tmdl`

```dax
CALCULATE(
			    DISTINCTCOUNT('public orders'[order_id]),
			    FILTER(
			        'public orders',
			        NOT ISBLANK('public orders'[order_delivered_customer_date])
			            &&
			        NOT ISBLANK('public orders'[order_estimated_delivery_date])
			            &&
			        'public orders'[order_delivered_customer_date]
			            > 'public orders'[order_estimated_delivery_date]
			    )
			)
```

## Average Actual Delivery Days

Source table file: `public orders.tmdl`

```dax
AVERAGEX(
			    FILTER(
			        'public orders',
			        NOT ISBLANK('public orders'[order_purchase_timestamp])
			            &&
			        NOT ISBLANK('public orders'[order_delivered_customer_date])
			            &&
			        NOT ISBLANK('public orders'[order_estimated_delivery_date])
			    ),
			    DATEDIFF(
			        'public orders'[order_purchase_timestamp],
			        'public orders'[order_delivered_customer_date],
			        DAY
			    )
			)
```

## Average Estimated Delivery Days

Source table file: `public orders.tmdl`

```dax
AVERAGEX(
			    FILTER(
			        'public orders',
			        NOT ISBLANK('public orders'[order_purchase_timestamp])
			            &&
			        NOT ISBLANK('public orders'[order_delivered_customer_date])
			            &&
			        NOT ISBLANK('public orders'[order_estimated_delivery_date])
			    ),
			    DATEDIFF(
			        'public orders'[order_purchase_timestamp],
			        'public orders'[order_estimated_delivery_date],
			        DAY
			    )
			)
```

## Total Payment Orders

Source table file: `public payments.tmdl`

```dax
DISTINCTCOUNT('public payments'[order_id])
```

## Average Payment per Order

Source table file: `public payments.tmdl`

```dax
DIVIDE(
			    SUM('public payments'[payment_value]),
			    DISTINCTCOUNT('public payments'[order_id]),
			    0
			)
```

## Average Instalments

Source table file: `public payments.tmdl`

```dax
AVERAGE('public payments'[payment_installments])
```

## Payment Value Contribution %

Source table file: `public payments.tmdl`

```dax
DIVIDE(
			    SUM('public payments'[payment_value]),
			    CALCULATE(
			        SUM('public payments'[payment_value]),
			        REMOVEFILTERS('public payments'[payment_type])
			    ),
			    0
			)
```

## Total Payment Records

Source table file: `public payments.tmdl`

```dax
COUNTROWS('public payments')
```

## Total Reviews

Source table file: `public reviews.tmdl`

```dax
DISTINCTCOUNT('public reviews'[review_id])
```

## Positive Review Rate

Source table file: `public reviews.tmdl`

```dax
DIVIDE(
			    CALCULATE(
			        DISTINCTCOUNT('public reviews'[order_id]),
			        'public reviews'[review_score] >= 4
			    ),
			    DISTINCTCOUNT('public reviews'[order_id]),
			    0
			)
```

## Low Rating Reviews

Source table file: `public reviews.tmdl`

```dax
CALCULATE(
			    DISTINCTCOUNT('public reviews'[review_id]),
			    'public reviews'[review_score] <= 2
			)
```

## Low Rating % by Category

Source table file: `public reviews.tmdl`

```dax
DIVIDE(
			    [Low Rating Reviews by Category],
			    CALCULATE(
			        DISTINCTCOUNT('public reviews'[review_id]),
			        TREATAS(
			            CALCULATETABLE(
			                VALUES('public order_item'[order_id])
			            ),
			            'public reviews'[order_id]
			        )
			    ),
			    0
			)
```

## Low Rating Reviews by Category

Source table file: `public reviews.tmdl`

```dax
VAR CategoryOrders =
			    CALCULATETABLE(
			        VALUES('public order_item'[order_id])
			    )
			RETURN
			    CALCULATE(
			        DISTINCTCOUNT('public reviews'[review_id]),
			        'public reviews'[review_score] <= 2,
			        TREATAS(
			            CategoryOrders,
			            'public reviews'[order_id]
			        )
			    )
```

## Total Product Sales

Source table file: `_Measures.tmdl`

```dax
ROUND(SUM('public order_item'[price]),2)
```

## Total Orders

Source table file: `_Measures.tmdl`

```dax
DISTINCTCOUNT('public orders'[order_id])
```

## Unique Customers

Source table file: `_Measures.tmdl`

```dax
DISTINCTCOUNT('public customers'[customer_unique_id])
```

## Average Order Value

Source table file: `_Measures.tmdl`

```dax
DIVIDE(
			    [Total Product Sales],
			    [Total Orders],
			    0
			)
```

## Avg. Review Score

Source table file: `_Measures.tmdl`

```dax
AVERAGE('public reviews'[review_score])
```

## Repeat Customer Rate

Source table file: `_Measures.tmdl`

```dax
VAR CustomerOrders =
			    ADDCOLUMNS(
			        VALUES('public customers'[customer_unique_id]),
			        "OrderCount",
			            CALCULATE(
			                DISTINCTCOUNT('public orders'[order_id])
			            )
			    )
			VAR RepeatCustomers =
			    COUNTROWS(
			        FILTER(CustomerOrders, [OrderCount] > 1)
			    )
			VAR TotalCustomers =
			    COUNTROWS(CustomerOrders)
			RETURN
			    DIVIDE(RepeatCustomers, TotalCustomers, 0)
```

## Average Orders per Customer

Source table file: `_Measures.tmdl`

```dax
DIVIDE(
			    [Total Orders],
			    [Unique Customers],
			    0
			)
```

## Delivered by Estimated Date Rate

Source table file: `_Measures.tmdl`

```dax
VAR EligibleDeliveredOrders =
			    CALCULATE(
			        DISTINCTCOUNT('public orders'[order_id]),
			        'public orders'[order_status] = "delivered",
			        FILTER(
			            'public orders',
			            NOT ISBLANK('public orders'[order_delivered_customer_date])
			                && NOT ISBLANK('public orders'[order_estimated_delivery_date])
			        )
			    )
			
			VAR OnTimeOrders =
			    CALCULATE(
			        DISTINCTCOUNT('public orders'[order_id]),
			        'public orders'[order_status] = "delivered",
			        FILTER(
			            'public orders',
			            NOT ISBLANK('public orders'[order_delivered_customer_date])
			                && NOT ISBLANK('public orders'[order_estimated_delivery_date])
			                && 'public orders'[order_delivered_customer_date]
			                    <= 'public orders'[order_estimated_delivery_date]
			        )
			    )
			
			RETURN
			    DIVIDE(OnTimeOrders, EligibleDeliveredOrders, 0)
```

## Average Delivery Time

Source table file: `_Measures.tmdl`

```dax
CALCULATE(
			    AVERAGEX(
			        FILTER(
			            'public orders',
			            NOT ISBLANK('public orders'[order_delivered_customer_date])
			                && NOT ISBLANK('public orders'[order_purchase_timestamp])
			        ),
			        DATEDIFF(
			            'public orders'[order_purchase_timestamp],
			            'public orders'[order_delivered_customer_date],
			            DAY
			        )
			    ),
			    'public orders'[order_status] = "delivered"
			)
```

## Low Rating Rate

Source table file: `_Measures.tmdl`

```dax
DIVIDE(
			    CALCULATE(
			        DISTINCTCOUNT('public reviews'[order_id]),
			        'public reviews'[review_score] <= 2
			    ),
			    DISTINCTCOUNT('public reviews'[order_id]),
			    0
			)
```

## Previous Month Sales

Source table file: `_Measures.tmdl`

```dax
CALCULATE(
			    [Total Product Sales],
			    DATEADD('Calendar'[Date], -1, MONTH)
			)
```

## MoM Sales Growth %

Source table file: `_Measures.tmdl`

```dax
VAR CurrentSales = [Total Product Sales]
			VAR PreviousSales = [Previous Month Sales]
			RETURN
			    IF(
			        ISBLANK(PreviousSales),
			        BLANK(),
			        DIVIDE(
			            CurrentSales - PreviousSales,
			            PreviousSales
			        )
			    )
```
