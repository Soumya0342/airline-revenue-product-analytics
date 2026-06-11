/* =====================================================
   COHORT ANALYSIS
   ===================================================== */


/* 1. First Booking Month for Each Passenger */

SELECT
    passenger_id,
    MIN(STRFTIME('%Y-%m', booking_date)) AS cohort_month
FROM bookings
GROUP BY passenger_id;


/* 2. Monthly Booking Activity by Passenger */

SELECT DISTINCT
    passenger_id,
    STRFTIME('%Y-%m', booking_date) AS booking_month
FROM bookings
ORDER BY passenger_id, booking_month;


/* 3. Cohort Retention Base Table */

WITH first_booking AS (
    SELECT
        passenger_id,
        MIN(STRFTIME('%Y-%m', booking_date)) AS cohort_month
    FROM bookings
    GROUP BY passenger_id
),

booking_activity AS (
    SELECT DISTINCT
        passenger_id,
        STRFTIME('%Y-%m', booking_date) AS booking_month
    FROM bookings
)

SELECT
    fb.cohort_month,
    ba.booking_month,
    COUNT(DISTINCT ba.passenger_id) AS active_customers
FROM first_booking fb
JOIN booking_activity ba
    ON fb.passenger_id = ba.passenger_id
GROUP BY fb.cohort_month, ba.booking_month
ORDER BY fb.cohort_month, ba.booking_month;


/* 4. Cohort Retention with Month Number */

WITH first_booking AS (
    SELECT
        passenger_id,
        MIN(DATE(booking_date)) AS first_booking_date
    FROM bookings
    GROUP BY passenger_id
),

booking_activity AS (
    SELECT DISTINCT
        passenger_id,
        DATE(booking_date) AS booking_date
    FROM bookings
),

cohort_data AS (
    SELECT
        fb.passenger_id,
        STRFTIME('%Y-%m', fb.first_booking_date) AS cohort_month,
        STRFTIME('%Y-%m', ba.booking_date) AS activity_month,
        (
            (CAST(STRFTIME('%Y', ba.booking_date) AS INTEGER) -
             CAST(STRFTIME('%Y', fb.first_booking_date) AS INTEGER)) * 12
            +
            (CAST(STRFTIME('%m', ba.booking_date) AS INTEGER) -
             CAST(STRFTIME('%m', fb.first_booking_date) AS INTEGER))
        ) AS month_number
    FROM first_booking fb
    JOIN booking_activity ba
        ON fb.passenger_id = ba.passenger_id
)

SELECT
    cohort_month,
    month_number,
    COUNT(DISTINCT passenger_id) AS retained_customers
FROM cohort_data
GROUP BY cohort_month, month_number
ORDER BY cohort_month, month_number;


/* 5. Cohort Size */

WITH first_booking AS (
    SELECT
        passenger_id,
        MIN(STRFTIME('%Y-%m', booking_date)) AS cohort_month
    FROM bookings
    GROUP BY passenger_id
)

SELECT
    cohort_month,
    COUNT(DISTINCT passenger_id) AS cohort_size
FROM first_booking
GROUP BY cohort_month
ORDER BY cohort_month;


/* 6. Cohort Retention Percentage */

WITH first_booking AS (
    SELECT
        passenger_id,
        MIN(DATE(booking_date)) AS first_booking_date
    FROM bookings
    GROUP BY passenger_id
),

booking_activity AS (
    SELECT DISTINCT
        passenger_id,
        DATE(booking_date) AS booking_date
    FROM bookings
),

cohort_data AS (
    SELECT
        fb.passenger_id,
        STRFTIME('%Y-%m', fb.first_booking_date) AS cohort_month,
        (
            (CAST(STRFTIME('%Y', ba.booking_date) AS INTEGER) -
             CAST(STRFTIME('%Y', fb.first_booking_date) AS INTEGER)) * 12
            +
            (CAST(STRFTIME('%m', ba.booking_date) AS INTEGER) -
             CAST(STRFTIME('%m', fb.first_booking_date) AS INTEGER))
        ) AS month_number
    FROM first_booking fb
    JOIN booking_activity ba
        ON fb.passenger_id = ba.passenger_id
),

cohort_counts AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT passenger_id) AS retained_customers
    FROM cohort_data
    GROUP BY cohort_month, month_number
),

