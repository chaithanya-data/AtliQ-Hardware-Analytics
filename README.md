# AtliQ Hardware Analytics (SQL)

SQL analysis of sales, customers, products, markets and forecast accuracy for AtliQ Hardware, a  fictional computer hardware company.

## Problem Statement

AtliQ’s leaders need to make quick, well-informed decisions, but the data is not yet giving them clear answers. The company needs a clearer view of market trends, customer buying behaviour and operational performance.

## Business Model

| Channel | Examples |
|---|---|
| Retailer | Croma, Amazon |
| Direct | AtliQ e Store, AtliQ Exclusive |
| Distributor | Neptune |

Platforms include brick and mortar stores (Croma, Best Buy) and e-commerce (Amazon, Flipkart).

## Dataset

Database: `gdb0041`

| Type | Tables |
|---|---|
| Dimension | `dim_customer`, `dim_product` |
| Fact | `fact_sales_monthly`, `fact_forecast_monthly`, `fact_gross_price`, `fact_manufacturing_cost`, `fact_freight_cost`, `fact_pre_invoice_deductions`, `fact_post_invoice_deductions` |

The forecast accuracy report also uses `fact_act_est`, which holds actual and forecast quantities together.

## What I Built

**User-defined functions**
- `get_fiscal_year` and `get_fiscal_quarter`, to work with AtliQ’s fiscal calendar

**Views**
- `preinv_discount`
- `post_invoice_discount`
- `gross_sales`
- `net_sales`

**Stored procedures**
- Monthly Gross Sales Report 
- Top N markets, Top N customers and Top N Products by net_sales

**Window functions**
- `OVER()` for net sales % share by customer and by region
- `DENSE_RANK()` for the top 2 markets in each region by gross sales

## Reports

1. Product-wise sales report for Croma India (FY2021)
2. Gross monthly sales report for Croma
3. Annual gross sales for Croma India
4. Top 5 markets, products and customers by net sales (FY2021)
5. Net sales % share by customer and by region (FY2021)
6. Top 2 markets in each region by gross sales (FY2021)
7. Forecast accuracy report by customer (FY2021)

## Sample Queries

### Annual gross sales for Croma India

```sql
SELECT
    get_fiscal_year(s.date) AS fiscal_year,
    SUM(ROUND(s.sold_quantity * g.gross_price, 2)) AS yearly_sales
FROM fact_sales_monthly s
JOIN fact_gross_price g
    ON g.fiscal_year = get_fiscal_year(s.date)
    AND g.product_code = s.product_code
WHERE customer_code = 90002002
GROUP BY get_fiscal_year(s.date)
ORDER BY fiscal_year;
```

### Top 2 markets in each region by gross sales

```sql
WITH cte1 AS (
    SELECT
        c.market,
        c.region,
        ROUND(SUM(g.gross_price_total) / 1000000, 2) AS gross_sales_mln
    FROM gross_sales g
    JOIN dim_customer c
        ON g.customer_code = c.customer_code
    WHERE g.fiscal_year = 2021
    GROUP BY c.region, c.market
),
cte2 AS (
    SELECT *,
        DENSE_RANK() OVER (PARTITION BY region ORDER BY gross_sales_mln DESC) AS rnk
    FROM cte1
)
SELECT * FROM cte2 WHERE rnk <= 2;
```

### Forecast accuracy report

```sql
WITH forecast_err_table AS (
    SELECT
        s.customer_code AS customer_code,
        c.customer AS customer_name,
        c.market AS market,
        SUM(s.sold_quantity) AS total_sold_quantity,
        SUM(s.forecast_quantity) AS total_forecast_quantity,
        SUM(s.forecast_quantity - s.sold_quantity) AS net_error,
        ROUND(SUM(s.forecast_quantity - s.sold_quantity) * 100 / SUM(s.forecast_quantity), 1) AS net_error_pct,
        SUM(ABS(s.forecast_quantity - s.sold_quantity)) AS abs_error,
        ROUND(SUM(ABS(s.forecast_quantity - s.sold_quantity)) * 100 / SUM(s.forecast_quantity), 2) AS abs_error_pct
    FROM fact_act_est s
    JOIN dim_customer c
        ON s.customer_code = c.customer_code
    WHERE s.fiscal_year = 2021
    GROUP BY customer_code
)
SELECT *,
    IF(abs_error_pct > 100, 0, 100.0 - abs_error_pct) AS forecast_accuracy
FROM forecast_err_table
ORDER BY forecast_accuracy DESC;
```

## Results (FY2021, net sales in millions)

| Rank | Market | Product | Customer |
|---|---|---|---|
| 1 | India (210.67) | AQ BZ Allin1 (33.75) | Amazon (109.03) |
| 2 | USA (132.05) | AQ Qwerty (27.84) | Atliq Exclusive (79.92) |
| 3 | South Korea (64.01) | AQ Trigger (26.95) | Atliq e Store (70.31) |
| 4 | Canada (45.89) | AQ Gen Y (23.58) | Sage (27.07) |
| 5 | United Kingdom (44.73) | AQ Maxima (22.32) | Flipkart (25.25) |

## Skills Used

SQL (MySQL), joins, CTEs, user-defined functions, views, stored procedures, window functions

## Author

Chaithanya Nalla
