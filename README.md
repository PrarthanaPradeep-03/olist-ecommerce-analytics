# Olist E-Commerce Analytics
**An end-to-end data analytics project on 100K Brazilian e-commerce orders: cleaned in Python, modelled in SQL Server, and presented in a 4-page Power BI dashboard.**

> **Headline finding:** only 6.8% of orders arrive late, but a late delivery drops the average review from **4.29 stars to as low as 1.70**. The delays are concentrated in the north and north-east of Brazil.

## Business problem
Olist is a Brazilian online marketplace that connects small sellers with customers. Management needs to know:
1. How are sales growing over time?
2. Which categories and sellers drive revenue, and which have unhappy customers?
3. How reliable is delivery, and does lateness hurt reviews?
4. How much do customers pay for shipping, and where is it highest?
5. How loyal are customers, and how do they pay?

## Project at a glance
Dataset: Olist Brazilian E-Commerce Public Dataset (Kaggle): 9 related tables, about 100K orders, Sep 2016 to Oct 2018 
**Python** : Data loading, quality checks, cleaning, join validation, EDA and charts 
 **SQL Server** : Database with primary and foreign keys, 3 reusable views, 34 business queries (joins, CTEs, subqueries, window functions) 
 **Power BI** : Data model with date and state dimensions, 20+ DAX measures, 4-page interactive dashboard 

## Key results
Delivered orders only. Revenue is the item price, freight excluded.

| Metric | Value |
|---|---|
| Revenue | R$ 13.22 M |
| Delivered orders | 96,478 |
| Unique customers | 93,358 |
| Average order value | R$ 137.04 |
| Average review score | 4.16 |
| On-time delivery | 93.2% (average 12.1 days against 23.4 promised) |
| Freight charged | R$ 2.20 M (16.6% of revenue) |
| Repeat customers | 3.0% |

## Dashboard
**Page 1: Executive Sales Overview.** Revenue, orders, customers, average order value and the monthly trend.
**Page 2: Product and Seller Performance.** Top categories, revenue share, category price versus review, and the top sellers.
**Page 3: Delivery and Operations.** Delivery time, late delivery rate and freight cost by state and region.
**Page 4: Customer Experience.** Review scores, payment methods and the effect of delivery delay on reviews.


## Insights and recommendations
| # | Finding | Recommendation |

| 1 | Jan to Aug 2018 revenue was about **141% higher** than Jan to Aug 2017. The peak month was Nov 2017 (7,289 orders). | Plan capacity and stock for peak months such as November |
| 2 | The top 5 categories earn **39.8%** of revenue. `office_furniture` has high volume but the lowest rating among large categories (**3.64**). | Start a seller-quality programme, beginning with `office_furniture` |
| 3 | The top 20% of sellers earn **82.3%** of revenue. | Protect and support the key sellers |
| 4 | Average review: **4.29** on time, **3.29** 1 to 3 days late, **2.10** 4 to 7 days late, **1.70** 8+ days late. | Treat delivery as the first priority |
| 5 | The north and north-east wait longest (Para 23.3 days) and pay the highest freight. | Add regional carriers or hubs and give honest delivery estimates |
| 6 | Only **3.0%** of customers buy twice, and one-time "big spenders" bring 52.3% of revenue. | Test follow-up offers for first-time high-spend customers |
| 7 | Credit card is 75.5% of orders, boleto 19.9%, and 67.9% of card orders use instalments. | Keep instalments and boleto available |

## KPI definitions
- **Revenue:** sum of item `price` for orders with status `delivered`. Freight is excluded.
- **Orders:** distinct delivered orders. **Customers:** distinct `customer_unique_id` (a real person, not the per-order `customer_id`).
- **Average order value:** revenue divided by delivered orders.
- **Late delivery:** delivered after the estimated delivery date. Only orders with a delivery date are used for delivery metrics.

## Data quality decisions
- Zip codes are kept as text, because 4-digit zip codes lose their leading zero when read as numbers and then break joins.
- Missing delivery dates were **not filled**: those orders were not delivered.
- One review is kept per order (547 orders had several), so no order is counted twice.
- 610 products without a category are labelled `unknown`; 2 missing category translations were added.
- Geolocation was reduced from about 1,000,000 rows to one row per zip code.
- Orders, items and payments were aggregated to the right level before joining, and checks confirm revenue is identical in the order-level and item-level tables.

## Repository structure
python/       Jupyter notebook: cleaning, validation and EDA
SQL/          database creation, data checks, views and business queries
powerbi/      Power BI dashboard file
screenshots/  dashboard images


## Limitations
- There is no product cost or stock data, so **no profit or inventory analysis** is possible.
- The analysis is descriptive. It shows what happened, not proof of why.
- Reviews are voluntary, so they may not represent every customer.
- 2016 and the last two months of 2018 have very few orders, so trend charts use Jan 2017 to Aug 2018.
- Map coordinates are approximate at zip-code level.

## Skills demonstrated
Data cleaning and validation, exploratory analysis, relational database design (keys, views), T-SQL (joins, CTEs, subqueries, window functions), data modelling (date and state dimensions), DAX measures, dashboard design, KPI definition and business storytelling.

## Author
**Prarthana Pradeep**, Bengaluru, India
GitHub: [PrarthanaPradeep-03](https://github.com/PrarthanaPradeep-03)
