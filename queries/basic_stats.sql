-- 📊 REQUÊTES ATHENA - STATISTIQUES DE BASE
-- Base de données: orange_telecom_db
-- Table: telecom_data (créée par Glue Crawler)

-- Vue d'ensemble du dataset
SELECT 
    COUNT(*) as total_customers,
    COUNT(DISTINCT customer_id) as unique_customers,
    MIN(monthly_charges) as min_monthly_charges,
    MAX(monthly_charges) as max_monthly_charges,
    AVG(monthly_charges) as avg_monthly_charges,
    STDDEV(monthly_charges) as std_monthly_charges
FROM orange_telecom_db.telecom_data;

-- Distribution des durées de contrat
SELECT 
    contract_length,
    COUNT(*) as customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction
FROM orange_telecom_db.telecom_data
GROUP BY contract_length
ORDER BY contract_length;

-- Statistiques par quartiles de revenus
WITH revenue_quartiles AS (
    SELECT 
        customer_id,
        monthly_charges,
        satisfaction_score,
        churn,
        NTILE(4) OVER (ORDER BY monthly_charges) as revenue_quartile
    FROM orange_telecom_db.telecom_data
)
SELECT 
    revenue_quartile,
    COUNT(*) as customers,
    MIN(monthly_charges) as min_revenue,
    MAX(monthly_charges) as max_revenue,
    AVG(monthly_charges) as avg_revenue,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as churned_customers,
    ROUND(AVG(churn) * 100, 2) as churn_rate_pct
FROM revenue_quartiles
GROUP BY revenue_quartile
ORDER BY revenue_quartile;

-- Top 10 des clients par valeur totale
SELECT 
    customer_id,
    monthly_charges,
    total_charges,
    contract_length,
    satisfaction_score,
    churn,
    CASE 
        WHEN churn = 1 THEN 'CHURNED - HIGH VALUE LOSS'
        ELSE 'ACTIVE - HIGH VALUE'
    END as status
FROM orange_telecom_db.telecom_data
ORDER BY total_charges DESC
LIMIT 10;
