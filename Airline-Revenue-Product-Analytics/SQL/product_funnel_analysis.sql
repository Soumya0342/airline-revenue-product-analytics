/* =====================================================
   PRODUCT FUNNEL ANALYSIS
   ===================================================== */


/* 1. Event Volume by Event Name */

SELECT
    event_name,
    COUNT(*) AS total_events,
    COUNT(DISTINCT passenger_id) AS unique_users,
    COUNT(DISTINCT session_id) AS unique_sessions
FROM user_events
GROUP BY event_name
ORDER BY total_events DESC;


/* 2. Funnel Stage User Count */

SELECT
    '1. App Open' AS funnel_stage,
    COUNT(DISTINCT passenger_id) AS users
FROM user_events
WHERE event_name = 'app_open'

UNION ALL

SELECT
    '2. Search Flight',
    COUNT(DISTINCT passenger_id)
FROM user_events
WHERE event_name = 'search_flight'

UNION ALL

SELECT
    '3. View Flight',
    COUNT(DISTINCT passenger_id)
FROM user_events
WHERE event_name = 'view_flight'

UNION ALL

SELECT
    '4. Start Booking',
    COUNT(DISTINCT passenger_id)
FROM user_events
WHERE event_name = 'start_booking'

UNION ALL

SELECT
    '5. Payment Attempt',
    COUNT(DISTINCT passenger_id)
FROM user_events
WHERE event_name = 'payment_attempt'

UNION ALL

SELECT
    '6. Payment Success',
    COUNT(DISTINCT passenger_id)
FROM user_events
WHERE event_name = 'payment_success'

UNION ALL

SELECT
    '7. Booking Confirmed',
    COUNT(DISTINCT passenger_id)
FROM user_events
WHERE event_name = 'booking_confirmed';


/* 3. Funnel Conversion Rate from App Open */

WITH funnel AS (
    SELECT
        '1. App Open' AS funnel_stage,
        1 AS stage_order,
        COUNT(DISTINCT passenger_id) AS users
    FROM user_events
    WHERE event_name = 'app_open'

    UNION ALL

    SELECT
        '2. Search Flight',
        2,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'search_flight'

    UNION ALL

    SELECT
        '3. View Flight',
        3,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'view_flight'

    UNION ALL

    SELECT
        '4. Start Booking',
        4,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'start_booking'

    UNION ALL

    SELECT
        '5. Payment Attempt',
        5,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'payment_attempt'

    UNION ALL

    SELECT
        '6. Payment Success',
        6,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'payment_success'

    UNION ALL

    SELECT
        '7. Booking Confirmed',
        7,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'booking_confirmed'
)

SELECT
    funnel_stage,
    users,
    ROUND(
        100.0 * users /
        FIRST_VALUE(users) OVER (ORDER BY stage_order),
        2
    ) AS conversion_from_app_open_pct
FROM funnel
ORDER BY stage_order;


/* 4. Stage-to-Stage Conversion and Drop-Off */

WITH funnel AS (
    SELECT
        '1. App Open' AS funnel_stage,
        1 AS stage_order,
        COUNT(DISTINCT passenger_id) AS users
    FROM user_events
    WHERE event_name = 'app_open'

    UNION ALL

    SELECT
        '2. Search Flight',
        2,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'search_flight'

    UNION ALL

    SELECT
        '3. View Flight',
        3,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'view_flight'

    UNION ALL

    SELECT
        '4. Start Booking',
        4,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'start_booking'

    UNION ALL

    SELECT
        '5. Payment Attempt',
        5,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'payment_attempt'

    UNION ALL

    SELECT
        '6. Payment Success',
        6,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'payment_success'

    UNION ALL

    SELECT
        '7. Booking Confirmed',
        7,
        COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'booking_confirmed'
),

stage_calc AS (
    SELECT
        funnel_stage,
        stage_order,
        users,
        LAG(users) OVER (ORDER BY stage_order) AS previous_stage_users
    FROM funnel
)

SELECT
    funnel_stage,
    users,
    previous_stage_users,
    ROUND(
        100.0 * users / previous_stage_users,
        2
    ) AS stage_conversion_rate_pct,
    ROUND(
        100.0 * (previous_stage_users - users) / previous_stage_users,
        2
    ) AS drop_off_rate_pct
FROM stage_calc
WHERE previous_stage_users IS NOT NULL
ORDER BY stage_order;


/* 5. Largest Funnel Drop-Off Stage */

