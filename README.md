# Bank Data Engineering Pipeline – Azure Databricks

An end-to-end data engineering project built using Azure Databricks and Delta Live Tables (DLT), implementing a Medallion Architecture to ingest, clean, transform, and aggregate banking datasets. The project incorporates incremental data ingestion, data quality validation, Change Data Capture (CDC), Slowly Changing Dimensions (SCD), analytical views, dashboard development, and workflow orchestration.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure |
| Azure Databricks | Data engineering and processing platform |
| Unity Catalog | Data governance and data organization |
| Databricks Volumes | Source file storage and management |
| Databricks SQL | SQL-based data processing and analytics |
| Auto Loader | Incremental ingestion of CSV files |
| Delta Live Tables (DLT) | Declarative data pipeline development |
| Delta Lake | Reliable data storage and table management |
| Databricks SQL Dashboards | Data visualization and reporting |
| Databricks Workflows (Jobs) | Pipeline orchestration and automation |
| Regular Expressions (Regex) | Data validation and cleansing |

## 🏗️ Architecture

The project follows the Medallion Architecture, organizing data into three layers:

- **Bronze:** Raw data ingestion, cleansing, standardization, and data quality validation.
- **Silver:** Data transformation, enrichment, CDC, and historical data management.
- **Gold:** Business-level aggregations and analytics-ready datasets.

```text
Source CSV Files
       |
       ▼
Databricks Volumes
       |
       ▼
Auto Loader
       |
       ▼
Landing Layer
       |
       ▼
Bronze Layer
(Data Cleaning & Validation)
       |
       ▼
Silver Layer
(Data Transformation & CDC)
       |
       ▼
Gold Layer
(Business Aggregations)
       |
       ├── Aggregate Tables
       |
       └── Materialized Views
                |
                ▼
       Databricks SQL Dashboard
                |
                ▼
       Databricks Jobs
       (Workflow Orchestration)
```

## 📋 Implementation Steps

### 1. Environment and Data Organization

- Created an Azure Databricks workspace.
- Configured Unity Catalog for data governance.
- Created the following catalog and schema:

```sql
CREATE CATALOG dlt_bank_sql_catalog;

CREATE SCHEMA dlt_bank_sql_catalog.dlt_bank_sql_schema;
```

- Created a managed volume for source datasets.
- Organized CSV files into separate folders:

```text
dlt_bank_sql_catalog
└── dlt_bank_sql_schema
    └── dlt_bank_sql_volume
        ├── customers/
        └── accounts/
```

### 2. Data Ingestion – Landing Layer

Implemented Auto Loader to incrementally ingest CSV files from Databricks Volumes.

Created the following landing tables:

- `landing_customers_incremental`
- `landing_accounts_transactions_incremental`

Newly uploaded files are detected and processed incrementally, allowing the pipeline to handle additional datasets without manually reloading all existing files.

### 3. Bronze Layer – Data Cleaning and Validation

Created streaming tables using `CREATE OR REFRESH STREAMING LIVE TABLE`.

Implemented data cleansing and standardization, including:

- Handling null and invalid values.
- Data type casting.
- String trimming and standardization.
- Email validation using Regex.
- Phone number cleansing and validation.
- Gender and account status standardization.
- Date and numeric field validation.

Implemented DLT Expectations to enforce data quality:

| Expectation | Behavior |
|---|---|
| `WARN` | Retains invalid records while recording data quality violations. |
| `DROP ROW` | Discards records that violate specified conditions. |
| `FAIL UPDATE` | Fails the pipeline update when critical conditions are violated. |

Created the following tables:

- `bronze_customers_ingestion_cleaned`
- `bronze_accounts_transactions_ingestion_cleaned`

### 4. Silver Layer – Data Transformation

Transformed and enriched the cleaned Bronze datasets.

Key implementations:

- Data transformation and standardization.
- Derived columns and calculated attributes.
- Customer age and other customer-related attributes.
- Transaction data enrichment.
- Data joining and preparation.
- Change Data Capture (CDC) using `APPLY CHANGES`.

Implemented Slowly Changing Dimensions:

- **SCD Type 1:** Updates existing records without maintaining historical versions.
- **SCD Type 2:** Maintains historical records when data changes.

Created transformed Silver datasets for customers and account transactions, including CDC-managed tables.

### 5. Gold Layer – Business Aggregation

Created analytics-ready datasets by combining customer, account, and transaction information.

Implemented aggregations and materialized views to support analytical queries and reporting.

Key Gold objects:

- `gold_cust_acc_trans_agg` – Aggregated customer, account, and transaction data.
- `gold_cust_acc_trans_mv` – Materialized view for analytical queries and reporting.

These datasets serve as the foundation for downstream analytics and dashboard development.

### 6. Dashboard Development

Developed a Databricks SQL Dashboard using the Gold layer datasets.

The dashboard provides visual insights into the processed banking data, allowing analytical exploration of customer, account, and transaction information.

### 7. Workflow Orchestration

Configured Databricks Jobs (Workflows) to automate pipeline execution.

Implementation includes:

- Created a Databricks Job.
- Added the data pipeline and analytics tasks.
- Configured task dependencies and execution order.
- Executed the workflow to process data through the pipeline.
- Tested incremental processing by uploading additional CSV files and rerunning the Job.

This allows the ingestion, transformation, and analytics processes to run through a coordinated workflow.

## 💡 Key Concepts Demonstrated

- Medallion Architecture (Bronze, Silver, Gold)
- Unity Catalog and Data Governance
- Databricks Volumes
- Auto Loader and Incremental Data Ingestion
- Streaming Tables
- Delta Live Tables (DLT)
- Delta Lake
- Data Quality Expectations
- SQL-based Data Transformation
- Regular Expressions (Regex)
- Change Data Capture (CDC)
- Slowly Changing Dimensions (SCD Type 1 and Type 2)
- Aggregate Tables and Materialized Views
- Databricks SQL Dashboards
- Databricks Jobs and Workflow Orchestration

## 🎯 Project Objectives

- Build an end-to-end data engineering pipeline using Azure Databricks.
- Implement incremental data ingestion and processing.
- Apply data quality checks and validation rules.
- Transform raw banking datasets into structured, analytics-ready data.
- Implement CDC and historical data tracking.
- Develop aggregated datasets for business intelligence.
- Automate pipeline execution through Databricks Workflows.
