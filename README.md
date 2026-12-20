# Lunch at the University: Two Canteens in Switzerland

Arina, Business Analytics final project.

Two canteens of one university, **Gruental** and **Vista**, sell lunches to students and staff. I look at 12 weeks of their real sales (2 October to 22 December 2017) and answer 7 questions of a canteen manager with SQL. The database is PostgreSQL.

## The database

```
guests  1 ---< sales >--- 1  menu  >--- 1  days
```

| Table | Rows | One row is |
|---|---|---|
| `guests` | 1,552 | a person with a campus card: type (student, staff or special card), gender, age group (no names) |
| `days` | 60 | a working day: date, week number, type of week |
| `menu` | 597 | a dish on the menu on one day in one canteen |
| `sales` | 21,831 | a lunch: receipt number, guest, dish, time and money |

Money is in Swiss francs (CHF).

There are two types of weeks. In 6 weeks the menu was `usual`. In the other 6 weeks the canteens cooked `more meat-free` dishes. "Meat-free" here means vegetarian or vegan.

## How to run my queries

You need PostgreSQL and DBeaver (both are free).

1. Connect to PostgreSQL in DBeaver: host `localhost`, port `5432`, database `postgres`, user `postgres`, your password.
2. Open a new script and run `CREATE DATABASE canteen;`
3. Make a second connection to the database `canteen`. Use it for all the files below.
4. Open the files from the `sql` folder in this order. Choose the `canteen` connection for every file.

| File | What it does | How to run |
|---|---|---|
| `01_create.sql` | makes 4 empty tables | whole file, Alt+X |
| `02_insert_data.sql` | puts the data into the tables | whole file, Alt+X |
| `03_look_at_data.sql` | missing values, duplicates, wrong money | one query, Ctrl+Enter |
| `04_answers.sql` | the 7 business questions | one query, Ctrl+Enter |
| `05_kpi_and_weekly_report.sql` | 4 KPIs and the summary report, week by week | one query, Ctrl+Enter |

After file 2 you should see 1552 guests, 60 days, 597 menu rows and 21831 sales.

File 1 deletes old tables with the names `guests`, `days`, `menu` and `sales`. Run it only in the `canteen` database.

The other folders: `results` has the answers as text, `docs` has the memo for the manager, `data` has the same 4 tables as CSV files and the list of translated dish names.

## The 7 questions

1. Which canteen earns more money, and why?
2. Which menu line brings the most money? Does the expensive line work well?
3. What are the 3 favourite dishes in each canteen?
4. Who is the better guest for us: a student or a staff member?
5. Do women and men choose different food?
6. If we cook more meat-free dishes, do we lose guests and money?
7. Which guests buy something extra with the meal?

## KPIs

| KPI | Value | What it tells us |
|---|---|---|
| Kitchen share | 14.5 % | How many lunches are from the expensive Kitchen line. |
| Lunches per guest | 14.1 | How often one guest ate with us in 12 weeks. |
| Lunches with an extra | 14.4 % | In how many lunches the guest bought more than the meal. |
| Meat-free share | 39.7 % | How many of the cooked dishes we sell are vegetarian or vegan (without the buffet). |

## What I found in the data check

- 56 guests have no gender. All of them have a special card. 57 guests have no age group. I left these cells empty (NULL), and questions 5 and 7 do not use them.
- The buffet has no dish names, this is normal. 12 "second dishes" have no name, and 6 of them have no type.
- 8 receipts are saved two times, with two different guest numbers. They are 56 francs of 182,363, so I kept them. No answer changes because of them.
- One guest has two lunches on one day. This is possible.
- The biggest bill is 43.20 francs for a buffet meal of 3.60. I cannot prove that it is a mistake, so I kept it.

## Data source

Gian-Andrea Egeler (2020), NOVANIMAL project (project leader Priska Baur), ZHAW university: individual menu sales of two university canteens, Zenodo, https://doi.org/10.5281/zenodo.3890949. Licence: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Egeler and Baur also wrote a paper about this data: https://doi.org/10.21256/zhaw-1405.

What was changed for this project:

- The original is one big CSV file. It was split into 4 tables.
- Guests, menu rows and sales got new short numbers. The receipt number is the original one.
- German words and dish names were translated to English. Gruental is written without the German letter "ü".
- Two kinds of vegan dishes became one type, `Vegan`.
- "Local Favorite", "Local World" and "Local Kitchen" were small extra dishes on most days. I put them into one line, `Second dish`.
- "NA" and "no information" became empty cells (NULL).
- Columns that the questions do not need (weather, environment points and others) were left out. The number of portions was left out too: 66 lunches had 2 or 3 portions, and each is counted as one lunch.
