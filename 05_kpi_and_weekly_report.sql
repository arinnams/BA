-- Numbers that the manager can watch every week.
-- 1.0 and 100.0 are here because in PostgreSQL 7 / 2 = 3, but 7.0 / 2 = 3.5.


-- KPI 1. Kitchen share: how many lunches of 100 are from the expensive Kitchen line.
-- If it grows, we earn more money from the same number of guests.
SELECT ROUND(100.0 * SUM(CASE WHEN m.menu_line = 'Kitchen' THEN 1 ELSE 0 END) / COUNT(*), 1) AS kitchen_pct
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id;


-- KPI 2. Lunches per guest: how often one guest ate with us in 12 weeks.
-- If it goes down, guests started to eat in other places.
SELECT ROUND(1.0 * COUNT(*) / COUNT(DISTINCT guest_id), 1) AS lunches_per_guest
FROM sales;


-- KPI 3. Lunches with an extra: how many lunches of 100 have a bill bigger than the meal.
-- It shows how well we sell other things together with the meal.
SELECT ROUND(100.0 * SUM(CASE WHEN total_paid > meal_price THEN 1 ELSE 0 END) / COUNT(*), 1) AS extra_pct
FROM sales;


-- KPI 4. Meat-free share: how many cooked dishes of 100 are vegetarian or vegan.
-- It helps to plan what to buy for the kitchen.
-- The buffet and the dishes with an empty type are not counted.
SELECT ROUND(100.0 * SUM(CASE WHEN m.dish_type IN ('Vegetarian', 'Vegan') THEN 1 ELSE 0 END) / COUNT(*), 1) AS meat_free_pct
FROM sales s
JOIN menu m ON m.menu_id = s.menu_id
WHERE m.dish_type <> 'Buffet';


-- WEEKLY REPORT. The table "weeks" counts every week.
-- SUM(revenue) OVER (ORDER BY week_number) is the money from the first week until this week.
WITH weeks AS (
    SELECT d.week_number,
           d.week_type,
           COUNT(*)                   AS lunches,
           COUNT(DISTINCT s.guest_id) AS guests,
           SUM(s.total_paid)          AS revenue,
           AVG(s.total_paid)          AS average_bill
    FROM sales s
    JOIN menu m ON m.menu_id = s.menu_id
    JOIN days d ON d.day_date = m.day_date
    GROUP BY d.week_number, d.week_type
)
SELECT week_number,
       week_type,
       lunches,
       guests,
       ROUND(revenue)         AS revenue,
       ROUND(average_bill, 2) AS average_bill,
       ROUND(SUM(revenue) OVER (ORDER BY week_number)) AS money_from_start
FROM weeks
ORDER BY week_number;
