/* =============================================================================
   SQL MINI PROJECT: PAGILA DVD RENTAL DATABASE
   Database : pagila (PostgreSQL)

   CONTENTS
   1.  Aggregate Functions
   2.  Aggregates with WHERE
   3.  GROUP BY, ORDER BY and LIMIT
   4.  HAVING
   5.  Joins and Anti-Joins
   6.  Subqueries
   7.  CASE Statements
   8.  CTEs (Common Table Expressions)
   9.  Window Functions
   10. Conditional Aggregation (CASE and FILTER)
   11. Date-Based Business Analysis
   12. Mini Projects
       12.1 Customer Spending Report
       12.2 Customer Spending Analysis (Window Functions)
       12.3 Monthly Business Performance Report
   ============================================================================= */


/* =============================================================================
   1. AGGREGATE FUNCTIONS
   The five core functions: COUNT, SUM, AVG, MAX, MIN
   ============================================================================= */

-- 1.1 Film summary: total films, longest, shortest, average length, average rental rate, highest rental rate
SELECT
    COUNT(*)                     AS total_films,
    MAX(length)                  AS longest_film,
    MIN(length)                  AS shortest_film,
    ROUND(AVG(length), 2)        AS avg_length,
    ROUND(AVG(rental_rate), 2)   AS avg_rental_rate,
    MAX(rental_rate)             AS highest_rental_rate
FROM film;

-- 1.2 Payment summary: total payments, total revenue, average, highest and lowest payment
SELECT
    COUNT(*)                AS total_payments,
    SUM(amount)             AS total_revenue,
    ROUND(AVG(amount), 2)   AS avg_payment,
    MAX(amount)             AS max_payment,
    MIN(amount)             AS min_payment
FROM payment;


/* =============================================================================
   2. AGGREGATES WITH WHERE
   ============================================================================= */

-- 2.1 Average of payments above 4
SELECT AVG(amount) AS avg_amount
FROM payment
WHERE amount > 4;

-- 2.2 Number of payments above 5
SELECT COUNT(*) AS payments_above_5
FROM payment
WHERE amount > 5;

-- 2.3 Number of PG-rated films
SELECT COUNT(*) AS pg_films
FROM film
WHERE rating = 'PG';


/* =============================================================================
   3. GROUP BY, ORDER BY AND LIMIT
   ============================================================================= */

-- 3.1 Ten cheapest films to rent
SELECT
    film_id,
    title,
    rental_rate
FROM film
ORDER BY rental_rate ASC, title
LIMIT 10;

-- 3.2 Total spending per customer
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS total_spent
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_spent DESC;

-- 3.3 Number of payments and average payment per customer
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*)                AS total_payments,
    ROUND(AVG(p.amount), 2) AS avg_payment
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_payments DESC;

-- 3.4 Ten most active customers (most rentals)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(r.rental_id) AS total_rentals
FROM rental AS r
JOIN customer AS c
    ON r.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_rentals DESC
LIMIT 10;

-- 3.5 Ten most popular films (most rentals)
SELECT
    f.title,
    COUNT(r.rental_id) AS rental_count
FROM rental AS r
JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
JOIN film AS f
    ON i.film_id = f.film_id
GROUP BY f.title
ORDER BY rental_count DESC
LIMIT 10;

-- 3.6 Ten least popular films (fewest rentals)
SELECT
    f.title,
    COUNT(r.rental_id) AS rental_count
FROM rental AS r
JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
JOIN film AS f
    ON i.film_id = f.film_id
GROUP BY f.title
ORDER BY rental_count ASC
LIMIT 10;

-- 3.7 Number of films per rating
SELECT
    rating,
    COUNT(*) AS total_films
FROM film
GROUP BY rating
ORDER BY total_films DESC;

-- 3.8 Average length and average rental rate per rating
SELECT
    rating,
    ROUND(AVG(length), 2)       AS avg_length,
    ROUND(AVG(rental_rate), 2)  AS avg_rental_rate
FROM film
GROUP BY rating
ORDER BY avg_length DESC;

-- 3.9 Number of films per rental rate
SELECT
    rental_rate,
    COUNT(*) AS total_films
FROM film
GROUP BY rental_rate
ORDER BY total_films DESC;

-- 3.10 Number of films per category
SELECT
    c.name AS category_name,
    COUNT(*) AS total_films
FROM film AS f
JOIN film_category AS fc
    ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY total_films DESC;

