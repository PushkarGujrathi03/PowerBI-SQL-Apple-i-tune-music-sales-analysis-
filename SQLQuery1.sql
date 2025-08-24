--creting DataBase for project
create database Apple_Itune_Project

--Here, all tables are imported in Apple_Itune_Project Database
-- Now we will solve all the Problems given in the Problem set 

--Q1. Who is the senior most employee based on job title?SELECT TOP 1 first_name, last_name, Title FROM [dbo].[employee]ORDER BY levels DESC;-- Q2. Which countries have the most Invoices?--Gives Total invoices per countrySELECT billing_country, COUNT(*)[Total_Invoice]FROM invoiceGROUP BY Billing_countryORDER BY Total_Invoice DESC;-- Q3. What are top 3 values of total invoice?SELECT TOP 3 TotalFROM invoiceORDER BY Total DESC;-- Q4. Which city has the best customers? We would like to throw a promotional Music --     Festival in the city we made the most money. -- Write a query that returns one city that has the highest sum of invoice totals. --     Return both the city name & sum of all invoice totals.SELECT TOP 1 billing_city, SUM(Total) AS InvoiceTotal
FROM Invoice
GROUP BY billing_city
ORDER BY InvoiceTotal DESC;-- Q5. Who is the best customer? The customer who has spent the most money will be --     declared the best customer. SELECT TOP 1 c.Customer_Id, c.First_Name, c.last_name, SUM(i.Total) AS TotalSpent
FROM Customer c
JOIN Invoice i ON c.Customer_Id = i.customer_id
GROUP BY c.Customer_Id, c.First_Name, c.last_name
ORDER BY TotalSpent DESC;
-- Q6. Write a query to return the email, first name, last name, & Genre of all Rock Music -- listeners. Return your list ordered alphabetically by email starting with A --     It could be possible By combining 5 tables Customer, Invoice, invoice_line, Track, GenreSELECT DISTINCT c.Email, c.first_name, c.last_name, g.Name AS Genre
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
JOIN invoice_line il ON i.invoice_id = il.Invoice_Id
JOIN Track t ON il.track_id = t.track_id
JOIN Genre g ON t.genre_id = g.genre_id
WHERE g.Name = 'Rock'
ORDER BY c.Email;


-- Q7. Let's invite the artists who have written the most rock music in our dataset. -- Write a query that returns the Artist name and total track count of the top 10 rock bands.--     Fro tnis we have to combine 4 tables Artist, Album, Track , Genre

SELECT TOP 10 ar.Name[ArtistName], COUNT(t.track_id) AS Track_Count
FROM Artist ar
JOIN Album al ON ar.artist_id = al.artist_id
JOIN Track t ON al.album_id = t.album_id
JOIN Genre g ON t.genre_id = g.genre_id
WHERE g.Name = 'Rock'
GROUP BY ar.Name
ORDER BY Track_Count DESC;

-- Q8. Return all the track names that have a song length longer than the average song length. -- Return the Name and Milliseconds for each track. Order by the song length with the --     longest songs listed first.
SELECT Name, Milliseconds 
FROM track
WHERE milliseconds>(SELECT AVG(Milliseconds) FROM track)
ORDER BY milliseconds DESC;


-- Q9. Find how much amount spent by each customer on artists. Write a query to return the -- customer name, artist name, and total spent.-- TO find this we have to merge 6 tables (Customer, Invoice, Invoice_Line, Track, Album, Artist)SELECT c.customer_id, c.first_name, c.last_name, ar.Name AS ArtistName,
SUM(il.Unit_Price * il.Quantity) AS TotalSpent
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN Track t ON il.track_id = t.track_id
JOIN Album al ON t.album_id = al.album_id
JOIN Artist ar ON al.artist_id = ar.artist_id
GROUP BY c.customer_id, c.first_name, c.last_name, ar.Name
ORDER BY TotalSpent DESC;

-- Q10. We want to find out the most popular music Genre for each country. -- We determine the most popular genre as the genre with the highest amount of purchases. -- Write a query that returns each country along with the top Genre. For countries where the maximum number --      of purchases is shared return all Genres.WITH GenrePopularity AS (
    SELECT c.Country, g.Name AS GenreName, COUNT(il.invoice_line_id) AS Purchases,
           RANK() OVER (PARTITION BY c.Country ORDER BY COUNT(il.Invoice_Line_Id) DESC) AS RankByCountry
    FROM Customer c
    JOIN Invoice i ON c.customer_id = i.customer_id
    JOIN Invoice_Line il ON i.invoice_id = il.invoice_id
    JOIN Track t ON il.track_id = t.track_id
    JOIN Genre g ON t.genre_id = g.genre_id
    GROUP BY c.Country, g.Name
)
SELECT Country, GenreName, Purchases
FROM GenrePopularity
WHERE RankByCountry = 1
ORDER BY Country;

-- Q11. Write a query that determines the customer that has spent the most on music for each country. --      Write a query that returns the country along with the top customer and how much they spent. --      For countries where the top amount spent is shared, provide all customers who spent this amount.WITH CustomerSpending AS (
    SELECT c.Country, c.customer_id, c.first_name, c.last_name, SUM(i.Total) AS Total_Spent,
           RANK() OVER (PARTITION BY c.Country ORDER BY SUM(i.Total) DESC) AS Rank_By_Country
    FROM Customer c
    JOIN Invoice i ON c.customer_id = i.customer_id
    GROUP BY c.Country, c.customer_id, c.first_name, c.last_name
)
SELECT Country, first_name, last_name, Total_Spent
FROM CustomerSpending
WHERE Rank_By_Country = 1
ORDER BY Country;

-- Q12. Who are the most popular artists?SELECT TOP 10 ar.Name AS ArtistName, SUM(il.unit_price * il.Quantity) AS Revenue
FROM Artist ar
JOIN Album al ON ar.artist_id = al.artist_id
JOIN Track t ON al.album_id = t.album_id
JOIN invoice_line il ON t.track_id = il.track_id
GROUP BY ar.Name
ORDER BY Revenue DESC;


-- Q13. Which is the most popular song?SELECT TOP 1 t.Name AS TrackName, SUM(il.Quantity) AS Purchases
FROM Track t
JOIN invoice_line il ON t.track_id = il.track_id
GROUP BY t.Name
ORDER BY Purchases DESC;

-- Q14. What are the average prices of different types of music?SELECT g.Name AS Genre, AVG(t.unit_price) AS AvgPrice
FROM Track t
JOIN Genre g ON t.genre_id = g.genre_id
GROUP BY g.Name
ORDER BY AvgPrice DESC;

-- Q15. What are the most popular countries for music purchases?SELECT billing_country, COUNT(*) AS TotalPurchases
FROM Invoice
GROUP BY billing_country
ORDER BY TotalPurchases DESC;