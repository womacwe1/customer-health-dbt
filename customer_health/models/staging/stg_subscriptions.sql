SELECT
    customer_id,
    company_name,
    segment,
    region,
    mrr,
    mrr * 12 AS arr,
    status AS account_status,
    COALESCE(churn_reason, 'None') AS churn_reason,
    quarter
FROM {{ source('raw_saas', 'subscriptions') }}