-- 3.11 Revenue per category (highest first)
SELECT
    c.name AS category_name,
    SUM(p.amount) AS total_revenue
FROM payment AS p
JOIN rental AS r
    ON p.rental_id = r.rental_id
JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
JOIN film_category AS fc
    ON i.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
GROUP BY c.name
ORDER BY total_revenue DESC;

-- 3.12 Number of rentals handled by each staff member
SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    COUNT(r.rental_id) AS total_rentals
FROM rental AS r
JOIN staff AS s
    ON r.staff_id = s.staff_id
GROUP BY
    s.staff_id,
    s.first_name,
    s.last_name
ORDER BY total_rentals DESC;


/* =============================================================================
   4. HAVING
   Filters applied to grouped results
   ============================================================================= */

-- 4.1 High-value customers: total spending above 150 (top 10)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    SUM(p.amount) AS total_spent
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING SUM(p.amount) > 150
ORDER BY total_spent DESC
LIMIT 10;

-- 4.2 Customers with more than 25 payments
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*) AS total_payments
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING COUNT(*) > 25
ORDER BY total_payments DESC;

-- 4.3 Customers whose average payment is above 4
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    ROUND(AVG(p.amount), 2) AS avg_payment
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING AVG(p.amount) > 4
ORDER BY avg_payment DESC;

-- 4.4 Ratings with more than 200 films
SELECT
    rating,
    COUNT(*) AS total_films
FROM film
GROUP BY rating
HAVING COUNT(*) > 200
ORDER BY total_films DESC;

-- 4.5 Ratings with an average rental rate above 3
SELECT
    rating,
    ROUND(AVG(rental_rate), 2) AS avg_rental_rate
FROM film
GROUP BY rating
HAVING AVG(rental_rate) > 3
ORDER BY avg_rental_rate DESC;

-- 4.6 Categories with more than 60 films
SELECT
    c.name AS category_name,
    COUNT(*) AS total_films
FROM film AS f
JOIN film_category AS fc
    ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
GROUP BY c.name
HAVING COUNT(*) > 60
ORDER BY total_films DESC;


/* =============================================================================
   5. JOINS AND ANTI-JOINS
   ============================================================================= */

-- 5.1 Actors with the number of films they made in each category
SELECT
    a.actor_id,
    a.first_name,
    a.last_name,
    c.name AS category_name,
    COUNT(f.film_id) AS total_films
FROM actor AS a
JOIN film_actor AS fa
    ON a.actor_id = fa.actor_id
JOIN film AS f
    ON fa.film_id = f.film_id
JOIN film_category AS fc
    ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
GROUP BY
    a.actor_id,
    a.first_name,
    a.last_name,
    c.name
ORDER BY total_films DESC;

-- 5.2 Customers who have never made a payment (LEFT JOIN + IS NULL)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customer AS c
LEFT JOIN payment AS p
    ON c.customer_id = p.customer_id
WHERE p.payment_id IS NULL
ORDER BY c.last_name, c.first_name;


/* =============================================================================
   6. SUBQUERIES
   ============================================================================= */

-- 6.1 Customers who spent more than the average customer's total spending
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    ROUND(SUM(p.amount), 2) AS total_spent
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING SUM(p.amount) > (
    -- Average of all customer lifetime totals
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(amount) AS customer_total
        FROM payment
        GROUP BY customer_id
    ) AS sub
)
ORDER BY total_spent DESC;


/* =============================================================================
   7. CASE STATEMENTS
   ============================================================================= */

-- 7.1 Payments grouped as High (>= 7) or Low (< 7)
SELECT
    CASE
        WHEN amount >= 7 THEN 'High'
        ELSE 'Low'
    END AS payment_level,
    COUNT(*) AS total_payments
FROM payment
GROUP BY payment_level;

-- 7.2 Films labelled Long (>= 120 minutes) or Short (< 120 minutes)
SELECT
    film_id,
    title,
    length,
    CASE
        WHEN length >= 120 THEN 'Long'
        ELSE 'Short'
    END AS movie_watch_time
FROM film;

-- 7.3 Films labelled by rental rate: Premium (>= 4), Standard (>= 2), Budget (< 2)
SELECT
    film_id,
    title,
    rental_rate,
    CASE
        WHEN rental_rate >= 4 THEN 'Premium'
        WHEN rental_rate >= 2 THEN 'Standard'
        ELSE 'Budget'
    END AS rental_tier
FROM film;

