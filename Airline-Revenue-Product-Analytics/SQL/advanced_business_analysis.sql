/* =====================================================
   ADVANCED BUSINESS ANALYSIS
   ===================================================== */


/* 1. Revenue vs Delay by Airport */

SELECT
    ar.destination_airport,
    ar.airport_city,
    ROUND(SUM(ar.total_revenue), 2) AS total_revenue,
    ROUND(AVG(fo.arrival_delay), 2) AS avg_arrival_delay,
    ROUND(AVG(fo.departure_delay), 2) AS avg_departure_delay,
    COUNT(fo.flight_number) AS total_flights
FROM airport_revenue ar
LEFT JOIN flight_operations fo
    ON ar.destination_airport = fo.destination_airport
GROUP BY ar.destination_airport, ar.airport_city
ORDER BY total_revenue DESC;


/* 2. Revenue by Airline */

SELECT
    fo.airline_name,
    COUNT(DISTINCT fo.flight_number) AS total_flights,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue
FROM flight_operations fo
JOIN bookings b
    ON fo.flight_number = b.flight_number
GROUP BY fo.airline_name
ORDER BY ticket_revenue DESC;


/* 3. Revenue by Route */

SELECT
    fo.origin_airport,
    fo.destination_airport,
    COUNT(DISTINCT fo.flight_number) AS total_flights,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue,
    ROUND(AVG(fo.arrival_delay), 2) AS avg_arrival_delay
FROM flight_operations fo
JOIN bookings b
    ON fo.flight_number = b.flight_number
GROUP BY fo.origin_airport, fo.destination_airport
ORDER BY ticket_revenue DESC;


/* 4. Delay Impact on Booking Revenue */

SELECT
    CASE
        WHEN fo.arrival_delay <= 0 THEN 'On Time / Early'
        WHEN fo.arrival_delay <= 15 THEN '0-15 Min Delay'
        WHEN fo.arrival_delay <= 30 THEN '15-30 Min Delay'
        WHEN fo.arrival_delay <= 60 THEN '30-60 Min Delay'
        ELSE '60+ Min Delay'
    END AS delay_bucket,
    COUNT(DISTINCT fo.flight_number) AS total_flights,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue,
    ROUND(AVG(b.ticket_price), 2) AS avg_ticket_price
FROM flight_operations fo
LEFT JOIN bookings b
    ON fo.flight_number = b.flight_number
GROUP BY delay_bucket
ORDER BY ticket_revenue DESC;


/* 5. Ancillary Revenue by Passenger Tier */

SELECT
    p.frequent_flyer_tier,
    COUNT(ap.purchase_id) AS total_purchases,
    ROUND(SUM(ap.amount), 2) AS ancillary_revenue,
    ROUND(AVG(ap.amount), 2) AS avg_ancillary_purchase
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
JOIN ancillary_purchases ap
    ON b.booking_id = ap.booking_id
GROUP BY p.frequent_flyer_tier
ORDER BY ancillary_revenue DESC;


/* 6. Ancillary Attachment Rate by Booking Channel */

SELECT
    b.booking_channel,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    COUNT(DISTINCT ap.booking_id) AS bookings_with_ancillary,
    ROUND(
        100.0 * COUNT(DISTINCT ap.booking_id) /
        COUNT(DISTINCT b.booking_id),
        2
    ) AS ancillary_attachment_rate_pct
FROM bookings b
LEFT JOIN ancillary_purchases ap
    ON b.booking_id = ap.booking_id
GROUP BY b.booking_channel
ORDER BY ancillary_attachment_rate_pct DESC;


/* 7. High Value Customers with Ancillary Spend */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue,
    ROUND(COALESCE(SUM(ap.amount), 0), 2) AS ancillary_revenue,
    ROUND(SUM(b.ticket_price) + COALESCE(SUM(ap.amount), 0), 2) AS total_customer_revenue
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
LEFT JOIN ancillary_purchases ap
    ON b.booking_id = ap.booking_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier
ORDER BY total_customer_revenue DESC
LIMIT 20;


/* 8. Route Profitability Proxy */

SELECT
    fo.origin_airport,
    fo.destination_airport,
    COUNT(DISTINCT fo.flight_number) AS total_flights,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue,
    ROUND(AVG(fo.arrival_delay), 2) AS avg_arrival_delay,
    ROUND(SUM(b.ticket_price) / COUNT(DISTINCT fo.flight_number), 2) AS revenue_per_flight
FROM flight_operations fo
LEFT JOIN bookings b
    ON fo.flight_number = b.flight_number
GROUP BY fo.origin_airport, fo.destination_airport
ORDER BY revenue_per_flight DESC;


/* 9. Cancellation Revenue Risk */

SELECT
    fo.airline_name,
    COUNT(*) AS total_flights,
    SUM(CASE WHEN fo.was_cancelled = 1 THEN 1 ELSE 0 END) AS cancelled_flights,
    ROUND(
        100.0 * SUM(CASE WHEN fo.was_cancelled = 1 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS cancellation_rate_pct,
    ROUND(SUM(CASE WHEN fo.was_cancelled = 1 THEN b.ticket_price ELSE 0 END), 2) AS revenue_at_risk
FROM flight_operations fo
LEFT JOIN bookings b
    ON fo.flight_number = b.flight_number
GROUP BY fo.airline_name
ORDER BY revenue_at_risk DESC;


/* 10. Customer Segment Revenue Contribution */

WITH customer_revenue AS (
    SELECT
        p.passenger_id,
        p.frequent_flyer_tier,
        ROUND(SUM(b.ticket_price), 2) AS ticket_revenue
    FROM passengers p
    JOIN bookings b
        ON p.passenger_id = b.passenger_id
    GROUP BY p.passenger_id, p.frequent_flyer_tier
),

segmented_customers AS (
    SELECT
        passenger_id,
        frequent_flyer_tier,
        ticket_revenue,
        CASE
            WHEN ticket_revenue >= 3000 THEN 'High Value Customer'
            WHEN ticket_revenue >= 1500 THEN 'Medium Value Customer'
            ELSE 'Low Value Customer'
        END AS customer_segment
    FROM customer_revenue
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(ticket_revenue), 2) AS segment_revenue,
    ROUND(
        100.0 * SUM(ticket_revenue) /
        (SELECT SUM(ticket_revenue) FROM segmented_customers),
        2
    ) AS revenue_contribution_pct
FROM segmented_customers
GROUP BY customer_segment
ORDER BY segment_revenue DESC;


/* 11. Product Engagement vs Booking Revenue */

WITH engagement AS (
    SELECT
        passenger_id,
        COUNT(*) AS total_events,
        COUNT(DISTINCT session_id) AS total_sessions
    FROM user_events
    GROUP BY passenger_id
),

revenue AS (
    SELECT
        passenger_id,
        COUNT(booking_id) AS total_bookings,
        ROUND(SUM(ticket_price), 2) AS ticket_revenue
    FROM bookings
    GROUP BY passenger_id
)

SELECT
    e.passenger_id,
    e.total_events,
    e.total_sessions,
    COALESCE(r.total_bookings, 0) AS total_bookings,
    COALESCE(r.ticket_revenue, 0) AS ticket_revenue
FROM engagement e
LEFT JOIN revenue r
    ON e.passenger_id = r.passenger_id
ORDER BY ticket_revenue DESC;


/* 12. Monthly Revenue and Operations Trend */

SELECT
    STRFTIME('%Y-%m', fo.flight_date) AS month,
    COUNT(DISTINCT fo.flight_number) AS total_flights,
    ROUND(AVG(fo.arrival_delay), 2) AS avg_arrival_delay,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue
FROM flight_operations fo
LEFT JOIN bookings b
    ON fo.flight_number = b.flight_number
GROUP BY STRFTIME('%Y-%m', fo.flight_date)
ORDER BY month;