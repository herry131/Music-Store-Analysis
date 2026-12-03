--Who is the senior most employee based on job title?

SELECT TOP 1 Title, Last_name, First_name
FROM Employee
ORDER BY Levels DESC;

--Which countries have the most invoices?

SELECT COUNT(*) AS c, Billing_country 
FROM Invoice
GROUP BY Billing_country
ORDER BY c DESC

--What are top 3 values of total invoice?

SELECT TOP 3 Total 
FROM Invoice
ORDER BY Total DESC

--Which city has the best customers? We would like to throw a promotional Music Festival in the city we made the most money. 
--Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals.

SELECT TOP 1 Billing_city,SUM(Total) AS Invoice_total
FROM Invoice
GROUP BY Billing_city
ORDER BY Invoice_total DESC

--Who is the best customer? The customer who has spent the most money will be declared the best customer. 
--Write a query that returns the person who has spent the most money.

SELECT TOP 1
    Customer.Customer_id,
    Customer.First_name,
    Customer.Last_name,
    SUM(Invoice.Total) AS Total
FROM Customer
JOIN Invoice
    ON Customer.Customer_id = Invoice.Customer_id
GROUP BY
    Customer.Customer_id,
    Customer.First_name,
    Customer.Last_name
ORDER BY Total DESC;

--Write query to return the email, first name, last name, & Genre of all Rock Music listeners. 
--Return your list ordered alphabetically by email starting with A.

SELECT DISTINCT
    Customer.Email,
    Customer.First_name,
    Customer.Last_name
FROM Customer
JOIN Invoice
    ON Customer.Customer_id = Invoice.Customer_id
JOIN Invoice_line
    ON Invoice.Invoice_id = Invoice_line.Invoice_id
WHERE Invoice_line.Track_id IN
(
    SELECT Track.Track_id
    FROM Track
    JOIN Genre
        ON Track.Genre_id = Genre.Genre_id
    WHERE Genre.name LIKE 'Rock'
)
ORDER BY Customer.Email;

--Let's invite the artists who have written the most rock music in our dataset. 
--Write a query that returns the artist name and total track count of the top 10 rock bands.

SELECT TOP 10
    Artist.Artist_id,
    Artist.Name,
    COUNT(Track.Track_id) AS Number_of_songs
FROM Track
JOIN Album
    ON Album.Album_id = Track.Album_id
JOIN Artist
    ON Artist.Artist_id = Album.Artist_id
JOIN Genre
    ON Genre.Genre_id = Track.Genre_id
WHERE Genre.name = 'Rock'
GROUP BY
    Artist.Artist_id,
    Artist.name
ORDER BY number_of_songs DESC;

--Return all the track names that have a song length longer than the average song length. 
--Return the name and milliseconds for each track. Order by the song length with the longest songs listed first.

SELECT
    Name,
    Milliseconds
FROM Track
WHERE Milliseconds > (
    SELECT AVG(Milliseconds)
    FROM Track
)
ORDER BY Milliseconds DESC;

--Find how much amount spent by each customer on artists? 
--Write a query to return customer name, artist name and total spent.

WITH best_selling_artist AS
(
    SELECT TOP 1
        Artist.Artist_id,
        Artist.name AS Artist_name,
        SUM(Invoice_line.Unit_price * Invoice_line.Quantity) AS Total_sales
    FROM Invoice_line
    JOIN Track
        ON Track.Track_id = Invoice_line.Track_id
    JOIN Album
        ON Album.Album_id = Track.Album_id
    JOIN Artist
        ON Artist.Artist_id = Album.Artist_id
    GROUP BY
        Artist.Artist_id,
        Artist.name
    ORDER BY Total_sales DESC
)

SELECT
    c.Customer_id,
    c.First_name,
    c.Last_name,
    bsa.Artist_name,
    SUM(il.Unit_price * il.Quantity) AS Amount_spent
FROM Invoice i
JOIN Customer c
    ON c.Customer_id = i.Customer_id
JOIN Invoice_line il
    ON il.Invoice_id = i.Invoice_id
JOIN Track t
    ON t.Track_id = il.Track_id
JOIN Album alb
    ON alb.Album_id = t.Album_id
JOIN best_selling_artist bsa
    ON bsa.Artist_id = alb.Artist_id
GROUP BY
    c.Customer_id,
    c.First_name,
    c.Last_name,
    bsa.Artist_name
ORDER BY Amount_spent DESC;

--We want to find out the most popular music Genre for each country. 
--We determine the most popular genre as the genre with the highest amount of purchases. Write a query that returns each country along with the top genre. 
--For countries where the maximum number of purchases is shared return all genres.

WITH popular_genre AS
(
    SELECT
        COUNT(Invoice_line.Quantity) AS Purchases,
        Customer.Country,
        Genre.Name,
        Genre.Genre_id,

        ROW_NUMBER() OVER
        (
            PARTITION BY Customer.Country
            ORDER BY COUNT(Invoice_line.Quantity) DESC
        ) AS RowNo

    FROM Invoice_line

    JOIN Invoice
        ON Invoice.Invoice_id = Invoice_line.Invoice_id

    JOIN Customer
        ON Customer.Customer_id = Invoice.Customer_id

    JOIN Track
        ON Track.Track_id = Invoice_line.Track_id

    JOIN Genre
        ON Genre.Genre_id = Track.Genre_id

    GROUP BY
        Customer.Country,
        Genre.Name,
        Genre.Genre_id
)

SELECT *
FROM popular_genre
WHERE RowNo <= 1
ORDER BY Country ASC, purchases DESC;

--Write a query that determines the customer that has spent the most on music for each country. 
--Write a query that returns the country along with the top customer and how much they spent. 
--For countries where the top amount spent is shared, provide all customers who spent this amount.

WITH customer_with_country AS
(
    SELECT
        Customer.Customer_id,
        Customer.First_name,
        Customer.Last_name,
        Invoice.Billing_country,
        SUM(Invoice.Total) AS Total_spending,

        ROW_NUMBER() OVER
        (
            PARTITION BY Invoice.Billing_country
            ORDER BY SUM(Invoice.Total) DESC
        ) AS RowNo

    FROM Invoice

    JOIN Customer
        ON Customer.Customer_id = Invoice.Customer_id

    GROUP BY
        Customer.Customer_id,
        Customer.First_name,
        Customer.Last_name,
        Invoice.Billing_country
)

SELECT *
FROM Customer_with_country
WHERE RowNo <= 1
ORDER BY Billing_country ASC, Total_spending DESC;