-- 7.4 Customers labelled by total spending: VIP (>= 170), Premium (>= 130), Regular (< 130)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*)      AS total_payments,
    SUM(p.amount) AS total_spent,
    CASE
        WHEN SUM(p.amount) >= 170 THEN 'VIP'
        WHEN SUM(p.amount) >= 130 THEN 'Premium'
        ELSE 'Regular'
    END AS customer_type
FROM customer AS c
JOIN payment AS p
    ON c.customer_id = p.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_spent DESC;

-- 7.5 Late return percentage per genre
SELECT
    c.name AS genre,
    COUNT(r.rental_id) AS total_rentals,
    SUM(CASE
            WHEN EXTRACT(DAY FROM (r.return_date - r.rental_date)) > f.rental_duration THEN 1
            ELSE 0
        END) AS late_rentals,
    ROUND(
        100.0 * SUM(CASE
                        WHEN EXTRACT(DAY FROM (r.return_date - r.rental_date)) > f.rental_duration THEN 1
                        ELSE 0
                    END)
        / COUNT(r.rental_id), 2
    ) AS late_return_rate_percentage
FROM rental AS r
JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
JOIN film AS f
    ON i.film_id = f.film_id
JOIN film_category AS fc
    ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
WHERE r.return_date IS NOT NULL   -- exclude rentals not yet returned
GROUP BY c.name
ORDER BY late_return_rate_percentage DESC;


/* =============================================================================
   8. CTEs (COMMON TABLE EXPRESSIONS)
   ============================================================================= */

-- 8.1 Simple CTE: films longer than 120 minutes
WITH long_films AS (
    SELECT
        film_id,
        title,
        length
    FROM film
    WHERE length > 120
)
SELECT *
FROM long_films
ORDER BY length DESC;

-- 8.2 Churned customers: no rental in the last 10, 20 and 30 days of the dataset
WITH customer_latest_rental AS (
    -- Last rental date for each customer
    SELECT
        customer_id,
        MAX(rental_date) AS last_rental_date
    FROM rental
    GROUP BY customer_id
),
anchor_date AS (
    -- Latest rental date in the whole dataset
    SELECT MAX(rental_date) AS max_date
    FROM rental
)
SELECT
    COUNT(CASE WHEN last_rental_date < max_date - INTERVAL '10 days' THEN 1 END) AS churned_10_days,
    COUNT(CASE WHEN last_rental_date < max_date - INTERVAL '20 days' THEN 1 END) AS churned_20_days,
    COUNT(CASE WHEN last_rental_date < max_date - INTERVAL '30 days' THEN 1 END) AS churned_30_days
FROM customer_latest_rental, anchor_date;

-- 8.3 Customer rental behaviour: Frequent (> 35), Regular (>= 20), Occasional (< 20)
WITH customer_rentals AS (
    SELECT
        customer_id,
        COUNT(*) AS total_rentals
    FROM rental
    GROUP BY customer_id
)
SELECT
    cr.customer_id,
    c.first_name,
    c.last_name,
    cr.total_rentals,
    CASE
        WHEN cr.total_rentals > 35  THEN 'Frequent Renter'
        WHEN cr.total_rentals >= 20 THEN 'Regular Renter'
        ELSE 'Occasional Renter'
    END AS rental_category
FROM customer_rentals AS cr
JOIN customer AS c
    ON cr.customer_id = c.customer_id
ORDER BY cr.total_rentals DESC;

-- 8.4 Multiple CTEs: customers who spent more than 150
WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(p.amount) AS total_spent
    FROM customer AS c
    JOIN payment AS p
        ON c.customer_id = p.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
),
high_value_customers AS (
    SELECT *
    FROM customer_spending
    WHERE total_spent > 150
)
SELECT *
FROM high_value_customers
ORDER BY total_spent DESC;


/* =============================================================================
   9. WINDOW FUNCTIONS
   Unlike GROUP BY, window functions keep every row and add a calculated column.
   ============================================================================= */

/* ---- 9.1 Aggregate window functions: OVER() and PARTITION BY ---- */

-- 9.1.1 Every payment next to the total of all payments
SELECT
    payment_id,
    customer_id,
    amount,
    SUM(amount) OVER () AS overall_payments
FROM payment;

-- 9.1.2 Every payment next to that customer's total spending
SELECT
    payment_id,
    customer_id,
    amount,
    SUM(amount) OVER (
        PARTITION BY customer_id
    ) AS total_spent
FROM payment
ORDER BY customer_id;


/* ---- 9.2 Ranking functions ---- */

