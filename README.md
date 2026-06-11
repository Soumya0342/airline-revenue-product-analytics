Airline Revenue & Product Analytics Platform
Overview

This project is an end-to-end analytics solution built using SQL and Power BI to analyze airline operations, revenue performance, customer behavior, retention, and product engagement.

The objective was to transform raw airline data into actionable business insights through KPI reporting, advanced SQL analysis, interactive dashboards, and business recommendations.

The project simulates a real-world airline analytics environment where business stakeholders require visibility into operational efficiency, revenue growth, customer retention, and digital booking conversion.

Business Problem

Airline organizations generate large volumes of data across operations, bookings, customers, revenue, and digital products. However, these datasets are often siloed, making it difficult to gain a unified view of business performance.

This project was designed to answer questions such as:

Which airports and airlines generate the highest revenue?
What factors contribute to flight delays and cancellations?
Which customer segments generate the highest value?
How effectively are customers retained?
Where do users drop off in the booking funnel?
How can revenue, retention, and conversion be improved?
Tools & Technologies
SQL (SQLite)
Power BI
Excel
Data Modeling
Business Analytics
Product Analytics
Datasets
Dataset	Description
Airlines	Airline reference data
Airports	Airport reference data
Flight Operations	Flight performance, delays, routes, cancellations
Bookings	Passenger booking transactions
Passengers	Customer demographics and loyalty information
Airport Revenue	Revenue generated across airports
Ancillary Purchases	Add-on purchases and ancillary revenue
Check-Ins	Passenger check-in records
Cancellations	Booking cancellation records
User Events	Product usage and booking funnel events
Data Model

The project integrates operational, customer, revenue, and product datasets through a relational data model in Power BI.

Key entities include:

Passengers
Bookings
Airlines
Airports
Flight Operations
Airport Revenue
Ancillary Purchases
Check-Ins
Cancellations
User Events

Relationships were established using:

passenger_id
booking_id
flight_number
airline_code
SQL Analysis Modules

The project includes multiple SQL modules covering different business domains.

Module	Purpose
Executive KPI Analysis	Business KPI reporting
Operations Analysis	Delay and cancellation analysis
Revenue Analysis	Revenue trends and contribution analysis
Customer Analysis	Segmentation and customer value analysis
Product Funnel Analysis	Conversion and drop-off analysis
Retention Analysis	User retention measurement
Cohort Analysis	Customer cohort tracking
Advanced Business Analysis	Cross-functional business insights
SQL Skills Demonstrated
Joins
Aggregations
CASE Statements
Common Table Expressions (CTEs)
Nested CTEs
Window Functions
ROW_NUMBER()
RANK()
DENSE_RANK()
LEAD()
LAG()
Subqueries
Funnel Analysis
Retention Analysis
Cohort Analysis
KPI Calculations
Power BI Dashboards
Executive Overview Dashboard

Tracks overall business performance using KPIs such as:

Total Revenue
Total Flights
Cancellation Rate
Conversion Rate
Revenue Trends
Operations Dashboard

Tracks operational efficiency through:

Flight Delays
Delay Distribution
Airport Performance
Airline Performance
Flight Completion Rate
Revenue Dashboard

Provides visibility into:

Revenue by Airport
Revenue by Airline
Revenue by Cabin Class
Revenue Trends
Revenue Contribution Analysis
Customer Dashboard

Analyzes:

Repeat Customers
Booking Behavior
Customer Segmentation
Passenger Distribution
Customer Value Metrics
Product Analytics Dashboard

Measures:

Funnel Conversion
Payment Success Rate
User Engagement
Platform Usage
Device Usage
Funnel Drop-Off Analysis
Key Insights
Revenue
Generated over $10.21M in total revenue.
Coach class contributed the largest revenue share.
October recorded the strongest revenue performance.
Revenue was concentrated among a small number of high-performing airports.
Operations
Flight completion rate reached 92%.
Only 8 flights were cancelled.
Certain airports and airlines experienced significantly higher delays.
Most delayed flights fell within the 30–90 minute range.
Customer
Repeat booking rate reached 81%.
162 out of 200 customers were repeat customers.
Higher loyalty tiers generated greater customer value.
Product
Search-to-booking conversion exceeded 76%.
Payment success rate exceeded 87%.
Mobile devices generated the majority of platform activity.
The largest funnel drop occurred between flight search and booking initiation.
Business Recommendations
Reduce delays at high-impact airports and routes.
Expand premium cabin upsell initiatives.
Increase ancillary product attachment rates.
Improve booking funnel conversion between search and booking initiation.
Strengthen loyalty and retention programs.
Continue optimizing the mobile booking experience.
Repository Structure
airline-revenue-product-analytics/
│
├── SQL/
│   ├── executive_kpis.sql
│   ├── operations_analysis.sql
│   ├── revenue_analysis.sql
│   ├── customer_analysis.sql
│   ├── retention_analysis.sql
│   ├── cohort_analysis.sql
│   ├── product_funnel_analysis.sql
│   └── advanced_business_analysis.sql
│
├── Screenshots/
│   ├── Executive_Dashboard.png
│   ├── Operations_Dashboard.png
│   ├── Revenue_Dashboard.png
│   ├── Customer_Dashboard.png
│   ├── Product_Dashboard.png
│   └── Data_Model.png
│
├── PowerBI/
│   └── Airline_Analytics.pbix
│
├── Case_Study.pdf
│
└── README.md
Project Outcome
This project demonstrates the complete analytics lifecycle, from data modeling and SQL analysis to dashboard development and business recommendation generation. It showcases practical Data Analyst and Product Analyst skills by combining technical analysis with business-focused decision-making across operations, revenue, customer analytics, retention, and product conversion.
