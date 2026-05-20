--5 Most Important Aggregate Functions COUNT, SUM, AVG, MAX, MIN.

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
	AVG(rental_rate) AS avg_rental_rate,
	MAX(length) AS longest_film,
	MIN(length) AS shortest_film,
	AVG(length) AS avg_length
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
ORDER BY total_films DESC;

--category with most revenue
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

--