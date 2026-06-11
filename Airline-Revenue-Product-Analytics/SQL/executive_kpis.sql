--Executive KPI 

SELECT 'Total Revenue' AS KPI,
       ROUND(SUM(total_revenue),2) AS Value
FROM airport_revenue

UNION ALL

SELECT 'Total Flights',
       COUNT(*)
FROM flight_operations

UNION ALL

SELECT 'Total Passengers',
       COUNT(*)
FROM passengers

UNION ALL

SELECT 'Cancellation Rate (%)',
       ROUND(
            100.0 *
            SUM(CASE WHEN was_cancelled = 1 THEN 1 ELSE 0 END)
            / COUNT(*),
            2
       )
FROM flight_operations

UNION ALL

SELECT 'Flight Completion Rate (%)',
       ROUND(
            100.0 *
            SUM(CASE WHEN was_cancelled = 0 THEN 1 ELSE 0 END)
            / COUNT(*),
            2
       )
FROM flight_operations

UNION ALL

SELECT 'Average Arrival Delay (mins)',
       ROUND(AVG(arrival_delay),2)
FROM flight_operations

UNION ALL

SELECT 'Average Departure Delay (mins)',
       ROUND(AVG(departure_delay),2)
FROM flight_operations

UNION ALL

SELECT 'Revenue Per Passenger',
       ROUND(
            (SELECT SUM(total_revenue)
             FROM airport_revenue)
            /
            (SELECT COUNT(*)
             FROM passengers),
            2
       )

UNION ALL

SELECT 'Revenue Per Flight',
       ROUND(
            (SELECT SUM(total_revenue)
             FROM airport_revenue)
            /
            (SELECT COUNT(*)
             FROM flight_operations),
            2
       );