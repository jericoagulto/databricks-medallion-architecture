-- Streaming table for customers table

CREATE STREAMING LIVE TABLE landing_customers_incremental
COMMENT 'incremental ingestion from volume/customers' 
AS
SELECT * 
FROM cloud_files('/Volumes/dlt_bank_sql_catalog/dlt_bank_sql_schema/dlt_bank_sql_volume/customers/','csv',
map('header','true',
    'cloudFiles.inferColumnTypes','true'
)
);


-- Streaming table for accounts transactions table

CREATE STREAMING LIVE TABLE landing_accounts_transactions_incremental
COMMENT 'incremental ingestion from volume/accounts' 
AS
SELECT * 
FROM cloud_files('/Volumes/dlt_bank_sql_catalog/dlt_bank_sql_schema/dlt_bank_sql_volume/accounts/','csv',
map('header','true',
    'cloudFiles.inferColumnTypes','true'
)
);

/* Auto Loader:
- Detects newly arriving files.
- Tracks which files have already been processed.
- Incrementally ingests new files.
- Supports schema inference and schema evolution.
- Works with cloud storage, including ADLS Gen2.
*/