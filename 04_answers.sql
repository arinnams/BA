-- Answers to the 7 questions of the canteen manager.
-- All money is in Swiss francs. COUNT(*) from sales is the number of lunches.


-- Q1. Which canteen earns more money, and why?
SELECT m.canteen,
       COUNT(*)                     AS lunches,
       COUNT(DISTINCT s.guest_id)   AS guests,
       ROUND(SUM(s.total_paid))     AS revenue,
       ROUND(AVG(s.total_paid), 2)  AS average_bill
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id
GROUP BY m.canteen
ORDER BY revenue DESC;


-- Q2. Which menu line brings the most money? Does the expensive line work well?
SELECT m.menu_line,
       COUNT(*)                     AS lunches,
       ROUND(AVG(s.meal_price), 2)  AS average_price,
       ROUND(SUM(s.total_paid))     AS revenue,
       ROUND(100 * SUM(s.total_paid) / (SELECT SUM(total_paid) FROM sales), 1) AS revenue_pct
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id
GROUP BY m.menu_line
ORDER BY revenue DESC;


-- Q3. What are the 3 favourite dishes in each canteen?
-- Dishes were on the menu on a different number of days, so we compare lunches per day.
-- "Second dish" is a small extra offer on most days. It is not fair to compare it
-- with the main dishes, so we leave it out.
WITH dishes AS (
    SELECT m.canteen,
           m.dish_name,
           COUNT(DISTINCT m.day_date) AS days_on_menu,
           ROUND(1.0 * COUNT(*) / COUNT(DISTINCT m.day_date), 1) AS lunches_per_day
    FROM sales s
    JOIN menu m ON m.menu_id = s.menu_id
    WHERE m.dish_name IS NOT NULL
      AND m.menu_line <> 'Second dish'
    GROUP BY m.canteen, m.dish_name
),
places AS (
    SELECT canteen,
           dish_name,
           days_on_menu,
           lunches_per_day,
           RANK() OVER (PARTITION BY canteen ORDER BY lunches_per_day DESC) AS place
    FROM dishes
)
SELECT canteen, place, dish_name, days_on_menu, lunches_per_day
FROM places
WHERE place <= 3
ORDER BY canteen, place;


-- Q4. Who is the better guest for us: a student or a staff member?
SELECT g.guest_type,
       COUNT(DISTINCT g.guest_id)   AS guests,
       COUNT(*)                     AS lunches,
       ROUND(1.0 * COUNT(*) / COUNT(DISTINCT g.guest_id), 1)    AS lunches_per_guest,
       ROUND(AVG(s.total_paid), 2)                              AS average_bill,
       ROUND(SUM(s.total_paid) / COUNT(DISTINCT g.guest_id), 1) AS money_per_guest,
       ROUND(100 * SUM(s.total_paid) / (SELECT SUM(total_paid) FROM sales), 1) AS revenue_pct
FROM sales s
JOIN guests g ON g.guest_id = s.guest_id
GROUP BY g.guest_type
ORDER BY money_per_guest DESC;


-- Q5. Do women and men choose different food?
SELECT m.dish_type,
       SUM(CASE WHEN g.gender = 'F' THEN 1 ELSE 0 END) AS women,
       SUM(CASE WHEN g.gender = 'M' THEN 1 ELSE 0 END) AS men,
       ROUND(100.0 * SUM(CASE WHEN g.gender = 'F' THEN 1 ELSE 0 END) / COUNT(*), 1) AS women_pct
FROM sales s
JOIN guests g ON g.guest_id = s.guest_id
JOIN menu m   ON m.menu_id = s.menu_id
WHERE g.gender IS NOT NULL
  AND m.dish_type IS NOT NULL
GROUP BY m.dish_type
ORDER BY women_pct DESC;


-- Q6. If we cook more meat-free dishes, do we lose guests and money?
-- The canteens tried it: 6 weeks with the usual menu and 6 weeks with more meat-free dishes.
SELECT m.canteen,
       d.week_type,
       COUNT(*)                    AS lunches,
       SUM(CASE WHEN m.dish_type IN ('Vegetarian', 'Vegan') THEN 1 ELSE 0 END) AS meat_free_lunches,
       COUNT(DISTINCT s.guest_id)  AS guests,
       ROUND(SUM(s.total_paid))    AS revenue
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id
JOIN days d ON d.day_date = m.day_date
GROUP BY m.canteen, d.week_type
ORDER BY m.canteen, d.week_type DESC;


-- Q7. Which guests buy something extra with the meal?
-- If the bill is bigger than the meal price, the guest also took something else.
SELECT g.age_group,
       COUNT(*) AS lunches,
       SUM(CASE WHEN s.total_paid > s.meal_price THEN 1 ELSE 0 END) AS with_extra,
       ROUND(100.0 * SUM(CASE WHEN s.total_paid > s.meal_price THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS extra_pct,
       ROUND(SUM(s.total_paid - s.meal_price)) AS extra_money
FROM sales s
JOIN guests g ON g.guest_id = s.guest_id
WHERE g.age_group IS NOT NULL
GROUP BY g.age_group
ORDER BY g.age_group;