-- 9.2.1 ROW_NUMBER(): the 20 highest individual payments, each with a unique rank
SELECT
    payment_id,
    customer_id,
    amount,
    ROW_NUMBER() OVER (
        ORDER BY amount DESC, payment_id ASC
    ) AS payment_rank
FROM payment
ORDER BY payment_rank
LIMIT 20;

-- 9.2.2 RANK(): ties share a rank and the next rank is skipped (1, 1, 3)
SELECT
    payment_id,
    customer_id,
    amount,
    RANK() OVER (
        ORDER BY amount DESC
    ) AS payment_rank
FROM payment
ORDER BY payment_rank;

-- 9.2.3 DENSE_RANK(): ties share a rank and no rank is skipped (1, 1, 2)
SELECT
    payment_id,
    customer_id,
    amount,
    DENSE_RANK() OVER (
        ORDER BY amount DESC
    ) AS payment_rank
FROM payment
ORDER BY payment_rank;

-- 9.2.4 ROW_NUMBER() with PARTITION BY: each customer's payments ranked from highest to lowest
SELECT
    p.customer_id,
    c.first_name,
    c.last_name,
    p.payment_id,
    p.amount,
    ROW_NUMBER() OVER (
        PARTITION BY p.customer_id
        ORDER BY p.amount DESC, p.payment_id ASC
    ) AS customer_payment_rank
FROM payment AS p
JOIN customer AS c
    ON p.customer_id = c.customer_id
ORDER BY p.customer_id, customer_payment_rank;

-- 9.2.5 DENSE_RANK() with PARTITION BY, shown beside the customer's total spending
SELECT
    payment_id,
    customer_id,
    amount,
    SUM(amount) OVER (
        PARTITION BY customer_id
    ) AS customer_total_spent,
    DENSE_RANK() OVER (
        PARTITION BY customer_id
        ORDER BY amount DESC, payment_id
    ) AS payment_rank
FROM payment
ORDER BY customer_id, payment_rank;


/* ---- 9.3 Value functions: LAG, FIRST_VALUE, LAST_VALUE ---- */

-- 9.3.1 LAG(): compare each payment with the customer's previous payment
WITH payment_history AS (
    SELECT
        payment_id,
        customer_id,
        payment_date,
        amount,
        LAG(amount) OVER (
            PARTITION BY customer_id
            ORDER BY payment_date, payment_id
        ) AS previous_payment
    FROM payment
)
SELECT
    payment_id,
    customer_id,
    payment_date,
    amount,
    previous_payment,
    amount - previous_payment AS payment_difference
FROM payment_history;

-- 9.3.2 FIRST_VALUE(): each customer's highest payment next to every payment
SELECT
    payment_id,
    customer_id,
    amount,
    FIRST_VALUE(amount) OVER (
        PARTITION BY customer_id
        ORDER BY amount DESC
    ) AS highest_payment
FROM payment;

-- 9.3.3 LAST_VALUE(): each customer's lowest payment next to every payment
-- The frame must run to UNBOUNDED FOLLOWING, otherwise LAST_VALUE returns the current row
SELECT
    payment_id,
    customer_id,
    amount,
    LAST_VALUE(amount) OVER (
        PARTITION BY customer_id
        ORDER BY amount DESC
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND UNBOUNDED FOLLOWING
    ) AS lowest_payment
FROM payment;


/* ---- 9.4 Running totals ---- */

-- 9.4.1 Cumulative spending per customer over time
SELECT
    payment_id,
    customer_id,
    payment_date,
    amount,
    SUM(amount) OVER (
        PARTITION BY customer_id
        ORDER BY payment_date, payment_id
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    ) AS running_total
FROM payment;


/* ---- 9.5 Distribution functions: NTILE, PERCENT_RANK, CUME_DIST ---- */

-- 9.5.1 NTILE(4): split customers into spending quartiles (1 = top spenders)
WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_spent,
    NTILE(4) OVER (
        ORDER BY total_spent DESC
    ) AS spending_quartile
FROM customer_spending;

-- 9.5.2 PERCENT_RANK(): relative position of each customer by spending, as a percentage
WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_spent,
    ROUND((PERCENT_RANK() OVER (
        ORDER BY total_spent DESC
    ) * 100)::numeric, 2) AS percentage_rank
FROM customer_spending
ORDER BY total_spent DESC;

-- 9.5.3 CUME_DIST(): share of customers who spent this much or more
WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_spent,
    ROUND((CUME_DIST() OVER (
        ORDER BY total_spent DESC
    ))::numeric, 2) AS cumulative_distribution
