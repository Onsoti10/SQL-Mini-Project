--5 Most Important Aggregate Functions: COUNT, SUM, AVG, MAX, MIN.

--Total number of films
SELECT COUNT(*) AS total_films 
FROM film;

--Average movie length
SELECT AVG(length) AS avg_movie_length
FROM film;
--Find the highest rental rate
SELECT MAX(rental_rate) AS highest_rental_rate
FROM film;

--Total revenue earned
SELECT SUM(amount) AS total_revenue
FROM payment;

--Average customer payment
SELECT AVG(amount) AS avg_payment
FROM payment;

--Highest payment made
SELECT MAX(amount) AS highest_payment
FROM payment;
--Count all payments, Find total revenue, Find average payment, Find highest payment, Find lowest payment
SELECT	
	COUNT(*) AS total_payments,
	SUM(amount) AS total_revenue,
	AVG(amount) AS avg_payment,
	MAX(amount) AS max_payment,
	MIN(amount) AS min_payment
FROM payment;

--Count films, Find average rental rate, Find longest movie, Find shortest movie, Find average movie length
SELECT 
	COUNT(*) AS total_films,
	MAX(length) AS longest_film,
	MIN(length) AS shortest_film,
	ROUND(AVG(rental_rate),2) AS avg_rental_rate,
	ROUND(AVG(length),2) AS avg_length
FROM film;

--Aggregate Functions + WHERE Clause
--Find average payments above 4
SELECT AVG(amount) AS avg_amount
FROM payment 
WHERE amount > 4;

--Count payments above 5
SELECT COUNT(*)
FROM payment
WHERE amount > 5;

--Count PG-rated movies

SELECT COUNT(*)
FROM film
WHERE rating = 'PG';


--GROUP BY Clause, ORDER BY Clause, LIMIT Clause
--Cheapest movie rental
SELECT 
	film_id, 
	title, 
	MIN (rental_rate) AS cheapest_reantal_rate
FROM film
GROUP BY film_id
ORDER BY cheapest_reantal_rate;

--Total spending by each customer 
SELECT 
	p.customer_id, 
	c.first_name,
	c.last_name,
	SUM(p.amount) AS total_spent
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
JOIN rental AS r
	ON p.rental_id = r.rental_id
GROUP BY 
	p.customer_id,
	c.first_name,
	c.last_name
ORDER BY total_spent DESC;	

--Find the 10 most popular movies (the ones with the most rentals)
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

--Find the least 10 popular movies (the ones with the fewest rentals)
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

--How many payments has each customer made?
SELECT
    p.customer_id, 
	c.first_name,
	c.last_name,
    COUNT(*) AS total_payments
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
JOIN rental AS r
	ON p.rental_id = r.rental_id	
GROUP BY 
	p.customer_id,
	c.first_name,
	c.last_name
ORDER BY total_payments DESC;

--AVG payment amount by customer
SELECT	
	p.customer_id, 
	c.first_name,
	c.last_name,
	AVG(amount) AS avg_payment
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
GROUP BY 
	p.customer_id,
	c.first_name,
	c.last_name
ORDER BY avg_payment DESC;

--Count films per rating
SELECT 
	rating, 
	COUNT(*) AS total_films	
FROM film
GROUP BY rating
ORDER BY total_films DESC;

--Count films per category
SELECT	
	c.name AS category_name, 
	COUNT(*) AS total_films
FROM film AS f
JOIN film_category AS fc 
	ON f.film_id = fc.film_id
JOIN category AS c 
	ON fc.category_id = c.category_id
GROUP BY c.name
HAVING COUNT(*) > 100
ORDER BY total_films DESC;

--Category with most revenue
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

--Average movie length per rating
SELECT 
	rating, 
	AVG(length) AS avg_length	
FROM film
GROUP BY rating	
ORDER BY avg_length DESC;

--Average rental rate per rating
SELECT 
	rating, 
	AVG(rental_rate) AS avg_rental_rate
FROM film
GROUP BY rating
ORDER BY avg_rental_rate DESC;

