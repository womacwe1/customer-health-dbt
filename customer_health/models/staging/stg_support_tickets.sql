SELECT
    ticket_id,
    customer_id,
    category AS ticket_category,
    priority AS ticket_priority,
    resolution_hours,
    csat_score,
    CASE WHEN priority = 'Critical' THEN 1 ELSE 0 END AS is_critical
FROM {{ source('raw_saas', 'support_tickets') }}