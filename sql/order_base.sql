-- sql/order_base.sql
-- One row per delivered order: delivery timings, seller, review score.
CREATE OR REPLACE TABLE order_base AS
WITH items AS (
    -- order_items has 1 row per item -> collapse to 1 row per order
    SELECT
        order_id,
        COUNT(*)                     AS n_items,
        COUNT(DISTINCT seller_id)    AS n_sellers,
        CASE WHEN COUNT(DISTINCT seller_id) = 1
             THEN MIN(seller_id) END AS seller_id,   -- NULL when the order has 2+ sellers
        SUM(price)                   AS items_value,
        SUM(freight_value)           AS freight_value,
        MAX(shipping_limit_date)     AS ship_limit_at
    FROM order_items
    GROUP BY order_id
),
reviews AS (
    -- some orders have 2+ reviews -> average them
    SELECT order_id, AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
),
base AS (
    SELECT
        o.order_id,
        o.order_purchase_timestamp       AS purchased_at,
        o.order_approved_at              AS approved_at,
        o.order_delivered_carrier_date   AS carrier_at,
        o.order_delivered_customer_date  AS delivered_at,
        o.order_estimated_delivery_date  AS estimated_at,
        i.ship_limit_at,
        c.customer_state,
        s.seller_state,
        i.seller_id,
        i.n_items,
        i.n_sellers,
        i.items_value,
        i.freight_value,
        r.review_score
    FROM orders o
    JOIN customers c    ON c.customer_id = o.customer_id
    JOIN items i        ON i.order_id    = o.order_id
    LEFT JOIN sellers s ON s.seller_id   = i.seller_id
    LEFT JOIN reviews r ON r.order_id    = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    *,
    CAST(DATE_TRUNC('month', purchased_at) AS DATE)                 AS purchase_month,
    date_diff('second', purchased_at, approved_at)  / 86400.0       AS approval_days,
    date_diff('second', approved_at,  carrier_at)   / 86400.0       AS handling_days,
    date_diff('second', carrier_at,   delivered_at) / 86400.0       AS transit_days,
    date_diff('second', purchased_at, delivered_at) / 86400.0       AS total_days,
    date_diff('day', CAST(purchased_at AS DATE), CAST(estimated_at AS DATE)) AS promised_days,
    date_diff('day', CAST(estimated_at AS DATE), CAST(delivered_at AS DATE)) AS delay_days,
    CAST(delivered_at AS DATE) > CAST(estimated_at AS DATE)         AS is_late,
    carrier_at > ship_limit_at                                      AS seller_late,
    seller_state = customer_state                                   AS same_state,
    approved_at >= purchased_at
        AND carrier_at >= approved_at
        AND delivered_at >= carrier_at                              AS valid_stages
FROM base;
