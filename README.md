# Olist E-Commerce Data Warehouse & Business Intelligence System
An end-to-end Data Warehousing and Business Intelligence (DWBI) project built with **Microsoft SQL Server, SQL Server Integration Services (SSIS), Python, and Microsoft Power BI**. The solution integrates the Olist Brazilian E-Commerce dataset, profiles and transforms source data, loads a dimensional data warehouse, exposes analytical data-mart views, and presents sales and operational performance through an interactive Power BI report.
# Project Overview
The project uses the Olist Brazilian E-Commerce dataset to build an analytical platform for understanding store sales and operational performance. The implementation follows a layered data-warehouse workflow:
1. **Source layer** – the original Olist CSV files.
2. **Staging layer** – raw source data loaded into SQL Server staging tables.
3. **Transformation** layer – cleaned and standardized records written to cleaned staging tables.
4. **Data warehouse layer** – dimensional tables and transaction-oriented fact tables.
5. **Data mart layer** – SQL views shaped around sales, customer, product, seller, payment, review, and delivery analysis.
6. **BI layer** – Power BI report pages for executive, customer, product/seller, and logistics analysis.
The warehouse is designed to retain transaction-level detail while providing business-friendly dimensions and measures for analytical queries.
# Business Objectives
The solution is intended to help business users investigate questions such as:
- How are sales and revenue changing over time?
- Which product categories contribute most to sales?
- Which sellers and seller locations generate the most revenue?
- Where are customers located, and how does customer activity vary geographically?
- Which payment methods are used most frequently?
- How are orders distributed across delivery statuses?
- How often are orders delivered on or before the estimated delivery date?
- Which sellers experience longer dispatch times? <br>
The project focuses on **sales and operational performance** rather than transactional order processing.

# Dataset
Source: [Olist Brazilian E-Commerce Public Dataset – Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce/data) <br>
The dataset was published by Olist and contains information about orders placed in the Brazilian e-commerce marketplace.
The public dataset contains nine CSV files:

`olist_customers_dataset.csv`	Customer identifiers and customer location attributes. <br>
`olist_geolocation_dataset.csv`	ZIP-code-level geographic coordinates and location information. <br>
`olist_order_items_dataset.csv`	Individual items included in each order, including product, seller, price, and freight value. <br>
`olist_order_payments_dataset.csv`	Payment records, payment method, installment count, and payment value. <br>
`olist_order_reviews_dataset.csv`	Customer review identifiers, scores, comments, and review timestamps. <br>
`olist_orders_dataset.csv`	Order status and important order lifecycle timestamps. <br>
`olist_products_dataset.csv`	Product identifiers, categories, and product characteristics. <br>
`olist_sellers_dataset.csv`	Seller identifiers and seller location attributes. <br>
`product_category_name_translation.csv`	Portuguese product category names and their English translations.

# Solution Architecture
<img width="362" height="552" alt="Solution Architecture" src="https://github.com/user-attachments/assets/76022fd2-3dcf-49b7-b54c-e24b62fedd22" />

# Data Profiling and Understanding
Three Jupyter notebooks are included to explore the source data before designing <br>
`Data Understanding.ipynb` <br>
The notebook investigates source relationships and potential data-quality issues <br>
<img width="1341" height="907" alt="image" src="https://github.com/user-attachments/assets/44220d9b-dc22-49f8-aa13-544da649b6b9" />
`Data_types.ipynb` <br>
Loads the source CSV files with pandas and inspects their inferred data types. This helps identify fields that require explicit conversion when moving data into SQL Server.
<img width="1340" height="906" alt="image" src="https://github.com/user-attachments/assets/b9de860f-7c3b-49f1-95b1-54b0b50f3213" />
`Find_null_values.ipynb` <br>
Checks null counts for the loaded customer, order-item, payment, review, product, order, seller, and product-category translation datasets.
<img width="1342" height="911" alt="image" src="https://github.com/user-attachments/assets/6231778c-c602-464e-87ac-8b1308f1f9f4" />

# ETL Pipeline
The ETL workflow is implemented using three SSIS packages. The packages connect to the SQL Server database `RetailDW`.
## Stage 1 – Extract source files to staging
Package: `01_Extract_to_staging.dtsx` <br>
The package uses SSIS Flat File Sources to read the CSV files and OLE DB Destinations to load the records into raw staging tables.
|Source|Raw staging table|
|-|-|
|Customers|`stg.Customers`|
|Order items|`stg.OrderItems`|
|Orders|`stg.Orders`|
|Payments|`stg.Payments`|
|Product categories|`stg.ProductCategoryNames`|
|Products|`stg.Products`|
|Reviews|`stg.Reviews`|
|Sellers|`stg.Sellers`|
<img width="1026" height="517" alt="image" src="https://github.com/user-attachments/assets/7abd94f4-840b-4c82-bcb5-58dedb68d262" />
The package includes a SQL task to clear selected staging tables before extraction, followed by the data-flow task that loads the CSV data.
<img width="1022" height="517" alt="image" src="https://github.com/user-attachments/assets/9a755c43-3844-4e56-b7d3-c4532066ce19" />

