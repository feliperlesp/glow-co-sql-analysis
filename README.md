# Glow \& Co. | Brand Action Performance, in SQL

Same business question as my [Tableau dashboard](https://public.tableau.com/app/profile/felipe.lima5576/viz/GlowCo-BrandActionPerformance/BrandActionPerformance), answered with SQL on SQLite:
**do the brand actions (Brand Day, Weekend Event, Product Launch) actually pay off, and where should we act first?**

> Dataset: synthetic data for a fictional Brazilian beauty retailer, Glow \& Co.
> 4,710 rows, 6 stores, 5 brands, 4 categories, weekly, 2023-2025.

## What's in the repo

* `glow\_co\_sql\_analysis.sql` - all queries, commented, from basics to window functions
* `glow\_co\_brasil\_sales\_2023\_2025.csv` - the dataset

## SQL concepts used

`SELECT / WHERE / GROUP BY / HAVING / ORDER BY` | aggregations (`SUM`, `AVG`, `COUNT`, `ROUND`) | `CASE WHEN` |
dates with `strftime` | `CREATE TABLE AS` | `JOIN` (one and two joins) | subqueries | CTEs (`WITH`) |
window functions (`LAG`, `RANK`)

## Findings (same numbers as the Tableau dashboard)

1. **Growth target (+20% YoY, action weeks):** only Pure Lab hit it in 2024 (+22.6%). In 2025 no brand did.
By store, only Savassi hit it in 2024 (+21.8%); in 2025 none did.
2. **Do actions pay off?** In 4 of 5 brands, action weeks earn more gross profit than normal weeks.
The exception is **Velvet Studio**: 3,774 in action weeks vs 4,423 in normal weeks, with a discount rate of
17.9% in action weeks (vs 8.0% in normal weeks). Its sales in action weeks fell 17.7% in 2025.
3. **Where to act first:** **Batel** is the only store that shrank in 2025 (-2.3%). Its margin is in line with the
other stores (\~59.7%), so the problem is sales volume, not margin.

## How to run

Open `glow\_co.db` in DB Browser for SQLite (or import the CSV into a table called `sales`), then run the queries
one at a time (select the text, Ctrl+Enter). Day-4 tables `stores` and `brands` are created inside the script.

## Limitations

* Synthetic data: the conclusions illustrate the method, they are not real business results.
* Growth is measured on weekly averages of net sales; no seasonality adjustment beyond comparing the same year-on-year basis.
* Correlation, not causation: the data cannot prove the actions caused the change.

## What I learned

Moving from drag-and-drop (Tableau) to code made the logic explicit: every filter, grouping and ratio is written
down and repeatable. Cross-checking the SQL results against the dashboard confirmed both are right.

Background: I took a data fundamentals course in college and am currently working on the Google Data Analytics Certificate. To put that theory into practice, I used AI (Claude) as a mentor to build portfolio projects around a business case starting with Tableau and now SQL. I built the queries for days 1-5 (SELECTs through subqueries and CTEs) myself; for the more advanced window-function queries and final analysis (days 6 and 7), AI helped me write them, and I cross-checked each result against my Tableau dashboard.

