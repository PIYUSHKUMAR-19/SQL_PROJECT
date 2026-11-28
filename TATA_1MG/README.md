<div align="center">
  <img src="tata1mg-banner.svg" alt="Tata 1mg SQL Data Analytics Project banner" width="100%" />
  <br />
  <img src="https://img.shields.io/badge/MySQL-8.0%2B-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL 8.0+" />
  <img src="https://img.shields.io/badge/Project-SQL%20Analytics-E31E24?style=for-the-badge" alt="SQL Analytics" />
  <img src="https://img.shields.io/badge/Tables-9-20232A?style=for-the-badge" alt="9 tables" />
  <img src="https://img.shields.io/badge/Rows-116.5K-20232A?style=for-the-badge" alt="116.5K rows" />
  <img src="https://img.shields.io/badge/Data-Simulated-6B7280?style=for-the-badge" alt="Simulated dataset" />
  <p><b>A relational SQL analytics case study exploring the operational and commercial performance of a simulated e-pharmacy and digital healthcare platform.</b></p>
</div>

---

## 📌 Project Overview

This project uses **MySQL 8.0+** to explore a simulated Tata 1mg-style business database. The analysis focuses on order performance, delivered revenue, customer acquisition and retention, product-category performance, brand mix, stockout patterns, product substitutions, and prescription-based sales.

The objective is to turn relational transactional data into clear business findings using SQL — from basic aggregations to multi-table joins, common table expressions (CTEs), conditional logic, date functions, self-joins, and window functions.

> **Dataset disclaimer:** The SQL source describes this as simulated teaching data. This project is not affiliated with, endorsed by, or representative of the actual Tata 1mg business. Results describe only the supplied simulated dataset.

## 🧭 Project Navigation

