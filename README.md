# Sales Performance Intelligence (SQL) 🚀📊

End-to-end SQL pipeline delivering transparent revenue waterfall, discount analytics, and executive-ready KPIs for strategic planning and dashboards.

## TL;DR 🧠

Single SQL artifact that transforms raw sales, pricing, and deductions into net sales, margin proxies, and actionable segments.

Built for dashboards: revenue waterfall, discount heatmaps, time intelligence, and customer/product value tiers.

## Highlights ✨

- Revenue waterfall from gross → net with net-to-gross ratio and total deductions
- Unified discount strategy across pre- and post-invoice adjustments
- Time intelligence: calendar year/month, fiscal quarter, season, weekday vs weekend
- Smart segmentation: customer value, volume tiers, discount category
- Profit proxy modeling: estimated COGS, gross profit, and margin
- Audit-friendly joins aligned to fiscal logic

## Data Inputs 🧱

| Table | Key Fields |
|-------|------------|
| `fact_sales_monthly` | date, customer_code, product_code, sold_quantity |
| `fact_gross_price` | product_code, fiscal_year, gross_price |
| `fact_pre_invoice_deductions` | customer_code, fiscal_year, pre_invoice_discount_pct |
| `fact_post_invoice_deductions` | date, customer_code, product_code, discounts_pct, other_deductions_pct |
| `gdb0041.get_fiscal_year(date)` | fiscal-year UDF for pricing/terms alignment |

## Output Fields 📤

### Core Metrics
- `date`, `customer_code`, `product_code`, `sold_quantity`, `gross_price`

### Discounts
- `pre_invoice_discount_pct`, `discounts_pct`, `other_deductions_pct`, `post_invoice_deduction_pct`

### Waterfall
- `total_gross_price`, `pre_invoice_deduction_amount`, `net_invoice_sales`, `post_invoice_deduction_amount`, `net_sales`

### Time Dimensions
- `calendar_year`, `calendar_month`, `fiscal_quarter`, `season`, `weekday_weekend`

### Segments
- `customer_segment`, `volume_tier`, `discount_category`

### Pricing/Margins
- `average_selling_price`, `revenue_per_unit`, `net_to_gross_ratio`, `total_deductions_amount`

### Profitability
- `estimated_cost_of_goods_sold`, `estimated_gross_profit`, `estimated_gross_margin_pct`

### CLV Factor
- `estimated_customer_lifetime_value_factor`

## Metric Formulas 🧮

```sql
-- Gross amount
gross_amount = gross_price × sold_quantity

-- Net invoice sales
net_invoice_sales = gross_amount × (1 − pre_invoice_discount_pct)

-- Post-invoice deduction
post_invoice_deduction_amount = net_invoice_sales × (discounts_pct + other_deductions_pct)

-- Final net sales
final_net_sales = net_invoice_sales × (1 − (discounts_pct + other_deductions_pct))

-- Net-to-gross ratio (%)
net_to_gross_ratio = (final_net_sales / gross_amount) × 100