cohort_sizes AS (
    SELECT
        cohort_month,
        retained_customers AS cohort_size
    FROM cohort_counts
    WHERE month_number = 0
)

SELECT
    cc.cohort_month,
    cc.month_number,
    cc.retained_customers,
    cs.cohort_size,
    ROUND(
        100.0 * cc.retained_customers / cs.cohort_size,
        2
    ) AS retention_pct
FROM cohort_counts cc
JOIN cohort_sizes cs
    ON cc.cohort_month = cs.cohort_month
ORDER BY cc.cohort_month, cc.month_number;


/* 7. Pivot-Style Cohort Retention Table */

WITH first_booking AS (
    SELECT
        passenger_id,
        MIN(DATE(booking_date)) AS first_booking_date
    FROM bookings
    GROUP BY passenger_id
),

booking_activity AS (
    SELECT DISTINCT
        passenger_id,
        DATE(booking_date) AS booking_date
    FROM bookings
),

cohort_data AS (
    SELECT
        fb.passenger_id,
        STRFTIME('%Y-%m', fb.first_booking_date) AS cohort_month,
        (
            (CAST(STRFTIME('%Y', ba.booking_date) AS INTEGER) -
             CAST(STRFTIME('%Y', fb.first_booking_date) AS INTEGER)) * 12
            +
            (CAST(STRFTIME('%m', ba.booking_date) AS INTEGER) -
             CAST(STRFTIME('%m', fb.first_booking_date) AS INTEGER))
        ) AS month_number
    FROM first_booking fb
    JOIN booking_activity ba
        ON fb.passenger_id = ba.passenger_id
),

cohort_counts AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT passenger_id) AS retained_customers
    FROM cohort_data
    GROUP BY cohort_month, month_number
),

cohort_sizes AS (
    SELECT
        cohort_month,
        retained_customers AS cohort_size
    FROM cohort_counts
    WHERE month_number = 0
)

SELECT
    cc.cohort_month,
    cs.cohort_size,

    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 0 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_0,
    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 1 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_1,
    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 2 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_2,
    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 3 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_3,
    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 4 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_4,
    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 5 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_5,
    ROUND(100.0 * SUM(CASE WHEN cc.month_number = 6 THEN cc.retained_customers ELSE 0 END) / cs.cohort_size, 2) AS month_6

FROM cohort_counts cc
JOIN cohort_sizes cs
    ON cc.cohort_month = cs.cohort_month
GROUP BY cc.cohort_month, cs.cohort_size
ORDER BY cc.cohort_month;


/* 8. Product Activity Cohort */

WITH first_activity AS (
    SELECT
        passenger_id,
        MIN(DATE(event_timestamp)) AS first_activity_date
    FROM user_events
    GROUP BY passenger_id
),

activity AS (
    SELECT DISTINCT
        passenger_id,
        DATE(event_timestamp) AS activity_date
    FROM user_events
),

cohort_data AS (
    SELECT
        fa.passenger_id,
        STRFTIME('%Y-%m', fa.first_activity_date) AS cohort_month,
        (
            (CAST(STRFTIME('%Y', a.activity_date) AS INTEGER) -
             CAST(STRFTIME('%Y', fa.first_activity_date) AS INTEGER)) * 12
            +
            (CAST(STRFTIME('%m', a.activity_date) AS INTEGER) -
             CAST(STRFTIME('%m', fa.first_activity_date) AS INTEGER))
        ) AS month_number
    FROM first_activity fa
    JOIN activity a
        ON fa.passenger_id = a.passenger_id
),

cohort_counts AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT passenger_id) AS retained_users
    FROM cohort_data
    GROUP BY cohort_month, month_number
),

cohort_sizes AS (
    SELECT
        cohort_month,
        retained_users AS cohort_size
    FROM cohort_counts
    WHERE month_number = 0
)

SELECT
    cc.cohort_month,
    cc.month_number,
    cc.retained_users,
    cs.cohort_size,
    ROUND(
        100.0 * cc.retained_users / cs.cohort_size,
        2
    ) AS product_retention_pct
FROM cohort_counts cc
JOIN cohort_sizes cs
    ON cc.cohort_month = cs.cohort_month
ORDER BY cc.cohort_month, cc.month_number;