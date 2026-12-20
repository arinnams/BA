-- Before the analysis: is the data complete and correct?


-- A. How many guests have empty cells?
-- COUNT(*) counts all rows. COUNT(gender) skips empty cells.
SELECT COUNT(*)                    AS all_guests,
       COUNT(*) - COUNT(gender)    AS no_gender,
       COUNT(*) - COUNT(age_group) AS no_age
FROM guests;


-- B. What type are the guests without gender?
SELECT guest_type, COUNT(*) AS guests
FROM guests
WHERE gender IS NULL
GROUP BY guest_type;


-- C. Where is the dish name or the dish type empty?
-- For the buffet it is normal: a guest takes many different things.
SELECT menu_line,
       COUNT(*)                    AS menu_rows,
       COUNT(*) - COUNT(dish_name) AS no_dish_name,
       COUNT(*) - COUNT(dish_type) AS no_dish_type
FROM menu
GROUP BY menu_line
ORDER BY menu_line;


-- D. Duplicates: is one receipt saved two times?
-- 8 receipts are there twice, with two different guest numbers.
SELECT receipt_number,
       COUNT(*)        AS times,
       MIN(guest_id)   AS guest_1,
       MAX(guest_id)   AS guest_2,
       MIN(total_paid) AS total_paid
FROM sales
GROUP BY receipt_number
HAVING COUNT(*) > 1
ORDER BY receipt_number;


-- E. Does one guest have two rows on the same day?
SELECT s.guest_id, m.day_date, COUNT(*) AS lunches
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id
GROUP BY s.guest_id, m.day_date
HAVING COUNT(*) > 1;


-- F. Is any bill smaller than the meal? Is any price zero? We want to see 0.
SELECT COUNT(*) AS wrong_money
FROM sales
WHERE total_paid < meal_price
   OR meal_price <= 0;


-- G. Which 5 bills are the biggest? Do they look real?
SELECT s.sale_id, m.menu_line, s.meal_price, s.total_paid
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id
ORDER BY s.total_paid DESC
LIMIT 5;
