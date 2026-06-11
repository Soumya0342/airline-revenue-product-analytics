/*Operations analysis*/

/* 1. Average Delay by Airline */

SELECT
airline_name,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay,
ROUND(AVG(departure_delay),2) AS avg_departure_delay
FROM flight_operations
GROUP BY airline_name
ORDER BY avg_arrival_delay DESC;

/* 2. Average Delay by Origin Airport */

SELECT
origin_airport,
ROUND(AVG(departure_delay),2) AS avg_departure_delay,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay
FROM flight_operations
GROUP BY origin_airport
ORDER BY avg_departure_delay DESC;

/* 3. Most Delayed Routes */

SELECT
origin_airport,
destination_airport,
COUNT(*) AS total_flights,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay,
ROUND(AVG(departure_delay),2) AS avg_departure_delay
FROM flight_operations
GROUP BY origin_airport,destination_airport
ORDER BY avg_arrival_delay DESC;

/* 4. Cancellation Reasons */

SELECT
cancellation_reason,
COUNT(*) AS total_cancellations
FROM cancellations
GROUP BY cancellation_reason
ORDER BY total_cancellations DESC;

/* 5. Airline Cancellation Rate */

SELECT
airline_name,
COUNT(*) AS total_flights,
SUM(CASE WHEN was_cancelled = 1 THEN 1 ELSE 0 END) AS cancelled_flights,
ROUND(
100.0 *
SUM(CASE WHEN was_cancelled = 1 THEN 1 ELSE 0 END)
/ COUNT(*),
2
) AS cancellation_rate_pct
FROM flight_operations
GROUP BY airline_name
ORDER BY cancellation_rate_pct DESC;

/* 6. Flight Completion Rate by Airline */

SELECT
airline_name,
ROUND(
100.0 *
SUM(CASE WHEN was_cancelled = 0 THEN 1 ELSE 0 END)
/ COUNT(*),
2
) AS completion_rate_pct
FROM flight_operations
GROUP BY airline_name
ORDER BY completion_rate_pct DESC;

/* 7. On-Time Performance */

SELECT
airline_name,
COUNT(*) AS total_flights,
SUM(
CASE
WHEN arrival_delay <= 15
THEN 1
ELSE 0
END
) AS on_time_flights,
ROUND(
100.0 *
SUM(
CASE
WHEN arrival_delay <= 15
THEN 1
ELSE 0
END
) / COUNT(*),
2
) AS on_time_percentage
FROM flight_operations
GROUP BY airline_name
ORDER BY on_time_percentage DESC;

/* 8. Delay Distribution */

SELECT
CASE
WHEN arrival_delay <= 0 THEN 'On Time'
WHEN arrival_delay <= 15 THEN '0-15 Minutes'
WHEN arrival_delay <= 30 THEN '15-30 Minutes'
WHEN arrival_delay <= 60 THEN '30-60 Minutes'
ELSE '60+ Minutes'
END AS delay_bucket,
COUNT(*) AS flights
FROM flight_operations
GROUP BY delay_bucket
ORDER BY flights DESC;

/* 9. Rank Airlines by Average Arrival Delay */

SELECT
airline_name,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay,
RANK() OVER (
ORDER BY AVG(arrival_delay) DESC
) AS delay_rank
FROM flight_operations
GROUP BY airline_name;

/* 10. Top 5 Worst Routes */

SELECT
origin_airport,
destination_airport,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay,
RANK() OVER(
ORDER BY AVG(arrival_delay) DESC
) AS route_rank
FROM flight_operations
GROUP BY origin_airport,destination_airport
ORDER BY avg_arrival_delay DESC
LIMIT 5;

/* 11. Top 5 Best Airlines (Lowest Delay) */

SELECT
airline_name,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay
FROM flight_operations
GROUP BY airline_name
ORDER BY avg_arrival_delay
LIMIT 5;

/* 12. Daily Operational Performance */

SELECT
flight_date,
COUNT(*) AS total_flights,
ROUND(AVG(arrival_delay),2) AS avg_arrival_delay,
ROUND(AVG(departure_delay),2) AS avg_departure_delay,
SUM(CASE WHEN was_cancelled = 1 THEN 1 ELSE 0 END) AS cancelled_flights
FROM flight_operations
GROUP BY flight_date
ORDER BY flight_date;
