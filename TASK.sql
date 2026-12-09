-- Task1 Revenue vs Profit Reality

SELECT 
    SUM(o.selling_price * o.quantity)
    AS total_revenue,
    SUM(p.cost_price * o.quantity) 
    AS total_cost,
    SUM((o.selling_price - p.cost_price) * o.quantity) 
    AS total_profit
FROM orders_v2 o
JOIN products_v2 p 
    ON o.product_id = p.product_id;
   
   
    ----- Task2 Category-wise Sales & Profit

    SELECT 
    p.category,
    SUM(o.selling_price * o.quantity) 
    AS total_sales,
    SUM(p.cost_price * o.quantity)
    AS total_cost,
    SUM((o.selling_price - p.cost_price) * o.quantity) 
    AS total_profit
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
GROUP BY 
    p.category
ORDER BY 
    total_profit DESC;
    
    
    ----- Task3 Loss-Making Products
    SELECT 
    p.product_id,
    p.category,
    p.brand,
    SUM((o.selling_price - p.cost_price) * o.quantity) 
    AS total_profit
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
GROUP BY 
    p.product_id,
    p.category,
    p.brand
HAVING 
    SUM((o.selling_price - p.cost_price) * o.quantity) < 0
ORDER BY 
    total_profit ASC;
    

     ----- Task 4 Discount Usage Overview

     SELECT 
    COUNT(DISTINCT order_id) 
    AS total_discounted_orders,
    SUM(discount_amount)
    AS total_discount_amount
FROM 
    discount_v2;
    
    
    ----- Task 5 Payment Method Popularity

    SELECT 
    payment_method,
    COUNT(order_id)
    AS total_orders,
    SUM(selling_price * quantity) 
    AS total_sales_value
FROM 
    orders_v2
GROUP BY 
    payment_method
ORDER BY 
    total_sales_value DESC;
    
    
    ----- TASK 6 Discount vs Profit Gap

    SELECT 
    has_discount,
    AVG(net_profit) 
    AS avg_profit_per_order
FROM (
    SELECT 
        o.order_id,
        IF(MAX(d.discount_amount) > 0, 'Discounted', 'Full Price') 
        AS has_discount,
        SUM((o.selling_price - p.cost_price) * o.quantity) - COALESCE(MAX(d.discount_amount), 0) 
        AS net_profit
    FROM orders_v2 o
    JOIN products_v2 p ON o.product_id = p.product_id
    LEFT JOIN discount_v2 d ON o.order_id = d.order_id
    GROUP BY o.order_id
) AS order_summary
GROUP BY 
    has_discount;
    
    
    ----- TASK 7 Return Impact on Revenue
    
    SELECT 
    COUNT(DISTINCT o.order_id) 
    AS total_returned_orders,
    SUM(o.selling_price * o.quantity)
    AS total_lost_revenue,
    SUM((o.selling_price - p.cost_price) * o.quantity) 
    AS total_lost_profit
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
WHERE 
    o.order_status = 'CANCELLED'; 
    
    
    -------- TASK 8 Return Reason Analysis
SELECT 
    r.return_reason,
    COUNT(DISTINCT o.order_id) 
    AS total_returns,
    SUM(o.selling_price * o.quantity) 
    AS lost_revenue
FROM 
    orders_v2 o
JOIN 
    return_v2 r ON o.order_id = r.order_id
GROUP BY 
    r.return_reason
ORDER BY 
    lost_revenue DESC;
    
    
    -------- TASK 9 Logistics Cost Burden
SELECT 
    o.order_id,
    (o.selling_price * o.quantity) 
    AS total_order_value,
    l.shipping_cost,
    COALESCE(l.reverse_shipping_cost, 0)
    AS reverse_shipping_cost,
    (l.shipping_cost + COALESCE(l.reverse_shipping_cost, 0)) 
    AS total_logistics_cost,
    ROUND(((l.shipping_cost + COALESCE(l.reverse_shipping_cost, 0)) / (o.selling_price * o.quantity)) * 100, 2) 
    AS logistics_cost_percentage
FROM 
    orders_v2 o
JOIN 
logistics_cost_v2  l ON o.order_id = l.order_id
WHERE 
    (l.shipping_cost + COALESCE(l.reverse_shipping_cost, 0)) > (o.selling_price * o.quantity * 0.20)
