 
<div align="center">

# NEXORA | Global Sales & Revenue Intelligence

### End-to-End Data Analytics & Business Intelligence Project

**Transforming Raw Retail Data into Actionable Business Insights**

![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Power Query](https://img.shields.io/badge/Power%20Query-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)
![DAX](https://img.shields.io/badge/DAX-FF8500?style=for-the-badge)
![ETL](https://img.shields.io/badge/ETL-0078D4?style=for-the-badge)
![Data Modeling](https://img.shields.io/badge/Data%20Modeling-6A5ACD?style=for-the-badge)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)

![Project Status](https://img.shields.io/badge/Project-Completed-success)
![Dashboard Pages](https://img.shields.io/badge/Dashboard%20Pages-6-blue)
![KPI Cards](https://img.shields.io/badge/KPI%20Cards-30-orange)
![Architecture](https://img.shields.io/badge/Architecture-Medallion-gold)

</div>

---

## 📌 Project Overview

Nexora Global Electronics is a simulated multinational electronics
retail business operating through physical stores and online sales
channels across multiple countries.

This project delivers an end-to-end business intelligence solution
that transforms raw retail data into structured, reliable and
interactive business insights.

The solution integrates SQL Server, ETL processes, Medallion
Architecture, dimensional data modeling and Power BI to support
data-driven decision-making across sales, products, customers,
stores and delivery operations.

---

## 🎯 Business Problem

Retail businesses generate large volumes of transactional data
from multiple sources. However, raw data alone cannot provide
meaningful business insights without proper integration,
transformation and analysis.

The major business challenges addressed in this project include:

- Lack of centralized sales and revenue reporting.
- Difficulty identifying high-performing products and categories.
- Limited visibility into customer purchasing behavior.
- Difficulty monitoring store and channel performance.
- Lack of visibility into delivery duration.
- Inconsistent data formats and missing values.
- Limited ability to compare business performance across periods.

---

## 💡 Proposed Solution

Developed a centralized business intelligence platform using
SQL Server and Power BI.

The solution includes:

- A structured SQL Server data warehouse.
- Bronze, Silver and Gold data architecture.
- Data cleaning and quality validation.
- Business-ready dimensional data models.
- Reusable DAX measures and business KPIs.
- Six interactive Power BI report pages.
- Dynamic filtering and cross-dimensional analysis.
- Customer, product, store and operational intelligence.

---

## 📊 Dataset Overview

| Dataset | Records | Description |
|---------|--------:|-------------|
| Sales | 62,884 | Retail sales line items |
| Customers | 15,266 | Customer demographic information |
| Products | 2,517 | Product catalog and pricing |
| Stores | 67 | Physical and online store information |
| Exchange Rates | 11,215 | Historical currency exchange rates |
| **Total** | **91,949** | **Source records** |

### Dataset Characteristics

- Sales period: January 2016 to February 2021.
- 66 physical stores and one online store.
- Eight physical retail markets.
- Eight product categories.
- Eleven product brands.
- Five transaction currencies.
- 197,757 total units sold in the source data.

---

## 🛠️ Tools & Technologies

| Technology | Purpose |
|------------|---------|
| Microsoft SQL Server | Database and data warehouse development |
| SQL Server Management Studio | SQL development and database management |
| SQL / T-SQL | Data ingestion, cleaning and transformation |
| Power BI Desktop | Interactive report development |
| Power Query | Data connectivity and model preparation |
| DAX | Business calculations and analytical measures |
| Medallion Architecture | Layered data processing |
| Star Schema | Dimensional data modeling |
| GitHub | Project documentation and version control |

---

## 🏗️ End-to-End Project Architecture

```mermaid
flowchart TD

    A["Raw CSV Source Files"]

    A --> B["SQL Server - Bronze Layer"]

    B --> C["SQL Server - Silver Layer"]

    C --> D["SQL Server - Gold Layer"]

    D --> E["Power BI Semantic Model"]

    E --> F["DAX Measures and KPIs"]

    F --> G["Interactive Business Intelligence Reports"]

    G --> H["Business Insights and Decision Support"]

    style A fill:#64748B,color:#fff
    style B fill:#A66A3F,color:#fff
    style C fill:#64748B,color:#fff
    style D fill:#B58A18,color:#fff
    style E fill:#034A9F,color:#fff
    style F fill:#034A9F,color:#fff
    style G fill:#FF8500,color:#fff
    style H fill:#16864B,color:#fff
```

---

## 🥉 Bronze Layer — Raw Data Ingestion

The Bronze layer stores source data with minimal transformation.

### Activities Performed

- Created the SQL Server database.
- Created Bronze, Silver and Gold schemas.
- Imported five CSV datasets using BULK INSERT.
- Handled CSV formatting and encoding issues.
- Preserved source data for downstream processing.
- Validated imported record counts.

### Bronze Tables

- bronze.Sales
- bronze.Customers
- bronze.Products
- bronze.Stores
- bronze.Exchange_Rates

---

## 🥈 Silver Layer — Data Cleaning & Transformation

The Silver layer converts raw source data into cleaned,
validated and structured datasets.

### Data Cleaning Activities

- Duplicate record identification.
- Missing value analysis.
- Data type conversion.
- Date format standardization.
- Currency symbol removal.
- Hidden character removal.
- Text standardization.
- Primary key validation.
- Referential integrity checks.
- Numerical range validation.
- Source-to-target record reconciliation.

### Data Quality Results

| Validation | Result |
|------------|--------|
| Customer records | 15,266 |
| Product records | 2,517 |
| Sales line items | 62,884 |
| Store records | 67 |
| Exchange rate records | 11,215 |
| Duplicate customer keys | 0 |
| Duplicate product keys | 0 |
| Physical store area | 92,545 m² |
| Online sales line items | 13,165 |
| Physical sales line items | 49,719 |

Missing delivery dates for physical store purchases were treated
as valid business exceptions rather than automatically replacing
or deleting those records.

---

## 🥇 Gold Layer — Business-Ready Data Model

The Gold layer provides analytical views optimized for
business reporting and Power BI consumption.

### Dimension Views

- gold.Dim_Customers
- gold.Dim_Products
- gold.Dim_Stores
- gold.Dim_Date

### Fact View

- gold.Fact_Sales

### Business Transformations

- Revenue calculation.
- Cost calculation.
- Gross profit calculation.
- Customer age grouping.
- Product segmentation.
- Store channel classification.
- Delivery duration calculation.
- Historical exchange rate integration.

---

## 🔗 Data Model — Star Schema

```mermaid
erDiagram

    DIM_CUSTOMERS ||--o{ FACT_SALES : CustomerKey
    DIM_PRODUCTS ||--o{ FACT_SALES : ProductKey
    DIM_STORES ||--o{ FACT_SALES : StoreKey
    DIM_DATE ||--o{ FACT_SALES : OrderDate

    DIM_CUSTOMERS {
        int CustomerKey PK
        string CustomerName
        string Gender
        string Country
        string Continent
        string AgeGroup
    }

    DIM_PRODUCTS {
        int ProductKey PK
        string ProductName
        string Brand
        string Category
        string Subcategory
        decimal UnitPriceUSD
        decimal UnitCostUSD
    }

    DIM_STORES {
        int StoreKey PK
        string Country
        string State
        decimal SquareMeters
        string StoreType
    }

    DIM_DATE {
        date Date PK
        int Year
        string Quarter
        string MonthName
        string YearMonth
    }

    FACT_SALES {
        int OrderNumber
        int LineItem
        int CustomerKey FK
        int ProductKey FK
        int StoreKey FK
        date OrderDate FK
        date DeliveryDate
        int Quantity
        decimal RevenueUSD
        decimal CostUSD
        decimal GrossProfitUSD
        int DeliveryDays
    }
```

### Modeling Approach

- Star schema architecture.
- Centralized sales fact table.
- Four supporting dimension tables.
- One-to-many relationships.
- Single-direction cross-filtering.
- Active OrderDate relationship.
- Inactive DeliveryDate relationship.
- Order line-item granularity.
- Exchange rates integrated into the Gold fact view.

---

## 📈 Power BI Dashboard

The Power BI report consists of six interactive analytical pages
designed for different business stakeholders.

### 01 — Executive Overview

![Executive Overview](assets/dashboards/01-executive-overview.png)

Provides a consolidated overview of overall business performance.

**Key Performance Indicators**

- Total Revenue
- Gross Profit
- Profit Margin
- Total Orders
- Units Sold

**Visual Analysis**

- Monthly Revenue and Gross Profit Trend
- Revenue by Category
- Revenue by Country
- Year-over-Year Revenue Comparison

**Business Value**

Enables senior management to monitor financial performance
and identify major revenue drivers.

---

### 02 — Sales & Revenue Analysis

![Sales and Revenue](assets/dashboards/02-sales-revenue.png)

Analyzes sales performance across different time periods,
markets and sales channels.

**Key Performance Indicators**

- Total Revenue
- Total Orders
- Units Sold
- Average Order Value
- YoY Revenue Growth

**Visual Analysis**

- Monthly Revenue Trend
- Yearly Revenue Growth
- Quarterly Sales Performance
- Weekday vs Weekend Revenue
- Revenue by Channel

**Business Value**

Supports sales planning, revenue monitoring and identification
of seasonal purchasing patterns.

---

### 03 — Product & Profitability Analysis

![Product Profitability](assets/dashboards/03-product-profitability.png)

Evaluates product performance, category profitability and
brand-level revenue contribution.

**Key Performance Indicators**

- Products Sold
- Total Revenue
- Total Cost
- Gross Profit
- Profit Margin

**Visual Analysis**

- Top 10 Products by Revenue
- Profit by Category
- Product Revenue and Margin Matrix
- Brand Performance

**Business Value**

Helps product managers identify profitable products,
evaluate product portfolios and support pricing decisions.

---

### 04 — Customer Intelligence

![Customer Intelligence](assets/dashboards/04-customer-intelligence.png)

Analyzes customer demographics, purchasing behavior and
repeat purchasing patterns.

**Key Performance Indicators**

- Total Purchasing Customers
- Revenue per Customer
- Average Order Value
- Repeat Customers
- Repeat Rate

**Visual Analysis**

- Monthly Purchasing Customers
- Customers by Country
- Gender Distribution
- Revenue by Age Group
- Customer Purchase Frequency

**Business Value**

Supports customer segmentation, targeted marketing
and customer engagement strategies.

---

### 05 — Store & Channel Performance

![Store Performance](assets/dashboards/05-store-channel.png)

Evaluates the performance of physical stores and
online sales channels.

**Key Performance Indicators**

- Active Physical Stores
- Physical Revenue
- Online Revenue
- Revenue per Square Meter
- Online Revenue Percentage

**Visual Analysis**

- Top 5 Stores by Revenue
- Store Country Performance
- Online vs Physical Revenue
- Store Area vs Revenue
- Store Performance Matrix

**Business Value**

Supports retail network planning, channel strategy
and store space productivity analysis.

---

### 06 — Delivery & Operational Insights

![Delivery Operations](assets/dashboards/06-delivery-operations.png)

Analyzes online order delivery duration and
operational data completeness.

**Key Performance Indicators**

- Online Orders
- Delivered Orders
- Average Delivery Days
- Maximum Delivery Days
- Delivery Date Coverage Percentage

**Visual Analysis**

- Monthly Average Delivery Days
- Delivery Duration by Country
- Delivery Days Distribution
- Delivery Date Coverage
- Delivery by Product Category

**Business Value**

Helps operations teams identify longer delivery durations
and monitor delivery data quality.

---

## 📐 Business KPI Framework

| KPI | Business Definition |
|-----|---------------------|
| Total Revenue | Quantity multiplied by catalog unit price |
| Total Cost | Quantity multiplied by catalog unit cost |
| Gross Profit | Revenue minus cost |
| Profit Margin | Gross profit divided by revenue |
| Total Orders | Distinct order numbers |
| Average Order Value | Revenue divided by distinct orders |
| YoY Growth | Revenue change against comparable prior-year period |
| Purchasing Customers | Distinct customers with sales |
| Repeat Customers | Customers with more than one distinct order in the selected period |
| Repeat Rate | Repeat customers divided by purchasing customers |
| Revenue per Customer | Revenue divided by purchasing customers |
| Active Physical Stores | Physical stores recording sales in the selected period |
| Revenue per m² | Physical revenue divided by active physical store area |
| Online Revenue % | Online revenue divided by total revenue |
| Average Delivery Days | Average recorded delivery duration at order level |
| Delivery Date Coverage | Orders with recorded delivery dates divided by online orders |

---

## 🧮 DAX & Analytical Techniques

The Power BI semantic model uses DAX for dynamic
business calculations and analytical reporting.

### DAX Concepts

- Measures and calculated tables.
- Aggregation functions.
- Iterator functions.
- Filter context.
- Context transition.
- Conditional calculations.
- Time intelligence.
- Distinct order and customer counting.
- Percentage contribution calculations.
- Disconnected tables.
- Dynamic purchase frequency segmentation.
- Delivery duration segmentation.
- Conditional formatting.

### Important DAX Functions

CALCULATE | SUM | SUMX | AVERAGEX | DISTINCTCOUNT |
COUNTROWS | FILTER | VALUES | DIVIDE | SWITCH |
SELECTEDVALUE | ALLSELECTED | KEEPFILTERS |
SAMEPERIODLASTYEAR | COALESCE | LOOKUPVALUE

---

## 🔍 Key Data Findings

The following findings were established during SQL data
profiling and validation.

### Sales Channel Distribution

- Total sales line items: 62,884.
- Physical sales line items: 49,719.
- Online sales line items: 13,165.
- Physical stores account for approximately 79.06%
  of sales line items.
- Online sales account for approximately 20.94%
  of sales line items.

These percentages represent transaction line-item distribution,
not revenue contribution.

### Customer Demographics

- Total registered customers: 15,266.
- Male customers: 7,748.
- Female customers: 7,518.
- Customer demographics are relatively balanced.

### Store Network

- Total stores: 67.
- Physical stores: 66.
- Online store: 1.
- Total physical store area: 92,545 square meters.
- Average physical store area: approximately 1,402 square meters.
- United States has the largest physical store network
  with 24 stores.

### Delivery Data Quality

- Online sales line items have recorded delivery dates.
- Physical sales line items do not require delivery dates.
- Delivery date coverage for online sales is 100%
  in the validated source data.

---

## 💼 Business Impact

The solution is designed to enable business stakeholders to:

- Monitor sales and profitability through centralized reporting.
- Identify high-performing products and brands.
- Understand customer demographics and purchasing behavior.
- Compare physical and online sales channels.
- Evaluate store space productivity.
- Monitor delivery duration and data completeness.
- Reduce manual reporting effort through reusable models.
- Support consistent and data-driven business decisions.

These are intended business benefits rather than measured
commercial outcomes from a live production deployment.

---

## 📋 Business Requirements & Documentation

The project follows a structured business analytics workflow.

### Project Documentation

- Business Requirements Document (BRD).
- Business objectives and stakeholder requirements.
- KPI definitions.
- Data quality validation.
- Data model documentation.
- Dashboard design and reporting scope.
- Business assumptions and limitations.

[View Business Requirements Document](docs/Business_Requirements_Document.pdf)

---

## 📂 Repository Structure

```text
Nexora-Global-Sales-Analytics/
│
├── README.md
│
├── datasets/
│   ├── Sales.csv
│   ├── Customers.csv
│   ├── Products.csv
│   ├── Stores.csv
│   └── Exchange_Rates.csv
│
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_bronze_layer.sql
│   ├── 03_data_profiling.sql
│   ├── 04_silver_layer.sql
│   ├── 05_data_validation.sql
│   └── 06_gold_layer.sql
│
├── powerbi/
│   └── Nexora_Global_Sales_Analytics.pbix
│
├── docs/
│   ├── Business_Requirements_Document.pdf
│   └── KPI_Definitions.pdf
│
└── assets/
    ├── architecture/
    │   ├── project_architecture.png
    │   └── star_schema.png
    │
    └── dashboards/
        ├── 01-executive-overview.png
        ├── 02-sales-revenue.png
        ├── 03-product-profitability.png
        ├── 04-customer-intelligence.png
        ├── 05-store-channel.png
        └── 06-delivery-operations.png
```

---

## 🚀 How to Run This Project

### Prerequisites

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Microsoft Power BI Desktop

### Step 1: Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/Nexora-Global-Sales-Analytics.git
```

### Step 2: Configure SQL Server

- Open SQL Server Management Studio.
- Connect to your SQL Server instance.
- Execute the database creation script.
- Update the CSV file paths in the ingestion scripts.

### Step 3: Execute SQL Scripts

Execute the scripts in the following order:

1. Database and schema creation.
2. Bronze layer ingestion.
3. Data profiling.
4. Silver layer transformation.
5. Data quality validation.
6. Gold layer creation.

### Step 4: Open Power BI

- Open the PBIX file.
- Update the SQL Server connection settings.
- Connect to GlobalElectronicsDB.
- Refresh the semantic model.
- Explore the interactive report pages.

---

## ⚠️ Business Assumptions & Limitations

- Nexora Global Electronics is a simulated business
  created for portfolio purposes.
- Revenue is estimated using catalog unit prices
  multiplied by quantities.
- Gross profit excludes operating expenses, taxes
  and shipping costs.
- Recorded delivery dates are used as a proxy
  for delivery completion.
- Promised delivery dates are unavailable.
- Customer age is calculated using the dataset reference date.
- Repeat rate measures repeat purchasing within the
  selected period, not customer retention.
- The dataset ends in February 2021; annual comparisons
  should account for incomplete reporting periods.
- Historical exchange rates are integrated without
  reconverting prices already denominated in USD.

---

## 🔮 Future Enhancements

- Automated ETL pipelines.
- Incremental data loading.
- Scheduled Power BI refresh.
- Dynamic Row-Level Security.
- Customer lifetime value analysis.
- RFM customer segmentation.
- Sales forecasting using machine learning.
- Inventory and demand forecasting.
- Integration with live transactional databases.
- Secure cloud deployment.

---

## 🎓 Skills Demonstrated

- SQL and T-SQL
- ETL Development
- Data Warehousing
- Medallion Architecture
- Data Cleaning
- Data Quality Management
- Exploratory Data Analysis
- Dimensional Data Modeling
- Star Schema
- Power BI
- Power Query
- DAX
- Time Intelligence
- Business Intelligence
- Data Visualization
- Business Requirements Analysis
- Analytical Problem Solving
- Business Reporting

---

## 👨‍💻 Author

### Ammuturi Manikanta

**Data Analyst | Business Intelligence | SQL | Power BI | Python**

Passionate about transforming complex datasets into meaningful
business insights through data analytics, business intelligence
and data-driven problem-solving.

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/ammuturi-manikanta/)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Manikanta13226)
[![Email](https://img.shields.io/badge/Email-D14836?style=for-the-badge&logo=gmail&logoColor=white)](mailto:ammuturimanikanta@gmail.com)

---

<div align="center">

### ⭐ If you found this project useful, consider starring this repository.

**Raw Data → Reliable Information → Business Insights → Better Decisions**

</div>