- [Business Questions & Analysis Areas](#-business-questions--analysis-areas)
- [Database at a Glance](#-database-at-a-glance)
- [Data Model](#-data-model)
- [Key Business Findings](#-key-business-findings)
- [SQL Techniques Demonstrated](#-sql-techniques-demonstrated)
- [Sample SQL Analysis](#-sample-sql-analysis)
- [How to Run](#-how-to-run)
- [Metric Definitions & Data Caveats](#-metric-definitions--data-caveats)
- [Opportunities for Further Analysis](#-opportunities-for-further-analysis)

## 🎯 Business Questions & Analysis Areas

| Analysis area | Questions explored |
|---|---|
| **Order performance** | How many orders were placed? What share was delivered, cancelled, or returned? How do order volume and delivered revenue change month by month? |
| **Revenue & payments** | What is delivered-order revenue? Which payment modes are most used? Which dates and time periods have the highest order activity? |
| **Customer behaviour** | Which acquisition channels bring customers? Which cities contribute the largest customer base? What is the repeat-customer share? Who are the highest-value customers? |
| **Product performance** | Which categories and products drive units and revenue? How do branded, generic, and 1mg Own Brand products compare? |
| **Availability & substitution** | Which categories have the highest out-of-stock item-line rate? How frequently are products substituted, and which original branded products are most often replaced? |
| **Prescription mix** | How do prescription-required and non-prescription products compare in delivered units, orders, and revenue? |

## 🗄️ Database at a Glance

The database is named `tata1mg_db` and contains **9 relational tables**. The supplied documentation reports the following row counts:

| Table | Rows | Purpose |
|---|---:|---|
| `orders` | 29,998 | Order dates, delivery type, status, payment mode, and order value |
| `order_items` | 64,736 | Products in orders, quantity, unit price, item status, and substitutions |
| `customers` | 5,000 | Customer demographics, city, signup date, and acquisition channel |
| `consultations` | 5,000 | Online consultation records |
| `lab_bookings` | 11,565 | Lab booking, collection status, customer, test, and phlebotomist |
| `products` | 116 | Product category, brand type, MRP, selling price, and prescription requirement |
| `phlebotomists` | 63 | Phlebotomist and city details |
| `cities` | 15 | City, state, region, and express-delivery availability |
| `lab_tests` | 20 | Laboratory test names, categories, and listed prices |
| **Total** | **116,513** | **Rows across all 9 tables** |

**Transaction period:** 1 January 2025 to 31 October 2026, as stated in the SQL source. Customer signup records in the documentation begin in January 2024, so the signup analysis has a longer date range than the order transaction analysis.

## 🔗 Data Model

The schema follows a one-to-many relational structure. The main relationships are shown below.

```mermaid
erDiagram
    CITIES ||--o{ CUSTOMERS : has
    CITIES ||--o{ PHLEBOTOMISTS : has
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : purchased_product
    PRODUCTS ||--o{ ORDER_ITEMS : original_substituted_product
    CUSTOMERS ||--o{ LAB_BOOKINGS : books
    LAB_TESTS ||--o{ LAB_BOOKINGS : selected_for
    PHLEBOTOMISTS ||--o{ LAB_BOOKINGS : assigned_to
    CUSTOMERS ||--o{ CONSULTATIONS : books
```

### Important join keys

| Parent table | Child table | Join condition |
|---|---|---|
| `cities` | `customers` | `cities.city_id = customers.city_id` |
| `cities` | `phlebotomists` | `cities.city_id = phlebotomists.city_id` |
| `customers` | `orders` | `customers.customer_id = orders.customer_id` |
| `orders` | `order_items` | `orders.order_id = order_items.order_id` |
| `products` | `order_items` | `products.product_id = order_items.product_id` |
| `customers` | `lab_bookings` | `customers.customer_id = lab_bookings.customer_id` |
| `lab_tests` | `lab_bookings` | `lab_tests.test_id = lab_bookings.test_id` |
| `phlebotomists` | `lab_bookings` | `phlebotomists.phlebotomist_id = lab_bookings.phlebotomist_id` |
| `customers` | `consultations` | `customers.customer_id = consultations.customer_id` |

The `order_items` table also includes `substituted_from_product_id`, which points to the original product when a customer accepts a cheaper generic replacement. This is separate from `product_id`, which identifies the product actually purchased.

## 📊 Key Business Findings

The values below are taken from the query outputs in the supplied project documentation. Any percentage marked **derived** has been calculated from those documented counts or amounts.

### 1. Order & delivery performance

| KPI | Result |
|---|---:|
| Total orders | **29,998** |
| Delivered orders | **27,904** |
| Delivered order rate | **93.02%** |
| Cancelled orders | 1,335 (**4.45%**, derived) |
| Returned orders | 759 (**2.53%**, derived) |
| Delivered-order revenue | **32,611,467.81** |
| Average delivered order value | **1,168.70** (derived: delivered revenue ÷ delivered orders) |

The dataset shows a high delivery share: about 93 out of every 100 recorded orders are marked Delivered.

### 2. Monthly order activity & revenue trend

- Monthly order volume rises from **1,145 orders in January 2025** to **1,800 orders in October 2026**.
- The highest monthly order count in the documented output is **October 2026 (1,800)**.
- The lowest monthly order count is **February 2025 (1,101)**.
- Delivered revenue reaches its documented high in **October 2026: 1,897,452.05**.
- The strongest month-over-month delivered-revenue increase is **+14.68% in October 2026**.
- The largest month-over-month decline in the documented period is **-6.02% in September 2026**.

| Month | Delivered revenue | MoM change |
|---|---:|---:|
| Jun 2026 | 1,746,915.50 | +8.17% |
| Jul 2026 | 1,771,956.30 | +1.43% |
| Aug 2026 | 1,760,425.36 | -0.65% |
| Sep 2026 | 1,654,513.57 | -6.02% |
| Oct 2026 | **1,897,452.05** | **+14.68%** |

The top day by delivered revenue is **25 October 2026 (90,607.53)**. The top day by delivered order count is **19 August 2026 (74 orders)**. The busiest weekday-hour combination in the all-order activity analysis is **Friday at 20:00 (459 orders)**.

### 3. Payment preferences

| Payment mode | Orders | Share of all orders |
|---|---:|---:|
| UPI | **16,468** | **54.90%** |
| Cash on Delivery (COD) | 5,991 | 19.97% |
| Card | 5,412 | 18.04% |
| Wallet | 2,127 | 7.09% |

**Finding:** UPI is the leading payment mode and accounts for more than half of all recorded orders.

### 4. Customer acquisition & retention

#### Acquisition channels

| Acquisition channel | Customers | Share |
|---|---:|---:|
| Organic | **2,235** | **44.70%** |
| Google Ads | 1,502 | 30.04% |
| Referral | 773 | 15.46% |
| Corporate | 490 | 9.80% |

Organic is the largest acquisition channel. Organic and Google Ads together account for **74.74%** of registered customers (derived).

#### Repeat vs. one-time purchasers

| Customer segment | Customers with at least one order | Share of purchasers |
|---|---:|---:|
| Repeat customers | **3,712** | **85.53%** |
| One-time customers | 628 | 14.47% |
| **Total purchasers** | **4,340** | **100.00%** |

There are 5,000 registered customers in total. Therefore, **660 customers have no order recorded** in the dataset and are not included in the repeat-versus-one-time percentages (derived).

#### Leading customer cities

| City | Registered customers |
|---|---:|
| Delhi | **827** |
| Bengaluru | 741 |
| Mumbai | 677 |
| Hyderabad | 410 |
| Pune | 356 |

Delhi has the largest registered customer base in the documented city analysis. Aggregating the city counts by region gives the following distribution:

| Region | Registered customers |
|---|---:|
| North | **1,911** |
| South | 1,439 |
| West | 1,224 |
| East | 276 |
| Central | 150 |

#### Orders by gender and age group

The documented demographic query counts order records by the gender and age group of the customer who placed them. It is an order-count view, not a distinct-customer count.

| Gender | Age group | Orders |
|---|---|---:|
| Female | 26-35 | **5,540** |
| Male | 26-35 | 5,446 |
| Female | 36-50 | 4,320 |
| Male | 36-50 | 4,191 |
| Male | 18-25 | 2,705 |
| Female | 18-25 | 2,624 |
| Male | 50+ | 2,620 |
| Female | 50+ | 2,552 |

The 26-35 age group contributes the largest order volume for both gender groups in this output.

The top row of the documented delivered-revenue customer ranking is customer **2627**, with **36 delivered orders** and lifetime delivered revenue of **51,654.78**.

### 5. Product-category performance

| Product category | Units sold | Delivered revenue | Share of delivered revenue |
|---|---:|---:|---:|
| Vitamins & Supplements | **16,410** | **13,291,895.59** | **40.76%** |
| Skin Care | 10,374 | 4,742,028.50 | 14.54% |
| Personal Care | 11,627 | 4,222,630.04 | 12.95% |
| Devices | 2,381 | 3,365,696.36 | 10.32% |
| Diabetes | 14,157 | 2,432,458.35 | 7.46% |
| Cardiac | 12,706 | 1,222,288.80 | 3.75% |
| Digestive | 10,321 | 1,191,253.82 | 3.65% |
| Pain Relief | 10,483 | 1,092,794.16 | 3.35% |
| Fever & Cold | 15,405 | 1,050,422.19 | 3.22% |

**Finding:** Vitamins & Supplements is the strongest category in both units sold and delivered revenue, contributing **40.76%** of delivered-order revenue.

### 6. Brand-type performance

| Brand type | Units sold | Delivered revenue | Revenue share |
|---|---:|---:|---:|
| Branded | **79,311** | **23,366,374.91** | **71.65%** |
| 1mg Own Brand | 13,468 | 8,576,643.27 | 26.30% |
| Generic | 11,085 | 668,449.63 | 2.05% |

**Finding:** Branded products dominate revenue contribution in this dataset. 1mg Own Brand contributes about one-quarter of delivered revenue, while Generic products contribute 2.05%.

### 7. Catalogue price difference

The product-catalogue comparison calculates the average difference between MRP and selling price for each category and brand type.

| Category | Brand type | Products in group | Average MRP-to-selling-price difference |
|---|---|---:|---:|
| Personal Care | 1mg Own Brand | 2 | **51.19** |
| Skin Care | 1mg Own Brand | 3 | 44.32 |
| Diabetes | Branded | 6 | 18.36 |
| Cardiac | Branded | 6 | 16.48 |

Personal Care / 1mg Own Brand has the highest average absolute price difference in the documented output. The group sizes are small, so this should not be interpreted as the highest percentage discount or as realized savings on customer transactions.

### 8. Top revenue-generating products

The top five products in the documented delivered-revenue ranking are all in **Vitamins & Supplements**.

| Product | Units sold | Delivered revenue |
|---|---:|---:|
| Apple Cider Vinegar | 975 | **1,338,785.50** |
| B-Complex with Vitamin C | 935 | 1,282,421.20 |
| Biotin 10000mcg | 936 | 1,214,703.36 |
| Multivitamin Men | 926 | 1,119,709.94 |
| Vitamin D3 60000 IU Capsule | 957 | 1,042,852.47 |

### 9. Product availability & substitutions

#### Out-of-stock item lines

Across **64,736 order-item lines**, the documented category output contains **873 Out of Stock lines** — an overall rate of approximately **1.35%** (derived). This metric is based on item lines, not individual units.

| Category | Out-of-stock lines | Total item lines | Out-of-stock rate |
|---|---:|---:|---:|
| Fever & Cold | **181** | 9,524 | **1.90%** |
| Digestive | 84 | 6,288 | 1.34% |
| Cardiac | 103 | 7,721 | 1.33% |
| Personal Care | 94 | 7,050 | 1.33% |
| Devices | 33 | 2,569 | 1.28% |
| Diabetes | 106 | 8,681 | 1.22% |
| Pain Relief | 76 | 6,379 | 1.19% |
| Vitamins & Supplements | 121 | 10,146 | 1.19% |
| Skin Care | 75 | 6,378 | 1.18% |

Fever & Cold has the highest out-of-stock item-line rate in the documented results.

#### Product substitutions

- **6,153 orders** contain at least one substitution.
- This represents **20.51%** of all 29,998 orders.
- The most frequently substituted original branded products include:

| Original branded product | Substitution records |
|---|---:|
| Tenelix 20 Tablet | **275** |
| Glimpex M1 Tablet | 273 |
| Glycomet 500 Tablet | 258 |
| Vildamax 50 Tablet | 250 |
| Clopivas 75 Tablet | 249 |

The substitution analysis uses `substituted_from_product_id` to identify the original product and `product_id` to identify the product actually purchased.

### 10. Prescription vs. non-prescription sales

| Product type | Units sold | Orders containing this type* | Delivered revenue | Revenue share |
|---|---:|---:|---:|---:|
| Non-prescription | **61,476** | 22,396 | **26,998,965.15** | **82.79%** |
| Prescription required | 42,388 | 17,495 | 5,612,502.66 | 17.21% |

**Finding:** Non-prescription products contribute 82.79% of delivered revenue in the documented analysis.

\*The order counts are distinct within each product type. An order can contain both prescription-required and non-prescription products, so these two order counts should not be added together to calculate unique orders.

## 🧠 SQL Techniques Demonstrated

| SQL concept | How it is used |
|---|---|
| Filtering | Restricting revenue analysis to `Delivered` orders and `Fulfilled` items |
| Aggregations | `COUNT()`, `SUM()`, `AVG()`, `ROUND()` for business KPIs |
| Grouping & ranking | `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT` |
| Joins | Connecting customers, orders, items, products, and city data |
| Conditional logic | `CASE WHEN` for order status, customer segments, stockout, and Rx classification |
| Date analysis | `DATE_FORMAT()`, `DAYNAME()`, `DAYOFWEEK()`, and `HOUR()` |
| CTEs | Breaking multi-step analysis into readable stages with `WITH` |
| Window functions | `LAG()` for month-over-month revenue comparisons; `SUM() OVER()` for shares |
| Self-joins | Matching product pairs within the same order and linking original/substituted products |
| NULL handling | `IS NULL`, `IS NOT NULL`, and `NULLIF()` |

## 💻 Sample SQL Analysis

These examples show the core patterns used in the project. They are written for the supplied MySQL schema.

<details>
<summary><b>1. Monthly order volume</b></summary>

```sql
SELECT
    DATE_FORMAT(order_datetime, '%Y-%m') AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%Y-%m')
ORDER BY order_month;
```
</details>

<details>
<summary><b>2. Delivered-order KPIs</b></summary>

```sql
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    ROUND(
        100.0 * SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS delivered_percentage,
    ROUND(
        SUM(CASE WHEN order_status = 'Delivered' THEN order_value ELSE 0 END),
        2
    ) AS delivered_revenue
FROM orders;
```
</details>

<details>
<summary><b>3. Payment-mode preference</b></summary>

```sql
SELECT
    payment_mode,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS order_percentage
FROM orders
GROUP BY payment_mode
ORDER BY total_orders DESC;
```
</details>

<details>
<summary><b>4. Repeat vs. one-time purchasers</b></summary>

```sql
WITH customer_order_count AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage
FROM customer_order_count
GROUP BY customer_type
ORDER BY total_customers DESC;
```
</details>

<details>
<summary><b>5. Category-wise delivered revenue and units</b></summary>

```sql
SELECT
    P.category,
    SUM(OI.quantity) AS total_units_sold,
    ROUND(SUM(OI.quantity * OI.unit_price), 2) AS total_revenue
FROM orders AS O
JOIN order_items AS OI
    ON O.order_id = OI.order_id
JOIN products AS P
    ON OI.product_id = P.product_id
WHERE O.order_status = 'Delivered'
  AND OI.item_status = 'Fulfilled'
GROUP BY P.category
ORDER BY total_revenue DESC;
```
</details>

<details>
<summary><b>6. Month-over-month delivered-revenue growth</b></summary>

```sql
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(order_datetime, '%Y-%m') AS order_month,
        SUM(order_value) AS total_revenue
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY DATE_FORMAT(order_datetime, '%Y-%m')
),
revenue_comparison AS (
    SELECT
        order_month,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY order_month) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    order_month,
    ROUND(total_revenue, 2) AS current_month_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (total_revenue - previous_month_revenue) * 100.0
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_percentage
FROM revenue_comparison
ORDER BY order_month;
```
</details>

## ⚙️ How to Run

1. Install **MySQL 8.0 or later** and open MySQL Workbench (or another MySQL client).
2. Run the supplied database setup/seed SQL script to create and populate `tata1mg_db`.
3. Select the database:

   ```sql
   USE tata1mg_db;
   ```

4. Confirm the tables are available:

   ```sql
   SHOW TABLES;
   ```

5. Run the analysis queries and compare the outputs with the findings documented above.

> **Caution:** The provided setup script begins with `DROP DATABASE IF EXISTS tata1mg_db`. Running it again will delete and recreate that database. Use a test environment and back up any database you need to keep.

 

The folder and filenames above are a suggested structure; update them to match the files you actually commit.

## 📐 Metric Definitions & Data Caveats

To keep analysis consistent, the project uses the following business rules from the database documentation:

- **E-pharmacy revenue:** Sum `orders.order_value` only where `orders.order_status = 'Delivered'`.
- **Product-level revenue:** Sum `order_items.quantity * order_items.unit_price` for fulfilled item lines belonging to delivered orders.
- **Lab revenue:** Count `lab_bookings.booking_amount` only where `collection_status = 'Collected'`.
- **Consultation revenue:** Count `consultations.fee` only where `consult_status = 'Completed'`.
- **Substitution:** A non-NULL `order_items.substituted_from_product_id` indicates an accepted product substitution in this dataset.
- **Stockout rate in this README:** Out-of-stock item lines divided by all item lines, not out-of-stock units divided by requested units.

Additional interpretation notes:

1. The schema stores prices and amounts as `DECIMAL` values but does not declare a currency code. Monetary figures are therefore shown as **dataset amount units**, without assuming a currency symbol.
2. The AOV query shown in the working documentation divides all order values by all order records, without restricting to Delivered status. This README instead reports a delivered-order AOV derived from delivered revenue divided by delivered-order count.
3. The source's top-product-by-quantity query does not filter on order or item status. It should be interpreted as a ranking over recorded item rows unless rerun with Delivered and Fulfilled filters.
4. A stockout item-line rate is not an inventory snapshot and does not establish current stock on hand.
5. The data contains no advertising spend, delivery SLA target, cancellation reason, or stock-on-hand history. Advertising ROI, on-time delivery compliance, cancellation root causes, and inventory turnover cannot be established from the supplied columns alone.
6. City-level customer analysis follows the relationship `customers.city_id -> cities.city_id`. Lab booking city is associated through the assigned phlebotomist, as described in the database notes.

## 🚀 Opportunities for Further Analysis

The database also contains laboratory and consultation tables. The current documentation verifies their row counts and schema but does not include equivalent business-result sections for these service lines. Useful next analyses include:

- Lab booking completion, missed, and rescheduled rates by test, city, and phlebotomist.
- Monthly collected lab revenue and test-category performance.
- Consultation completion and cancellation rates by specialty and consultation mode.
- Completed consultation revenue by specialty and month.
- Cross-service customer segmentation across pharmacy, lab bookings, and consultations.

These extensions would create a fuller view of the platform's pharmacy, diagnostics, and online consultation activity.

---

<div align="center">
  <b>Built with MySQL · Focused on business questions, reproducible queries, and actionable analysis.</b>
  <br />
  <sub>Simulated educational dataset · Not affiliated with Tata 1mg</sub>
</div>