ORDER BY 
    logistics_cost_percentage DESC;
    
    
    -------- Task 10: Payment Fee Leakage

    SELECT 
    o.payment_method,
    SUM(o.selling_price * o.quantity) 
    AS total_revenue,
    SUM(
        CASE 
            WHEN o.payment_method = 'Credit Card' THEN (o.selling_price * o.quantity) * 0.020
            WHEN o.payment_method = 'Wallet' THEN (o.selling_price * o.quantity) * 0.015
            WHEN o.payment_method = 'UPI' THEN 0 
            WHEN o.payment_method = 'COD' THEN 0 
            ELSE (o.selling_price * o.quantity) * 0.01 
        END
    ) AS total_gateway_fee,
    (SUM((o.selling_price - p.cost_price) * o.quantity) - 
     SUM(
        CASE 
            WHEN o.payment_method = 'Credit Card' THEN (o.selling_price * o.quantity) * 0.020
            WHEN o.payment_method = 'Wallet' THEN (o.selling_price * o.quantity) * 0.015
            WHEN o.payment_method = 'UPI' THEN 0
            WHEN o.payment_method = 'COD' THEN 0
            ELSE (o.selling_price * o.quantity) * 0.01 
        END
     )) AS net_profit_after_fees
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
WHERE 
    o.order_status = 'DELIVERED'
GROUP BY 
    o.payment_method;


--    Task 11: Revenue Leakage Breakdown

SELECT 
    SUM((p.mrp - o.selling_price) * o.quantity) 
    AS total_discount_loss,
    SUM(CASE WHEN o.order_status IN ('RETURNED', 'CANCELLED')
    THEN (o.selling_price * o.quantity) ELSE 0 END)
    AS total_return_loss,
    SUM(COALESCE(l.shipping_cost, 0) + COALESCE(l.reverse_shipping_cost, 0)) 
    AS total_logistics_loss,
    SUM(CASE 
        WHEN o.payment_method = 'CARD' THEN (o.selling_price * o.quantity) * 0.01
        WHEN o.payment_method = 'WALLET' THEN (o.selling_price * o.quantity) * 0.015
        ELSE 0 
    END) AS total_payment_fee_loss
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
LEFT JOIN 
    logistics_cost_v2 l ON o.order_id = l.order_id;


--  TASK 12-Product Profit Ranking

SELECT 
    p.product_id,
    SUM((o.selling_price - p.cost_price) * o.quantity)
    AS total_net_profit
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
WHERE 
    o.order_status = 'DELIVERED'
GROUP BY 
    p.product_id
ORDER BY 
    total_net_profit Asc;
    
    
    ----- TASK 13-Category Margin Stability

SELECT 
    p.category,
    ROUND(AVG(((o.selling_price - p.cost_price) / o.selling_price) * 100), 2) 
    AS avg_profit_margin_percentage,
    ROUND(STDDEV(((o.selling_price - p.cost_price) / o.selling_price) * 100), 2) 
    AS margin_variation_score
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
WHERE 
    o.order_status = 'DELIVERED'
GROUP BY 
    p.category
ORDER BY 
    margin_variation_score DESC;
    
    
    -- TASK 14-High-Risk Customers

SELECT 
    o.customer_id,
    COUNT(o.order_id) 
    AS total_orders,
    COUNT(r.return_id) 
    AS returned_orders,
    ROUND((COUNT(r.return_id) * 100.0 / COUNT(o.order_id)), 2) 
    AS customer_return_rate
FROM 
    orders_v2 o
LEFT JOIN 
    return_v2 r ON o.order_id = r.order_id
GROUP BY 
    o.customer_id
HAVING 
    customer_return_rate > (
        SELECT (COUNT(r2.return_id) * 100.0 / COUNT(o2.order_id)) 
        FROM orders_v2 o2 
        LEFT JOIN return_v2 r2 ON o2.order_id = r2.order_id
    )
ORDER BY 
    customer_return_rate DESC;
    
    
    ----- TASK 15-Executive Profitability Summary

SELECT 
    SUM(o.selling_price * o.quantity) 
    AS total_sales,
    SUM((o.selling_price - p.cost_price) * o.quantity) 
    AS total_profit,
    SUM((p.mrp - o.selling_price) * o.quantity)
    AS total_discounts,
    SUM(CASE WHEN r.order_id IS NOT NULL THEN (o.selling_price * o.quantity) ELSE 0 END) 
    AS total_returns_loss,
    SUM(IFNULL(l.shipping_cost, 0) + IFNULL(l.reverse_shipping_cost, 0)) 
    AS total_logistics_cost,
    SUM(CASE 
        WHEN o.payment_method = 'CARD' 
        THEN (o.selling_price * o.quantity) * 0.01
        WHEN o.payment_method = 'WALLET' 
        THEN (o.selling_price * o.quantity) * 0.015
        ELSE 0 
    END) AS total_payment_fees
FROM 
    orders_v2 o
JOIN 
    products_v2 p ON o.product_id = p.product_id
LEFT JOIN 
    return_v2 r ON o.order_id = r.order_id
LEFT JOIN 
    logistics_cost_v2 l ON o.order_id = l.order_id;