FROM customer_spending
ORDER BY total_spent DESC;


/* ---- 9.6 Combining several window functions with a CTE ---- */

-- 9.6.1 Rank, quartile and top spend in one result
WITH customer_analysis AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(p.amount) AS total_spent,
        MAX(p.amount) AS highest_payment
    FROM customer AS c
    JOIN payment AS p
        ON c.customer_id = p.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)
SELECT
    customer_id,
    first_name,
    last_name,
    total_spent,
    highest_payment,
    RANK() OVER (
        ORDER BY total_spent DESC
    ) AS spending_rank,
    NTILE(4) OVER (
        ORDER BY total_spent DESC
    ) AS spending_quartile,
    FIRST_VALUE(total_spent) OVER (
        ORDER BY total_spent DESC
    ) AS highest_customer_spending
FROM customer_analysis
ORDER BY total_spent DESC;


/* =============================================================================
   10. CONDITIONAL AGGREGATION (CASE AND FILTER)
   Split one aggregate into several, based on a condition.
   ============================================================================= */

-- 10.1 CASE inside aggregates: high-value (> 5) vs low-value (<= 5) payments, overall
-- COUNT ignores NULLs, so a CASE with no ELSE counts only the matching rows
SELECT
    SUM(amount) AS total_revenue,
    SUM(CASE WHEN amount > 5  THEN amount ELSE 0 END) AS high_value_revenue,
    SUM(CASE WHEN amount <= 5 THEN amount ELSE 0 END) AS low_value_revenue,
    COUNT(CASE WHEN amount > 5  THEN 1 END)           AS high_value_payments,
    COUNT(CASE WHEN amount <= 5 THEN 1 END)           AS low_value_payments
FROM payment;

-- 10.2 PostgreSQL FILTER clause: the same split per customer, with percentages
-- FILTER is a shorter PostgreSQL alternative to CASE inside an aggregate
SELECT
    customer_id,
    COUNT(*)                                    AS total_payments,
    SUM(amount)                                 AS total_revenue,
    SUM(amount) FILTER (WHERE amount > 5)       AS high_value_revenue,
    SUM(amount) FILTER (WHERE amount <= 5)      AS low_value_revenue,
    COUNT(*)    FILTER (WHERE amount > 5)       AS high_value_payments,
    COUNT(*)    FILTER (WHERE amount <= 5)      AS low_value_payments,
    ROUND(
        COUNT(*) FILTER (WHERE amount > 5)::numeric
        / NULLIF(COUNT(*), 0) * 100, 2
    ) AS high_value_percentage,
    ROUND(
        COUNT(*) FILTER (WHERE amount <= 5)::numeric
        / NULLIF(COUNT(*), 0) * 100, 2
    ) AS low_value_percentage
FROM payment
GROUP BY customer_id
ORDER BY total_revenue DESC;


/* =============================================================================
   11. DATE-BASED BUSINESS ANALYSIS
   DATE_TRUNC('unit', column) rounds a date down to the start of the month, day, etc.
   ============================================================================= */

-- 11.1 Monthly revenue analysis
SELECT
    DATE_TRUNC('month', payment_date)::date AS payment_month,
    COUNT(*)                AS total_transactions,
    SUM(amount)             AS total_revenue,
    ROUND(AVG(amount), 2)   AS average_payment,
    MAX(amount)             AS highest_payment,
    MIN(amount)             AS lowest_payment
FROM payment
GROUP BY DATE_TRUNC('month', payment_date)
ORDER BY payment_month;

