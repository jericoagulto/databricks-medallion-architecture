-- Clean customers table
CREATE OR REFRESH STREAMING LIVE TABLE bronze_customers_ingestion_cleaned
    (
    CONSTRAINT valid_customer_id EXPECT (customer_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
    CONSTRAINT valid_name EXPECT (name IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_dob EXPECT (dob IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_city EXPECT (city IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_join_date EXPECT (join_date IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_email EXPECT (email IS NOT NULL AND email RLIKE '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$') ON VIOLATION DROP ROW,
    CONSTRAINT valid_phone EXPECT (phone_number IS NOT NULL AND phone_number RLIKE '^\\+44\\d{10}$') ON VIOLATION DROP ROW, --  similar to ^\\+44[0-9]{10}$
    CONSTRAINT valid_channel EXPECT (preferred_channel IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_occupation EXPECT (occupation IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_income EXPECT (income_range IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_risk EXPECT (risk_segment IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_gender EXPECT (gender IS NOT NULL), -- warning
    CONSTRAINT valid_status EXPECT (status IS NOT NULL)
    )

COMMENT 'cleaned customers data'
TBLPROPERTIES('quality' = 'bronze')
AS
SELECT 
    CAST(customer_id AS BIGINT) AS customer_id,
    INITCAP(LOWER(name)) AS name,

    -- overwrite gender column
    CASE 
        WHEN gender = 'M' THEN 'MALE'
        WHEN gender = 'F' THEN 'FEMALE'
        ELSE 'OTHER'
    END AS gender,

    UPPER(city) AS city,
    CAST(join_date AS DATE) as join_date,
    LOWER(CAST(email AS STRING)) AS email,
    CAST(dob AS DATE) AS dob,
    
    CASE 
        WHEN status IS NULL OR TRIM(status) = '' THEN 'UNKNOWN'
        ELSE UPPER(status) 
    END AS status,

    UPPER(preferred_channel) AS preferred_channel,
    UPPER(occupation) AS occupation,
    UPPER(income_range) AS income_range,
    UPPER(risk_segment) AS risk_segment,
    REGEXP_REPLACE(TRIM(phone_number), '[^0-9+]','') AS phone_number -- cleaning the phone number e.g. +44 78.../ +44-78..-..

FROM STREAM(live.landing_customers_incremental);

-- Clean accounts and transactions table
CREATE OR REFRESH STREAMING LIVE TABLE bronze_accounts_transactions_ingestion_cleaned
    (
    CONSTRAINT valid_account_id EXPECT (account_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
    CONSTRAINT valid_customer_id EXPECT (customer_id IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_account_type EXPECT (UPPER(account_type) IN ('LOAN','SAVINGS','CURRENT')) ON VIOLATION DROP ROW,
    CONSTRAINT valid_balance EXPECT (balance IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_txn_id EXPECT (txn_id IS NOT NULL) ON VIOLATION DROP ROW, -- txn = transaction
    CONSTRAINT valid_txn_date EXPECT (txn_date IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_type EXPECT (txn_type IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_amount EXPECT (txn_amount IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_txn_channel EXPECT (txn_channel IS NOT NULL) ON VIOLATION DROP ROW
    )
COMMENT 'cleaned account transactions data'
TBLPROPERTIES('quality' = 'bronze')
AS
SELECT 
    CAST(account_id AS BIGINT) as account_id,
    CAST(customer_id AS BIGINT) AS customer_id,
    UPPER(account_type) AS account_type,
    CAST(balance AS DOUBLE) AS balance,
    CAST(txn_id AS BIGINT) AS txn_id,
    CAST(txn_date AS DATE) AS txn_date,
CASE 
    WHEN UPPER(txn_type) IN ('DEBITT','DEBIT') THEN 'DEBIT'
    WHEN UPPER(txn_type) IN ('CREDIIT', 'CREDIT') THEN 'CREDIT'
    ELSE 'UNKNOWN'
END AS txn_type,

    CAST(txn_amount AS DOUBLE) as txn_amount,
    UPPER(txn_channel) AS txn_channel

FROM STREAM(live.landing_accounts_transactions_incremental) 