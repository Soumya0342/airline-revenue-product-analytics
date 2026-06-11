/* =====================================================
   CUSTOMER ANALYSIS
   ===================================================== */


/* 1. Total Customers */

SELECT
    COUNT(*) AS total_customers
FROM passengers;


/* 2. Customers by Frequent Flyer Tier */

SELECT
    frequent_flyer_tier,
    COUNT(*) AS total_customers
FROM passengers
GROUP BY frequent_flyer_tier
ORDER BY total_customers DESC;


/* 3. Booking Frequency by Passenger */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier,
    COUNT(b.booking_id) AS total_bookings
FROM passengers p
LEFT JOIN bookings b
    ON p.passenger_id = b.passenger_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier
ORDER BY total_bookings DESC;


/* 4. Repeat Customers */

SELECT
    COUNT(*) AS repeat_customers
FROM (
    SELECT
        passenger_id,
        COUNT(booking_id) AS total_bookings
    FROM bookings
    GROUP BY passenger_id
    HAVING COUNT(booking_id) > 1
);


/* 5. Repeat Booking Rate */

SELECT
    ROUND(
        100.0 *
        COUNT(CASE WHEN total_bookings > 1 THEN passenger_id END)
        / COUNT(passenger_id),
        2
    ) AS repeat_booking_rate_pct
FROM (
    SELECT
        passenger_id,
        COUNT(booking_id) AS total_bookings
    FROM bookings
    GROUP BY passenger_id
);


/* 6. Top Customers by Ticket Revenue */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier
ORDER BY ticket_revenue DESC
LIMIT 10;


/* 7. Revenue by Frequent Flyer Tier */

SELECT
    p.frequent_flyer_tier,
    COUNT(DISTINCT p.passenger_id) AS total_customers,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(SUM(b.ticket_price), 2) AS ticket_revenue,
    ROUND(AVG(b.ticket_price), 2) AS avg_ticket_price
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
GROUP BY p.frequent_flyer_tier
ORDER BY ticket_revenue DESC;


/* 8. Customer Lifetime Value */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier,
    ROUND(SUM(b.ticket_price), 2) AS customer_lifetime_value
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier
ORDER BY customer_lifetime_value DESC;


/* 9. Customer Segmentation */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(SUM(b.ticket_price), 2) AS total_spend,
    CASE
        WHEN SUM(b.ticket_price) >= 3000 THEN 'High Value Customer'
        WHEN SUM(b.ticket_price) >= 1500 THEN 'Medium Value Customer'
        ELSE 'Low Value Customer'
    END AS customer_segment
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier
ORDER BY total_spend DESC;


/* 10. Customers by State */

SELECT
    state,
    COUNT(*) AS total_customers
FROM passengers
GROUP BY state
ORDER BY total_customers DESC;


/* 11. Average Booking Value by Customer */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(AVG(b.ticket_price), 2) AS avg_booking_value
FROM passengers p
JOIN bookings b
    ON p.passenger_id = b.passenger_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name
ORDER BY avg_booking_value DESC;


/* 12. Customer Rank by Revenue */

SELECT
    passenger_id,
    first_name,
    last_name,
    frequent_flyer_tier,
    total_revenue,
    RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS revenue_rank
FROM (
    SELECT
        p.passenger_id,
        p.first_name,
        p.last_name,
        p.frequent_flyer_tier,
        ROUND(SUM(b.ticket_price), 2) AS total_revenue
    FROM passengers p
    JOIN bookings b
        ON p.passenger_id = b.passenger_id
    GROUP BY
        p.passenger_id,
        p.first_name,
        p.last_name,
        p.frequent_flyer_tier
);