/* =====================================================
   RETENTION ANALYSIS
   ===================================================== */


/* 1. Monthly Active Users */

SELECT
    STRFTIME('%Y-%m', event_timestamp) AS activity_month,
    COUNT(DISTINCT passenger_id) AS monthly_active_users
FROM user_events
GROUP BY STRFTIME('%Y-%m', event_timestamp)
ORDER BY activity_month;


/* 2. Monthly Booking Users */

SELECT
    STRFTIME('%Y-%m', booking_date) AS booking_month,
    COUNT(DISTINCT passenger_id) AS booking_users
FROM bookings
GROUP BY STRFTIME('%Y-%m', booking_date)
ORDER BY booking_month;


/* 3. Returning Users */

SELECT
    COUNT(*) AS returning_users
FROM (
    SELECT
        passenger_id,
        COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) AS active_months
    FROM user_events
    GROUP BY passenger_id
    HAVING COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) > 1
);


/* 4. Product Retention Rate */

SELECT
    ROUND(
        100.0 *
        COUNT(CASE WHEN active_months > 1 THEN passenger_id END)
        / COUNT(passenger_id),
        2
    ) AS product_retention_rate_pct
FROM (
    SELECT
        passenger_id,
        COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) AS active_months
    FROM user_events
    GROUP BY passenger_id
);


/* 5. Repeat Booking Customers */

SELECT
    COUNT(*) AS repeat_booking_customers
FROM (
    SELECT
        passenger_id,
        COUNT(booking_id) AS total_bookings
    FROM bookings
    GROUP BY passenger_id
    HAVING COUNT(booking_id) > 1
);


/* 6. Repeat Booking Rate */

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


/* 7. User Activity Frequency */

SELECT
    passenger_id,
    COUNT(*) AS total_events,
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) AS active_months
FROM user_events
GROUP BY passenger_id
ORDER BY total_events DESC;


/* 8. Retention by Frequent Flyer Tier */

SELECT
    p.frequent_flyer_tier,
    COUNT(DISTINCT p.passenger_id) AS total_customers,
    COUNT(DISTINCT CASE WHEN ue.active_months > 1 THEN p.passenger_id END) AS retained_customers,
    ROUND(
        100.0 *
        COUNT(DISTINCT CASE WHEN ue.active_months > 1 THEN p.passenger_id END)
        / COUNT(DISTINCT p.passenger_id),
        2
    ) AS retention_rate_pct
FROM passengers p
LEFT JOIN (
    SELECT
        passenger_id,
        COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) AS active_months
    FROM user_events
    GROUP BY passenger_id
) ue
    ON p.passenger_id = ue.passenger_id
GROUP BY p.frequent_flyer_tier
ORDER BY retention_rate_pct DESC;


/* 9. Monthly New vs Returning Users */

WITH user_months AS (
    SELECT DISTINCT
        passenger_id,
        STRFTIME('%Y-%m', event_timestamp) AS activity_month
    FROM user_events
),

first_activity AS (
    SELECT
        passenger_id,
        MIN(activity_month) AS first_month
    FROM user_months
    GROUP BY passenger_id
)

SELECT
    um.activity_month,
    COUNT(DISTINCT CASE WHEN um.activity_month = fa.first_month THEN um.passenger_id END) AS new_users,
    COUNT(DISTINCT CASE WHEN um.activity_month > fa.first_month THEN um.passenger_id END) AS returning_users
FROM user_months um
JOIN first_activity fa
    ON um.passenger_id = fa.passenger_id
GROUP BY um.activity_month
ORDER BY um.activity_month;


/* 10. Month-over-Month Retained Users */

WITH user_months AS (
    SELECT DISTINCT
        passenger_id,
        STRFTIME('%Y-%m', event_timestamp) AS activity_month
    FROM user_events
),

retention AS (
    SELECT
        current_month.activity_month AS current_month,
        COUNT(DISTINCT current_month.passenger_id) AS retained_users
    FROM user_months current_month
    JOIN user_months previous_month
        ON current_month.passenger_id = previous_month.passenger_id
        AND current_month.activity_month = STRFTIME(
            '%Y-%m',
            DATE(previous_month.activity_month || '-01', '+1 month')
        )
    GROUP BY current_month.activity_month
)

SELECT
    current_month,
    retained_users
FROM retention
ORDER BY current_month;


/* 11. Booking Retention by Month */

WITH booking_months AS (
    SELECT DISTINCT
        passenger_id,
        STRFTIME('%Y-%m', booking_date) AS booking_month
    FROM bookings
),

booking_retention AS (
    SELECT
        current_month.booking_month AS current_month,
        COUNT(DISTINCT current_month.passenger_id) AS retained_booking_users
    FROM booking_months current_month
    JOIN booking_months previous_month
        ON current_month.passenger_id = previous_month.passenger_id
        AND current_month.booking_month = STRFTIME(
            '%Y-%m',
            DATE(previous_month.booking_month || '-01', '+1 month')
        )
    GROUP BY current_month.booking_month
)

SELECT
    current_month,
    retained_booking_users
FROM booking_retention
ORDER BY current_month;


/* 12. Dormant Customers */

SELECT
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier,
    MAX(DATE(ue.event_timestamp)) AS last_activity_date
FROM passengers p
LEFT JOIN user_events ue
    ON p.passenger_id = ue.passenger_id
GROUP BY
    p.passenger_id,
    p.first_name,
    p.last_name,
    p.frequent_flyer_tier
HAVING last_activity_date < '2023-12-01'
ORDER BY last_activity_date;


/* 13. Retention Summary */

SELECT
    (SELECT COUNT(DISTINCT passenger_id) FROM user_events) AS total_product_users,

    (
        SELECT COUNT(*)
        FROM (
            SELECT
                passenger_id,
                COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) AS active_months
            FROM user_events
            GROUP BY passenger_id
            HAVING COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) > 1
        )
    ) AS retained_product_users,

    (
        SELECT ROUND(
            100.0 *
            COUNT(CASE WHEN active_months > 1 THEN passenger_id END)
            / COUNT(passenger_id),
            2
        )
        FROM (
            SELECT
                passenger_id,
                COUNT(DISTINCT STRFTIME('%Y-%m', event_timestamp)) AS active_months
            FROM user_events
            GROUP BY passenger_id
        )
    ) AS product_retention_rate_pct,

    (
        SELECT ROUND(
            100.0 *
            COUNT(CASE WHEN total_bookings > 1 THEN passenger_id END)
            / COUNT(passenger_id),
            2
        )
        FROM (
            SELECT
                passenger_id,
                COUNT(booking_id) AS total_bookings
            FROM bookings
            GROUP BY passenger_id
        )
    ) AS repeat_booking_rate_pct;