-- 11.2 Month-over-month revenue comparison (difference and % growth)
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', payment_date)::date AS payment_month,
        SUM(amount) AS total_revenue
    FROM payment
    GROUP BY DATE_TRUNC('month', payment_date)
),
revenue_comparison AS (
    SELECT
        payment_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY payment_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    payment_month,
    total_revenue,
    previous_month_revenue,
    total_revenue - previous_month_revenue AS revenue_difference,
    ROUND(
        (total_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100, 2
    ) AS mom_growth_percentage
FROM revenue_comparison
ORDER BY payment_month;

-- 11.3 Seven-day rolling average of daily revenue
WITH daily_revenue AS (
    SELECT
        DATE_TRUNC('day', payment_date)::date AS payment_day,
        COUNT(*)    AS daily_transactions,
        SUM(amount) AS total_revenue
    FROM payment
    GROUP BY DATE_TRUNC('day', payment_date)
)
SELECT
    payment_day,
    daily_transactions,
    total_revenue,
    ROUND(
        AVG(total_revenue) OVER (
            ORDER BY payment_day
            ROWS BETWEEN 6 PRECEDING
                     AND CURRENT ROW
        ), 2
    ) AS seven_day_rolling_average
FROM daily_revenue
ORDER BY payment_day;


/* =============================================================================
   12. MINI PROJECTS
   ============================================================================= */

/* =============================================================================
   12.1 MINI PROJECT 1: CUSTOMER SPENDING REPORT
   Combines a CTE, a JOIN, CASE segmentation, ORDER BY and LIMIT.
   Segments: VIP (> 150), Premium (>= 100), Regular (< 100)
   ============================================================================= */

WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(amount) AS total_spent
    FROM payment
    GROUP BY customer_id
)
SELECT
    cs.customer_id,
    c.first_name,
    c.last_name,
    cs.total_spent,
    CASE
        WHEN cs.total_spent > 150  THEN 'VIP'
        WHEN cs.total_spent >= 100 THEN 'Premium'
        ELSE 'Regular'
    END AS customer_segment
FROM customer_spending AS cs
JOIN customer AS c
    ON cs.customer_id = c.customer_id
ORDER BY cs.total_spent DESC
LIMIT 15;


/* =============================================================================
   12.2 MINI PROJECT 2: CUSTOMER SPENDING ANALYSIS (WINDOW FUNCTIONS)
   Combines a CTE, a JOIN, aggregates, ranking, quartiles, percent rank and CASE.
   Segments: VIP (> 150), Premium (>= 100), Regular (< 100)
   ============================================================================= */

WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COUNT(p.payment_id)     AS total_payments,
        SUM(p.amount)           AS total_spent,
        ROUND(AVG(p.amount), 2) AS average_payment,
        MIN(p.amount)           AS lowest_payment,
        MAX(p.amount)           AS highest_payment
    FROM payment AS p
    JOIN customer AS c
        ON p.customer_id = c.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)
SELECT
    customer_id,
    first_name,
    last_name,
    total_payments,
    total_spent,
    average_payment,
    lowest_payment,
    highest_payment,
    RANK() OVER (
        ORDER BY total_spent DESC
    ) AS spending_rank,
    NTILE(4) OVER (
        ORDER BY total_spent DESC
    ) AS spending_quartile,
    ROUND((PERCENT_RANK() OVER (
        ORDER BY total_spent DESC
    ) * 100)::numeric, 2) AS percentage_ranking,
    CASE
        WHEN total_spent > 150  THEN 'VIP'
        WHEN total_spent >= 100 THEN 'Premium'
        ELSE 'Regular'
    END AS customer_segment
FROM customer_spending
ORDER BY total_spent DESC;


/* =============================================================================
   12.3 MINI PROJECT 3: MONTHLY BUSINESS PERFORMANCE REPORT
   Combines DATE_TRUNC, FILTER, LAG, NULLIF and a multi-step CTE.
   High value = payment above 5, low value = payment of 5 or less.
   ============================================================================= */

WITH monthly_performance AS (
    SELECT
        DATE_TRUNC('month', payment_date)::date AS payment_month,
        COUNT(payment_id)                       AS total_transactions,
        SUM(amount)                             AS total_revenue,
        ROUND(AVG(amount), 2)                   AS average_payment,
        COUNT(*)    FILTER (WHERE amount > 5)   AS high_value_transactions,
        SUM(amount) FILTER (WHERE amount > 5)   AS high_value_revenue,
        COUNT(*)    FILTER (WHERE amount <= 5)  AS low_value_transactions,
        SUM(amount) FILTER (WHERE amount <= 5)  AS low_value_revenue
    FROM payment
    GROUP BY DATE_TRUNC('month', payment_date)
),
with_previous AS (
    SELECT
        *,
        LAG(total_revenue) OVER (
            ORDER BY payment_month
        ) AS previous_month_revenue
    FROM monthly_performance
)
SELECT
    payment_month,
    total_revenue,
    total_transactions,
    average_payment,
    high_value_transactions,
    high_value_revenue,
    low_value_transactions,
    low_value_revenue,
    previous_month_revenue,
    total_revenue - previous_month_revenue AS revenue_difference,
    ROUND(
        (total_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100, 2
    ) AS mom_growth_percentage
FROM with_previous
ORDER BY payment_month;
