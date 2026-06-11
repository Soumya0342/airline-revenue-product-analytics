/* =====================================================
   REVENUE ANALYSIS
   ===================================================== */


/* 1. Revenue by Airport */

SELECT
    destination_airport,
    airport_city,
    airport_state,
    airport_category,
    SUM(total_revenue) AS total_revenue
FROM airport_revenue
GROUP BY destination_airport, airport_city, airport_state, airport_category
ORDER BY total_revenue DESC;


/* 2. Revenue by Cabin / Revenue Type */

SELECT
    SUM(coach_rev) AS coach_revenue,
    SUM(business_class_rev) AS business_class_revenue,
    SUM(first_class_rev) AS first_class_revenue,
    SUM(cargo_rev) AS cargo_revenue,
    SUM(total_revenue) AS total_revenue
FROM airport_revenue;


/* 3. Revenue Contribution Percentage */

SELECT
    ROUND(100.0 * SUM(coach_rev) / SUM(total_revenue), 2) AS coach_revenue_pct,
    ROUND(100.0 * SUM(business_class_rev) / SUM(total_revenue), 2) AS business_class_revenue_pct,
    ROUND(100.0 * SUM(first_class_rev) / SUM(total_revenue), 2) AS first_class_revenue_pct,
    ROUND(100.0 * SUM(cargo_rev) / SUM(total_revenue), 2) AS cargo_revenue_pct
FROM airport_revenue;


/* 4. Top 10 Revenue Airports */

SELECT
    destination_airport,
    airport_city,
    airport_state,
    SUM(total_revenue) AS total_revenue
FROM airport_revenue
GROUP BY destination_airport, airport_city, airport_state
ORDER BY total_revenue DESC
LIMIT 10;


/* 5. Revenue by Airport Category */

SELECT
    airport_category,
    SUM(total_revenue) AS total_revenue
FROM airport_revenue
GROUP BY airport_category
ORDER BY total_revenue DESC;


/* 6. Monthly Revenue Trend */

SELECT
    revenue_month,
    SUM(total_revenue) AS total_revenue
FROM airport_revenue
GROUP BY revenue_month
ORDER BY revenue_month;


/* 7. Total Ancillary Revenue */

SELECT
    ROUND(SUM(amount), 2) AS ancillary_revenue
FROM ancillary_purchases;


/* 8. Ancillary Revenue by Product */

SELECT
    product_name,
    COUNT(*) AS total_purchases,
    ROUND(SUM(amount), 2) AS ancillary_revenue,
    ROUND(AVG(amount), 2) AS avg_purchase_amount
FROM ancillary_purchases
GROUP BY product_name
ORDER BY ancillary_revenue DESC;


/* 9. Ticket Revenue from Bookings */

SELECT
    ROUND(SUM(ticket_price), 2) AS ticket_revenue
FROM bookings;


/* 10. Ticket Revenue by Class */

SELECT
    ticket_class,
    COUNT(*) AS total_bookings,
    ROUND(SUM(ticket_price), 2) AS ticket_revenue,
    ROUND(AVG(ticket_price), 2) AS avg_ticket_price
FROM bookings
GROUP BY ticket_class
ORDER BY ticket_revenue DESC;


/* 11. Ticket Revenue by Booking Channel */

SELECT
    booking_channel,
    COUNT(*) AS total_bookings,
    ROUND(SUM(ticket_price), 2) AS ticket_revenue,
    ROUND(AVG(ticket_price), 2) AS avg_ticket_price
FROM bookings
GROUP BY booking_channel
ORDER BY ticket_revenue DESC;


/* 12. Revenue per Passenger */

SELECT
    ROUND(
        (SELECT SUM(ticket_price) FROM bookings) * 1.0 /
        (SELECT COUNT(*) FROM passengers),
        2
    ) AS revenue_per_passenger;


/* 13. Revenue per Booking */

SELECT
    ROUND(AVG(ticket_price), 2) AS revenue_per_booking
FROM bookings;


/* 14. Ancillary Attachment Rate */

SELECT
    ROUND(
        100.0 * COUNT(DISTINCT ap.booking_id) /
        COUNT(DISTINCT b.booking_id),
        2
    ) AS ancillary_attachment_rate_pct
FROM bookings b
LEFT JOIN ancillary_purchases ap
    ON b.booking_id = ap.booking_id;


/* 15. Total Revenue: Ticket + Ancillary */

SELECT
    ROUND(
        (SELECT SUM(ticket_price) FROM bookings) +
        (SELECT SUM(amount) FROM ancillary_purchases),
        2
    ) AS total_commercial_revenue;