-- 💰 ANALYSE DES REVENUS - INSIGHTS BUSINESS
-- Optimisation des revenus et identification des opportunités

-- Analyse de la rentabilité par segment de clients
WITH customer_segments AS (
    SELECT 
        customer_id,
        monthly_charges,
        total_charges,
        contract_length,
        data_usage_gb,
        satisfaction_score,
        churn,
        -- Segmentation par valeur client
        CASE 
            WHEN monthly_charges >= 60 THEN 'PREMIUM'
            WHEN monthly_charges >= 40 THEN 'STANDARD'
            ELSE 'BASIC'
        END as value_segment,
        -- Segmentation par usage
        CASE 
            WHEN data_usage_gb >= 30 THEN 'HEAVY_USER'
            WHEN data_usage_gb >= 15 THEN 'MEDIUM_USER'
            ELSE 'LIGHT_USER'
        END as usage_segment
    FROM orange_telecom_db.telecom_data
)
SELECT 
    value_segment,
    usage_segment,
    COUNT(*) as customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as pct_of_total,
    AVG(monthly_charges) as avg_monthly_revenue,
    SUM(monthly_charges) as total_monthly_revenue,
    AVG(total_charges) as avg_lifetime_value,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as churned_customers,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    -- Revenus perdus par churn
    SUM(CASE WHEN churn = 1 THEN monthly_charges ELSE 0 END) as monthly_revenue_lost
FROM customer_segments
GROUP BY value_segment, usage_segment
ORDER BY total_monthly_revenue DESC;

-- Impact financier du churn par segment
SELECT 
    CASE 
        WHEN monthly_charges >= 60 THEN 'PREMIUM'
        WHEN monthly_charges >= 40 THEN 'STANDARD'
        ELSE 'BASIC'
    END as segment,
    COUNT(*) as total_customers,
    SUM(churn) as churned_customers,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    SUM(monthly_charges) as total_monthly_revenue,
    SUM(CASE WHEN churn = 1 THEN monthly_charges ELSE 0 END) as lost_monthly_revenue,
    -- Estimation revenus perdus sur 12 mois
    SUM(CASE WHEN churn = 1 THEN monthly_charges * 12 ELSE 0 END) as estimated_annual_loss,
    -- Revenus moyens par client
    AVG(monthly_charges) as avg_monthly_per_customer,
    AVG(total_charges) as avg_lifetime_value
FROM orange_telecom_db.telecom_data
GROUP BY 
    CASE 
        WHEN monthly_charges >= 60 THEN 'PREMIUM'
        WHEN monthly_charges >= 40 THEN 'STANDARD'
        ELSE 'BASIC'
    END
ORDER BY lost_monthly_revenue DESC;

-- Opportunités d'upselling (clients sous-monétisés)
WITH usage_revenue_analysis AS (
    SELECT 
        customer_id,
        monthly_charges,
        data_usage_gb,
        call_minutes,
        satisfaction_score,
        churn,
        -- Ratio usage/prix pour identifier les opportunités
        data_usage_gb / monthly_charges as data_efficiency_ratio,
        call_minutes / monthly_charges as call_efficiency_ratio
    FROM orange_telecom_db.telecom_data
    WHERE monthly_charges > 0
)
SELECT 
    'HIGH_USAGE_LOW_PRICE' as opportunity_type,
    COUNT(*) as customers,
    AVG(monthly_charges) as current_avg_revenue,
    AVG(data_usage_gb) as avg_data_usage,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as churns,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    -- Potentiel d'upselling
    SUM(monthly_charges) as current_monthly_revenue,
    SUM(monthly_charges * 1.3) as potential_monthly_revenue_30pct_increase
FROM usage_revenue_analysis
WHERE data_efficiency_ratio > 0.5 AND monthly_charges < 50 AND churn = 0

UNION ALL

SELECT 
    'SATISFIED_BASIC_CUSTOMERS' as opportunity_type,
    COUNT(*) as customers,
    AVG(monthly_charges) as current_avg_revenue,
    AVG(data_usage_gb) as avg_data_usage,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as churns,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    SUM(monthly_charges) as current_monthly_revenue,
    SUM(monthly_charges * 1.2) as potential_monthly_revenue_20pct_increase
FROM usage_revenue_analysis
WHERE satisfaction_score >= 8 AND monthly_charges < 35 AND churn = 0;

-- Analyse de la Customer Lifetime Value (CLV)
WITH clv_analysis AS (
    SELECT 
        customer_id,
        monthly_charges,
        total_charges,
        contract_length,
        satisfaction_score,
        churn,
        -- Estimation de la durée de vie restante basée sur la satisfaction
        CASE 
            WHEN churn = 1 THEN 0
            WHEN satisfaction_score >= 8 THEN contract_length + 12
            WHEN satisfaction_score >= 6 THEN contract_length + 6
            ELSE contract_length
        END as estimated_remaining_months,
        -- CLV estimée
        monthly_charges * 
        CASE 
            WHEN churn = 1 THEN 0
            WHEN satisfaction_score >= 8 THEN contract_length + 12
            WHEN satisfaction_score >= 6 THEN contract_length + 6
            ELSE contract_length
        END as estimated_clv
    FROM orange_telecom_db.telecom_data
)
SELECT 
    CASE 
        WHEN estimated_clv >= 2000 THEN 'HIGH_CLV'
        WHEN estimated_clv >= 1000 THEN 'MEDIUM_CLV'
        WHEN estimated_clv > 0 THEN 'LOW_CLV'
        ELSE 'CHURNED'
    END as clv_segment,
    COUNT(*) as customers,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(estimated_clv) as avg_estimated_clv,
    SUM(estimated_clv) as total_estimated_clv,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as churned_customers
FROM clv_analysis
GROUP BY 
    CASE 
        WHEN estimated_clv >= 2000 THEN 'HIGH_CLV'
        WHEN estimated_clv >= 1000 THEN 'MEDIUM_CLV'
        WHEN estimated_clv > 0 THEN 'LOW_CLV'
        ELSE 'CHURNED'
    END
ORDER BY avg_estimated_clv DESC;
