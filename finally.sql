-- MISSION: Generate a comprehensive sales performance report with full financial transparency
-- and actionable business intelligence metrics for strategic analysis.

-- PHASE 1: DATA FOUNDATION - Consolidate all required data sources
WITH sales_data_joined AS (
    SELECT
        sales.date,
        sales.customer_code,
        sales.product_code,
        sales.sold_quantity,
        prices.gross_price,
        pre_discounts.pre_invoice_discount_pct,
        post_discounts.discounts_pct,
        post_discounts.other_deductions_pct
    FROM fact_sales_monthly AS sales
    -- Merge base product pricing for accurate cost basis
    LEFT JOIN fact_gross_price AS prices
        ON sales.product_code = prices.product_code
       AND gdb0041.get_fiscal_year(sales.date) = prices.fiscal_year
    -- Incorporate pre-negotiated customer discounts and terms
    LEFT JOIN fact_pre_invoice_deductions AS pre_discounts
        ON sales.customer_code = pre_discounts.customer_code
       AND gdb0041.get_fiscal_year(sales.date) = pre_discounts.fiscal_year
    -- Capture post-invoice adjustments and performance incentives
    LEFT JOIN fact_post_invoice_deductions AS post_discounts
        ON sales.customer_code = post_discounts.customer_code
       AND sales.product_code = post_discounts.product_code
       AND sales.date = post_discounts.date
),

-- PHASE 2: FINCIAL ENGINE - Calculate core financial metrics with precision
sales_calculations AS (
    SELECT
        *,
        
        -- Calculate total gross revenue before any adjustments
        (gross_price * sold_quantity) AS gross_amount,
        
        -- Aggregate all post-invoice deduction rates
        (discounts_pct + other_deductions_pct) AS total_post_invoice_deduction_rate,
        
        -- Derive net invoice amount after pre-invoice discounts
        (gross_price * sold_quantity * (1 - pre_invoice_discount_pct)) AS net_invoice_sales,
        
        -- Quantify post-invoice deduction impact
        (gross_price * sold_quantity * (1 - pre_invoice_discount_pct)) 
            * (discounts_pct + other_deductions_pct) AS post_invoice_deduction_amount,
            
        -- Calculate final net sales - the ultimate revenue recognition figure
        (gross_price * sold_quantity * (1 - pre_invoice_discount_pct)) 
            * (1 - (discounts_pct + other_deductions_pct)) AS final_net_sales
        
    FROM sales_data_joined
)

-- PHASE 3: BUSINESS INTELLIGENCE - Transform raw data into strategic insights
SELECT
    -- CORE TRANSACTION IDENTIFIERS
    date,
    customer_code,
    product_code,
    sold_quantity,
    gross_price,
    pre_invoice_discount_pct,
    discounts_pct,
    other_deductions_pct,
    
    -- REVENUE WATERFALL ANALYSIS
    gross_amount AS total_gross_price,
    (gross_amount * pre_invoice_discount_pct) AS pre_invoice_deduction_amount,
    net_invoice_sales,
    total_post_invoice_deduction_rate AS post_invoice_deduction_pct,
    post_invoice_deduction_amount,
    final_net_sales AS net_sales, -- Primary KPI: Actual revenue recognized
    
    -- ========== STRATEGIC BUSINESS METRICS ==========
    
    -- TEMPORAL ANALYSIS: Enable period-over-period comparisons
    YEAR(date) AS calendar_year,
    MONTH(date) AS calendar_month,
    QUARTER(date) AS fiscal_quarter,
    
    -- CUSTOMER VALUE SEGMENTATION: Classify transaction value tiers
    CASE
        WHEN final_net_sales > 10000 THEN 'Premium'
        WHEN final_net_sales BETWEEN 5000 AND 10000 THEN 'Gold' 
        WHEN final_net_sales BETWEEN 1000 AND 5000 THEN 'Silver'
        ELSE 'Standard'
    END AS customer_segment,
    
    -- PRODUCT PERFORMANCE: Calculate effective price realization
    ROUND(final_net_sales / NULLIF(sold_quantity, 0), 2) AS average_selling_price,
    
    -- DISCOUNT STRATEGY ANALYSIS: Monitor discounting practices
    ROUND((pre_invoice_discount_pct + total_post_invoice_deduction_rate) * 100, 2) 
        AS total_discount_percentage,
    
    CASE
        WHEN (pre_invoice_discount_pct + total_post_invoice_deduction_rate) > 0.20 
            THEN 'High Discount'
        WHEN (pre_invoice_discount_pct + total_post_invoice_deduction_rate) > 0.10 
            THEN 'Medium Discount'
        ELSE 'Low Discount'
    END AS discount_category,
    
    -- PROFITABILITY MODELING: Estimate margin contribution (30% standard margin)
    ROUND(final_net_sales * 0.70, 2) AS estimated_cost_of_goods_sold,
    ROUND(final_net_sales * 0.30, 2) AS estimated_gross_profit,
    ROUND(30.00, 2) AS estimated_gross_margin_pct,
    
    -- VOLUME STRATIFICATION: Identify bulk vs. single transactions
    CASE
        WHEN sold_quantity > 100 THEN 'High Volume'
        WHEN sold_quantity > 50 THEN 'Medium Volume' 
        ELSE 'Low Volume'
    END AS volume_tier,
    
    -- SEASONAL TREND ANALYSIS: Support seasonal business planning
    CASE
        WHEN MONTH(date) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(date) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END AS season,
    
    -- UNIT ECONOMICS: Understand per-product revenue contribution
    ROUND(final_net_sales / NULLIF(sold_quantity, 0), 2) AS revenue_per_unit,
    
    -- CUSTOMER LIFETIME VALUE: Factor for CLV modeling calculations
    ROUND(final_net_sales * 0.15, 2) AS estimated_customer_lifetime_value_factor,
    
    -- SALES CHANNEL PATTERNS: Identify weekday vs. weekend trends
    CASE
        WHEN DAYOFWEEK(date) IN (1, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS weekday_weekend,
    
    -- PRICING EFFICIENCY: Measure discount impact on revenue retention
    ROUND((final_net_sales / NULLIF(gross_amount, 0)) * 100, 2) AS net_to_gross_ratio,
    
    -- DEDUCTION SUMMARY: Total value of discounts and adjustments applied
    (gross_amount - final_net_sales) AS total_deductions_amount

FROM sales_calculations
-- OUTPUT: Ready for executive dashboards, sales performance reviews, and strategic planning