## Stage 2 – Transform and cleanse staging data
Package: `02_Transformation.dtsx` <br>
This package reads the raw staging tables, applies transformations, and writes the prepared records into cleaned staging tables. <br>
The implemented SSIS components include: <br>
- **Lookup** – maps Portuguese product category names to their English translations.
- **Data Conversion** – converts fields to suitable SSIS data types, including review scores and date values.
- **Derived Column** – extracts date components and handles selected null or empty date/category values.
- **Aggregate** – identifies unique order-level records where required.
- **OLE DB Source / Destination** – reads raw staging data and writes transformed results.
<img width="1035" height="647" alt="image" src="https://github.com/user-attachments/assets/f4991b84-ad44-4212-a65d-3907e4867943" />
<img width="1026" height="516" alt="image" src="https://github.com/user-attachments/assets/c42541f9-b495-4a0a-ac96-2df9ddf7b47c" />
The cleaned data is stored in the following tables: <br>
- `stg.CustomersCleaned`
- `stg.OrderItemsCleaned`
- `stg.OrdersCleaned`
- `stg.PaymentsCleaned`
- `stg.ProductsCleaned`
- `stg.ReviewsCleaned`
- `stg.SellersCleaned` <br>
## Stage 3 – Load the dimensional data warehouse <br>
Package: `03_Load_datawarehouse.dtsx` <br>
The package loads dimension tables before fact tables so that the fact-loading data flows can look up the relevant warehouse keys.
<img width="1030" height="520" alt="image" src="https://github.com/user-attachments/assets/376e6335-9659-4ec4-b12e-ee4fc3112729" />
### Dimension-loading flow
<img width="1025" height="521" alt="image" src="https://github.com/user-attachments/assets/473fd025-5a62-49c9-9f27-32f25610e30f" />
<img width="1022" height="517" alt="image" src="https://github.com/user-attachments/assets/67424659-fd0a-4d35-ae9d-7cd146e198a3" />

### Fact-loading flow
<img width="1026" height="517" alt="image" src="https://github.com/user-attachments/assets/f1746eab-3817-492c-9dbd-807d6a399d54" />

# Dimensional Data Warehouse
**Warehouse schema:** Star schema
<img width="1322" height="832" alt="Updated_DWBI_diagram" src="https://github.com/user-attachments/assets/dfe7c928-f23b-49b8-9877-492f72354165" />

|Fact table|Grain (one row represents)|
|-|-|
|`dw.FactOrders`|One order|
|`dw.FactOrderItems`|One order-item record|
|`dw.FactPayments`|One payment record within an order|
|`dw.FactReviews`|One review record|

# Data Mart
<img width="1087" height="792" alt="Sales and Operational performance data mart" src="https://github.com/user-attachments/assets/ff5a95be-6dea-46f6-bb82-4584175e3224" />

### Derived operational measures
- **DelayDays** – the difference in days between the estimated delivery date and the actual delivered date.
- **OnTimeIndicator** – `1` when the actual delivery date is on or before the estimated delivery date, and `0` when it is later. It is `NULL` when either date is unavailable.

# Power BI Dashboard
The Power BI report contains four report pages. It uses the data-mart objects as its analytical source.

## Executive Dashboard
Provides a high-level view of overall performance
<img width="1387" height="782" alt="image" src="https://github.com/user-attachments/assets/18d4a8e2-1018-4eee-a35c-a04888622348" />

## Customer report
Focuses on customer activity and payment behaviour
<img width="1385" height="780" alt="image" src="https://github.com/user-attachments/assets/0352545d-25b3-435f-8a97-1dc734117b15" />

## Products & Sellers report
<img width="1386" height="777" alt="image" src="https://github.com/user-attachments/assets/638042c4-a86d-46e8-9144-965065f9f496" />

## Logistics report
<img width="1382" height="782" alt="image" src="https://github.com/user-attachments/assets/ca72bbfa-3290-4efc-9769-82acb50f07b1" />

# Technology Stack

|Technology|Usage|
|-|-|
|Python|Source-data profiling and exploration.|
|Jupyter Notebook|Running the data-understanding and profiling notebooks.|
|pandas|Reading CSV files and profiling columns, duplicates, and missing values.|
|Microsoft SQL Server|Staging database, dimensional data warehouse, and data-mart views.|
|T-SQL|Creating schemas, tables, constraints, views, and validation queries.|
|SQL Server Integration Services (SSIS)|CSV extraction, transformations, lookups, and warehouse loading.|
|Microsoft Visual Studio / SSIS extension|Opening and executing the `.dtsx` packages.|
|Microsoft Power BI Desktop|Data model, measures, report pages, and visual analytics.|

# Repository Structure

The repository should contain the following project assets:

```text
Olist-E-Commerce-Data-Warehouse-bi/
│
│
├── Jupyter Notebooks/
│   ├── Data Understanding.ipynb
│   ├── Data_types.ipynb
│   └── Find_null_values.ipynb
│
├── SQL/
│   ├── Staging.sql
│   ├── Data Warehouse.sql
│   └── Data Mart.sql
│
├── ETL/
│   ├── 01_Extract_to_staging.dtsx
│   ├── 02_Transformation.dtsx
│   └── 03_Load_datawarehouse.dtsx
│
├── Dashboard/
│   └── Sales and Operational performance dashboard.pbix