WITH funnel AS (
    SELECT '1. App Open' AS funnel_stage, 1 AS stage_order, COUNT(DISTINCT passenger_id) AS users
    FROM user_events
    WHERE event_name = 'app_open'

    UNION ALL

    SELECT '2. Search Flight', 2, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'search_flight'

    UNION ALL

    SELECT '3. View Flight', 3, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'view_flight'

    UNION ALL

    SELECT '4. Start Booking', 4, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'start_booking'

    UNION ALL

    SELECT '5. Payment Attempt', 5, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'payment_attempt'

    UNION ALL

    SELECT '6. Payment Success', 6, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'payment_success'

    UNION ALL

    SELECT '7. Booking Confirmed', 7, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'booking_confirmed'
),

stage_calc AS (
    SELECT
        funnel_stage,
        stage_order,
        users,
        LAG(users) OVER (ORDER BY stage_order) AS previous_stage_users
    FROM funnel
)

SELECT
    funnel_stage,
    previous_stage_users,
    users,
    previous_stage_users - users AS users_dropped,
    ROUND(
        100.0 * (previous_stage_users - users) / previous_stage_users,
        2
    ) AS drop_off_rate_pct
FROM stage_calc
WHERE previous_stage_users IS NOT NULL
ORDER BY users_dropped DESC
LIMIT 1;


/* 6. Daily Product Event Trend */

SELECT
    DATE(event_timestamp) AS event_date,
    event_name,
    COUNT(*) AS total_events,
    COUNT(DISTINCT passenger_id) AS unique_users
FROM user_events
GROUP BY DATE(event_timestamp), event_name
ORDER BY event_date, event_name;


/* 7. Platform Usage */

SELECT
    platform,
    COUNT(*) AS total_events,
    COUNT(DISTINCT passenger_id) AS unique_users,
    COUNT(DISTINCT session_id) AS unique_sessions
FROM user_events
GROUP BY platform
ORDER BY total_events DESC;


/* 8. Device Type Usage */

SELECT
    device_type,
    COUNT(*) AS total_events,
    COUNT(DISTINCT passenger_id) AS unique_users,
    COUNT(DISTINCT session_id) AS unique_sessions
FROM user_events
GROUP BY device_type
ORDER BY total_events DESC;


/* 9. Booking Confirmation by Platform */

SELECT
    platform,
    COUNT(*) AS confirmed_booking_events,
    COUNT(DISTINCT passenger_id) AS users_confirmed_booking
FROM user_events
WHERE event_name = 'booking_confirmed'
GROUP BY platform
ORDER BY confirmed_booking_events DESC;


/* 10. Users Who Started Booking but Did Not Confirm */

SELECT
    COUNT(DISTINCT passenger_id) AS users_started_not_confirmed
FROM user_events
WHERE event_name = 'start_booking'
  AND passenger_id NOT IN (
      SELECT DISTINCT passenger_id
      FROM user_events
      WHERE event_name = 'booking_confirmed'
  );


/* 11. Payment Failure / Friction Users */

SELECT
    COUNT(DISTINCT passenger_id) AS users_attempted_payment_not_successful
FROM user_events
WHERE event_name = 'payment_attempt'
  AND passenger_id NOT IN (
      SELECT DISTINCT passenger_id
      FROM user_events
      WHERE event_name = 'payment_success'
  );


/* 12. Bookings Linked to Product Events */

SELECT
    COUNT(DISTINCT ue.booking_id) AS event_linked_bookings,
    COUNT(DISTINCT b.booking_id) AS actual_bookings
FROM user_events ue
LEFT JOIN bookings b
    ON ue.booking_id = b.booking_id
WHERE ue.booking_id IS NOT NULL;


/* 13. Product Funnel Summary */

WITH funnel AS (
    SELECT 'App Open' AS stage, 1 AS stage_order, COUNT(DISTINCT passenger_id) AS users
    FROM user_events
    WHERE event_name = 'app_open'

    UNION ALL

    SELECT 'Search Flight', 2, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'search_flight'

    UNION ALL

    SELECT 'View Flight', 3, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'view_flight'

    UNION ALL

    SELECT 'Start Booking', 4, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'start_booking'

    UNION ALL

    SELECT 'Booking Confirmed', 5, COUNT(DISTINCT passenger_id)
    FROM user_events
    WHERE event_name = 'booking_confirmed'
)

SELECT
    stage,
    users,
    ROUND(
        100.0 * users / FIRST_VALUE(users) OVER (ORDER BY stage_order),
        2
    ) AS overall_conversion_pct,
    ROUND(
        100.0 * users / LAG(users) OVER (ORDER BY stage_order),
        2
    ) AS previous_stage_conversion_pct
FROM funnel
ORDER BY stage_order;