-- 🎯 ANALYSE DU CHURN - REQUÊTES ATHENA
-- Identification des patterns et facteurs de risque

-- Taux de churn global et par segment
SELECT 
    'GLOBAL' as segment,
    COUNT(*) as total_customers,
    SUM(churn) as churned_customers,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction
FROM orange_telecom_db.telecom_data

UNION ALL

SELECT 
    CONCAT('CONTRACT_', CAST(contract_length AS VARCHAR)) as segment,
    COUNT(*) as total_customers,
    SUM(churn) as churned_customers,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction
FROM orange_telecom_db.telecom_data
GROUP BY contract_length

UNION ALL

SELECT 
    CASE 
        WHEN satisfaction_score >= 8 THEN 'HIGH_SATISFACTION'
        WHEN satisfaction_score >= 6 THEN 'MEDIUM_SATISFACTION'
        ELSE 'LOW_SATISFACTION'
    END as segment,
    COUNT(*) as total_customers,
    SUM(churn) as churned_customers,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction
FROM orange_telecom_db.telecom_data
GROUP BY 
    CASE 
        WHEN satisfaction_score >= 8 THEN 'HIGH_SATISFACTION'
        WHEN satisfaction_score >= 6 THEN 'MEDIUM_SATISFACTION'
        ELSE 'LOW_SATISFACTION'
    END
ORDER BY churn_rate_pct DESC;

-- Profil des clients qui ont churné vs ceux qui sont restés
SELECT 
    churn,
    CASE WHEN churn = 1 THEN 'CHURNED' ELSE 'RETAINED' END as status,
    COUNT(*) as customer_count,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(total_charges) as avg_total_charges,
    AVG(contract_length) as avg_contract_length,
    AVG(data_usage_gb) as avg_data_usage,
    AVG(call_minutes) as avg_call_minutes,
    AVG(satisfaction_score) as avg_satisfaction
FROM orange_telecom_db.telecom_data
GROUP BY churn
ORDER BY churn;

-- Clients à haut risque (critères multiples)
WITH risk_scoring AS (
    SELECT 
        customer_id,
        monthly_charges,
        total_charges,
        contract_length,
        satisfaction_score,
        churn,
        -- Score de risque basé sur les facteurs identifiés
        CASE 
            WHEN satisfaction_score < 5 THEN 3
            WHEN satisfaction_score < 7 THEN 2
            ELSE 1
        END +
        CASE 
            WHEN contract_length = 12 THEN 2
            WHEN contract_length = 24 THEN 1
            ELSE 0
        END +
        CASE 
            WHEN monthly_charges > 60 THEN 1
            ELSE 0
        END as risk_score
    FROM orange_telecom_db.telecom_data
)
SELECT 
    risk_score,
    COUNT(*) as customer_count,
    SUM(churn) as actual_churns,
    ROUND(AVG(churn) * 100, 2) as actual_churn_rate,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(monthly_charges) as total_monthly_revenue_at_risk
FROM risk_scoring
GROUP BY risk_score
ORDER BY risk_score DESC;

-- Analyse temporelle simulée (basée sur les charges totales comme proxy d'ancienneté)
WITH customer_tenure AS (
    SELECT 
        customer_id,
        monthly_charges,
        total_charges,
        satisfaction_score,
        churn,
        CASE 
            WHEN total_charges / monthly_charges < 6 THEN 'NEW_CUSTOMER'
            WHEN total_charges / monthly_charges < 18 THEN 'MEDIUM_TENURE'
            ELSE 'LONG_TENURE'
        END as tenure_segment
    FROM orange_telecom_db.telecom_data
    WHERE monthly_charges > 0
)
SELECT 
    tenure_segment,
    COUNT(*) as customers,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as churns,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct
FROM customer_tenure
GROUP BY tenure_segment
ORDER BY 
    CASE tenure_segment
        WHEN 'NEW_CUSTOMER' THEN 1
        WHEN 'MEDIUM_TENURE' THEN 2
        WHEN 'LONG_TENURE' THEN 3
    END;