--Count movies by rental rate
SELECT 
	rental_rate, 
	COUNT(*) AS total_films
FROM film
GROUP BY rental_rate
ORDER BY total_films DESC;

--Count rentals per customer
SELECT 
	p.customer_id, 
	c.first_name,
	c.last_name,
	COUNT(*) AS total_rentals
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
JOIN rental AS r
	ON p.rental_id = r.rental_id
GROUP BY
	p.customer_id,
	c.first_name,
	c.last_name
ORDER BY total_rentals DESC;	

--Count rentals per staff member
SELECT 
	s.staff_id, 
	s.first_name,
	s.last_name,
	COUNT(*) AS total_rentals
FROM payment AS p
JOIN staff AS s
	ON p.staff_id = s.staff_id
JOIN rental AS r
	ON p.rental_id = r.rental_id
GROUP BY
	s.staff_id,
	s.first_name,
	s.last_name
ORDER BY total_rentals DESC;

--Show most active customers
SELECT 
	p.customer_id, 
	c.first_name,
	c.last_name,
	COUNT(*) AS total_rentals
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
JOIN rental AS r
	ON p.rental_id = r.rental_id
GROUP BY
	p.customer_id,
	c.first_name,
	c.last_name
ORDER BY total_rentals DESC
LIMIT 10;	

--HAVING Clause. 
--Find high-value customers who spent over $150
SELECT 
	p.customer_id, 
	c.first_name,
	c.last_name,
	SUM(p.amount) AS total_spent
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
GROUP BY 
	p.customer_id,
	c.first_name,
	c.last_name
HAVING SUM(p.amount) > 150
ORDER BY total_spent DESC
LIMIT 10;

--Customers with more than 25 payments
SELECT 
	p.customer_id, 
	c.first_name,
	c.last_name,
	COUNT(*) AS total_payments	
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
GROUP BY
	p.customer_id,
	c.first_name,
	c.last_name
HAVING COUNT(*) > 25
ORDER BY total_payments DESC;

--Customers whose average payment exceeds 4
SELECT 
	p.customer_id, 
	c.first_name,
	c.last_name,
	ROUND(AVG(p.amount), 2) AS avg_payment	
FROM payment AS p
JOIN customer AS c	
	ON p.customer_id = c.customer_id		
GROUP BY
	p.customer_id,	
	c.first_name,
	c.last_name
HAVING AVG(p.amount) > 4
ORDER BY avg_payment DESC;

--Ratings with more than 200 movies
SELECT 
	rating, 
	COUNT(*) AS total_films	
FROM film
GROUP BY rating
HAVING COUNT(*) > 200
ORDER BY total_films DESC;

--Ratings with average rental rate above 3
SELECT 
	rating, 
	ROUND(AVG(rental_rate), 2) AS avg_rental_rate
FROM film
GROUP BY rating
HAVING AVG(rental_rate) > 3
ORDER BY avg_rental_rate DESC;

--Which films are rented most frequently?
SELECT 
	f.title, 
	COUNT(r.rental_id) AS rental_count	
FROM rental AS r
JOIN inventory AS i 
	ON r.inventory_id = i.inventory_id
JOIN film AS f
	ON i.film_id = f.film_id
GROUP BY f.title
ORDER BY rental_count DESC;

--Actors with the most films and their category of films (e.g., Action, Comedy, Drama)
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


--Which customers have never made a payment?
SELECT 
	c.customer_id, 
	c.first_name,
	c.last_name	
FROM customer AS c
LEFT JOIN payment AS p
	ON c.customer_id = p.customer_id
WHERE p.payment_id IS NULL
ORDER BY c.last_name, c.first_name;	

--Subqueries
--Find customers who have spent more than the average payment amount
SELECT
	p.customer_id, 
	c.first_name,
	c.last_name,
	ROUND(SUM(p.amount), 2) AS total_spent	
FROM payment AS p
JOIN customer AS c
	ON p.customer_id = c.customer_id
