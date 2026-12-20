-- The canteen database has 4 tables:
--
-- guests  1 ---< sales >--- 1  menu  >--- 1  days
--
-- A guest buys many lunches. A dish on the menu is sold many times.
-- A day has many dishes on the menu.

-- Delete the old tables first. The order is important: sales uses the other tables.
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS menu;
DROP TABLE IF EXISTS days;
DROP TABLE IF EXISTS guests;


-- People with a campus card. There are no names.
CREATE TABLE guests (
    guest_id    INT PRIMARY KEY,
    guest_type  TEXT NOT NULL,     -- Student, Staff or Special card
    gender      TEXT,              -- F or M, can be empty
    age_group   TEXT               -- 15-25, 26-34, 35-49, 50-64, can be empty
);


-- Working days of the canteens.
CREATE TABLE days (
    day_date     DATE PRIMARY KEY,
    week_number  INT NOT NULL,     -- week of the year: 40 to 51
    week_type    TEXT NOT NULL     -- 'usual' or 'more meat-free'
);


-- What each canteen cooked on each day.
CREATE TABLE menu (
    menu_id    INT PRIMARY KEY,
    day_date   DATE NOT NULL REFERENCES days (day_date),
    canteen    TEXT NOT NULL,      -- Gruental or Vista
    menu_line  TEXT NOT NULL,      -- Favorite, World, Kitchen, Buffet or Second dish
    dish_name  TEXT,               -- empty for the buffet
    dish_type  TEXT                -- Meat, Chicken, Fish, Vegetarian, Vegan, Buffet
);


-- Lunches that guests paid for.
CREATE TABLE sales (
    sale_id         INT PRIMARY KEY,
    receipt_number  INT NOT NULL,      -- number from the till
    guest_id        INT NOT NULL REFERENCES guests (guest_id),
    menu_id         INT NOT NULL REFERENCES menu (menu_id),
    sale_time       TIME NOT NULL,
    meal_price      NUMERIC NOT NULL,  -- the meal, in Swiss francs
    total_paid      NUMERIC NOT NULL   -- the whole bill: the meal and other things
);
