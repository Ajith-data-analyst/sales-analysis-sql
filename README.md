# [Sales Performance Intelligence (SQL) 🚀📊](https://github.com/Ajith-data-analyst/sales-analysis-sql/blob/main/finally.sql)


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

# How It Works ⚙️

## Phase 1: Data Foundation
- Consolidates sales with gross price, pre-invoice terms, and post-invoice deductions using fiscal alignment.

## Phase 2: Financial Engine
- Computes gross, net, and final revenue plus deduction rates.

## Phase 3: Business Intelligence
- Adds time, segmentation, unit economics, and profitability proxies for dashboards.

# Quick Start 🏁

1. **Ensure all source tables and the fiscal-year UDF exist.**  
2. **Execute the SQL as a view or materialized table for BI consumption.**  
3. **Plug the output into your dashboard for waterfall, ASP trends, and discount analytics.**

# Data Quality & Assumptions 🛡️

- **Null-safe math** via `NULLIF` to avoid divide-by-zero.  
- **`LEFT JOINs`** preserve sales even when discounts are missing.  
- **Pricing/terms aligned by fiscal year** for accuracy.  
- **Margin assumption is 30%**; adjust to business context.

# Performance Tips ⚡️

- **Cluster or index** by `date`, `customer_code`, `product_code`.  
- **Pre-aggregate monthly/quarterly** for faster dashboards.  
- **Materialize outputs** for high-frequency BI queries.

# Extensibility 🔮

- **Add region/channel hierarchies** and currency normalization.  
- **Replace estimated margin** with actual COGS.  
- **Introduce outlier flags** for high discounts or ASP swings.

# Dashboard Ideas 📈

- **Monthly revenue waterfall** with discount overlays.  
- **ASP variance by product** with volume tiers.  
- **Net-to-gross ratio trend** split by weekday vs weekend.  
- **Customer segment contribution heatmap** across quarters.  
- **High-discount category drilldowns** for recovery actions.

# Role & Impact 💼

- **Built a transparent gross-to-net revenue pipeline** for finance and sales reconciliation.  
- **Enabled proactive pricing and discount governance** via clear KPIs and segments.  
- **Production-ready SQL** powering executive dashboards with minimal transformation.