GROUP BY p.customer_id, c.first_name, c.last_name
HAVING SUM(p.amount) > (
	-- Subquery calculates the average of customer lifetime totals
	SELECT AVG(customer_total) 
	FROM (
		SELECT SUM(amount) AS customer_total 
		FROM payment 
		GROUP BY customer_id
	) AS sub
)
ORDER BY total_spent DESC;

--CASE Statements 
--Classify payments as: High (≥ 7), Low (< 7)
SELECT
    CASE
        WHEN amount >= 7 THEN 'High'
        ELSE 'Low'
    END AS payment_level,
    COUNT(*) AS total_payments
FROM payment
GROUP BY payment_level;

--Classify payments as: High (≥ 7), Low (< 7)
SELECT
	payment_id,
	amount,
    	CASE
        	WHEN amount >= 7 THEN 'High'
        	ELSE 'Low'
    	END AS payment_level
FROM payment
;

--Classify movies as: Long (≥ 120 minutes), Short (< 120 minutes)
SELECT
	film_id,
	title,
	length,
		CASE
			WHEN length >= 120 THEN 'Long'
			ELSE 'Short'
		END AS movie_watch_time
FROM film;

--Classify rental rates as: Premium (≥ 4), Standard (≥ 2), Budget (< 2)
SELECT
	film_id,
	title,
	rental_rate,
		CASE
			WHEN rental_rate >= 4 THEN 'Premium'
			WHEN rental_rate >= 2 THEN 'Standard'
			ELSE 'Budget'
		END AS movie_category
FROM film;

--Classify customers based on total spending: VIP (≥ 170), Premium (≥ 130), Regular (< 130)
SELECT
    c.customer_id,
	c.first_name,
	c.last_name,
	COUNT(*) AS total_payments,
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

--Find the percentage of late returns for each movie genre	
SELECT 
    c.name AS genre,
    COUNT(r.rental_id) AS total_rentals,
    SUM(CASE WHEN EXTRACT(DAY FROM (r.return_date - r.rental_date)) > f.rental_duration THEN 1 ELSE 0 END) AS late_rentals,
    ROUND(
        100.0 * SUM(CASE WHEN EXTRACT(DAY FROM (r.return_date - r.rental_date)) > f.rental_duration THEN 1 ELSE 0 END) 
        / COUNT(r.rental_id), 2
    ) AS late_return_rate_percentage
FROM rental r
JOIN inventory i ON r.inventory_id = i.inventory_id
JOIN film f ON i.film_id = f.film_id
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category c ON fc.category_id = c.category_id
WHERE r.return_date IS NOT NULL  -- Exclude active rentals that haven't been returned yet
GROUP BY c.name
ORDER BY late_return_rate_percentage DESC;

--CTEs
--(Common Table Expressions) to find churned customers based on their last rental date 

WITH customer_latest_rental AS (
    -- Find the last time each customer rented a movie
    SELECT 
        customer_id,
        MAX(rental_date) AS last_rental_date
    FROM rental
    GROUP BY customer_id
),
anchor_date AS (
    -- Find the latest rental date in the entire dataset
    SELECT MAX(rental_date) AS max_date FROM rental
)
SELECT 
    COUNT(CASE WHEN last_rental_date < max_date - INTERVAL '10 days' THEN 1 END) AS churned_10_days,
    COUNT(CASE WHEN last_rental_date < max_date - INTERVAL '20 days' THEN 1 END) AS churned_20_days,
    COUNT(CASE WHEN last_rental_date < max_date - INTERVAL '30 days' THEN 1 END) AS churned_30_days
FROM customer_latest_rental, anchor_date;

--Classify payments into categories based on their total amount and count the number of customers in each category
WITH categorized_payments AS (
    SELECT 
        payment_id,
        SUM(amount) AS total_amount, 
        CASE
            WHEN SUM(amount) >= 7 THEN 'High Value'
            WHEN SUM(amount) >= 4 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS payment_category
    FROM payment
    GROUP BY payment_id
)
SELECT 
    payment_category,
    COUNT(payment_id) AS customer_count
FROM categorized_payments
GROUP BY payment_category;


