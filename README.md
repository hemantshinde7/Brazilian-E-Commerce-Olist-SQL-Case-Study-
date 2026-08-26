# Brazilian E-Commerce (Olist) SQL Case Study

An end-to-end SQL analytics project on the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), covering database design, data import, and advanced business analysis using MySQL.

## 📌 Project Overview

This project simulates a real-world data analyst assignment: building a relational database from raw CSV files and answering business questions using advanced SQL techniques — window functions, CTEs, customer segmentation, and cohort analysis.

## 🗄️ Database Setup

- Designed a normalized relational schema in MySQL with 9 tables: `customers`, `geolocation`, `orders`, `order_items`, `order_payments`, `order_reviews`, `products`, `sellers`, and `product_category_name_translation`.
- Used `LOAD DATA INFILE` to bulk-import raw CSV datasets, handling null value conversion (`NULLIF`) for optional date and numeric fields.
- Configured MySQL server settings (`max_allowed_packet`, `local_infile`) to support large-scale bulk imports.
- Verified data integrity post-import with row-count checks across all tables.

See [`DATABASE_SETUP_PROJECT.sql`](./DATABASE_SETUP_PROJECT.sql) for the full schema and import scripts.

## 📊 Business Analysis Tasks

All analysis queries are in [`SQL_PROJECT.sql`](./SQL_PROJECT.sql), organized into 6 task areas:

### Task 1 — Revenue & Category Intelligence
- Total revenue and order count per product category.
- Month-over-month revenue growth rate for the top 5 categories using `LAG()`.
- Top 3 products by revenue within each top category using `DENSE_RANK()`.

### Task 2 — RFM Customer Segmentation
- Built a Recency, Frequency, Monetary (RFM) model for all customers with delivered orders.
- Assigned quintile scores (1–5) per metric using `NTILE(5)`.
- Ranked and listed the top 10 customers by combined RFM score.

### Task 3 — Seller Performance & Underperformers
- Per-seller revenue, average delivery time, average review score, and order volume.
- Ranked sellers by revenue using `RANK()`.
- Flagged underperforming sellers (delivery time beyond 2 standard deviations of the mean, combined with below-average review scores).

### Task 4 — Geographical & Shipping Analysis
- Revenue, customer count, average delivery time, and late-delivery rate per state.
- Top cities by average review score (minimum 50 orders).
- Delivery time and freight cost comparison for same-state vs. cross-state shipments.

### Task 5 — Payment Behavior & Installments Impact
- Most common payment type overall.
- Order-value bins (0–50, 50–100, 100–200, 200–500, 500+) with average installments and credit card usage %.
- *(In progress)* Review score analysis grouped by installment count for credit card orders.

### Task 6 — Monthly Cohort Retention
- *(In progress)* Cohort retention matrix tracking customer activity for months 0–6 after first purchase.

## 🛠️ Tech Stack
- **Database:** MySQL 8.0
- **Techniques:** Window Functions (`RANK`, `DENSE_RANK`, `LAG`, `NTILE`), CTEs, Subqueries, Aggregations, Conditional Logic (`CASE`), Date Functions

## 📁 Repository Structure
```
├── DATABASE_SETUP_PROJECT.sql   # Schema creation & data import
├── SQL_PROJECT.sql              # Business analysis queries (Tasks 1–6)
└── README.md
```

## 🚀 How to Run
1. Create the database and tables using `DATABASE_SETUP_PROJECT.sql`.
2. Download the [Olist dataset CSVs](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and update the file paths in the `LOAD DATA INFILE` statements to match your local environment.
3. Run the import statements to populate the tables.
4. Execute queries from `SQL_PROJECT.sql` to reproduce the analysis.

## 👤 Author
**Hemant Shinde**
[LinkedIn](https://www.linkedin.com/in/hemant-shinde-1a1zxyw/) · [GitHub](https://github.com/hemantshinde7)
