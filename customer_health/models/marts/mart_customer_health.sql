WITH subs AS (
    SELECT * FROM {{ ref('stg_subscriptions') }}
),

ticket_metrics AS (
    SELECT
        customer_id,
        COUNT(ticket_id) AS total_tickets,
        SUM(is_critical) AS critical_tickets,
        ROUND(AVG(resolution_hours), 1) AS avg_resolution_hours,
        ROUND(AVG(csat_score), 2) AS avg_csat_score
    FROM {{ ref('stg_support_tickets') }}
    GROUP BY customer_id
)

SELECT
    s.customer_id,
    s.company_name,
    s.segment,
    s.region,
    s.mrr,
    s.arr,
    s.account_status,
    s.churn_reason,
    COALESCE(t.total_tickets, 0) AS total_tickets,
    COALESCE(t.critical_tickets, 0) AS critical_tickets,
    t.avg_resolution_hours,
    t.avg_csat_score
FROM subs s
LEFT JOIN ticket_metrics t
    ON s.customer_id = t.customer_id