CREATE DATABASE digital_human_behavior;
USE digital_human_behavior;
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL
SELECT 'daily_sessions', COUNT(*) FROM daily_sessions
UNION ALL
SELECT 'content_engagement', COUNT(*) FROM content_engagement
UNION ALL
SELECT 'decision_triggers', COUNT(*) FROM decision_triggers
UNION ALL
SELECT 'churn_predictions', COUNT(*) FROM churn_predictions;

USE digital_human_behavior;

SHOW COLUMNS FROM users;
SHOW COLUMNS FROM daily_sessions;
SHOW COLUMNS FROM content_engagement;
SHOW COLUMNS FROM decision_triggers;
SHOW COLUMNS FROM churn_predictions;

## 1. Total Users, Churned Users & Churn Rate %
SELECT 
    COUNT(*) AS total_users,
    SUM(CASE WHEN is_churned = 'Yes' THEN 1 ELSE 0 END) AS churned_users,
    ROUND(
        SUM(CASE WHEN is_churned = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
        2
    ) AS churn_rate_pct
FROM users;

## 2. Total Sessions & Avg Session Duration
SELECT 
    COUNT(*) AS total_sessions,
    ROUND(AVG(Duration_mins), 2) AS avg_session_Duration_mins
FROM daily_sessions;

## 3. Total & Average Predicted LTV
SELECT 
    ROUND(SUM(predicted_LTV_INR), 2) AS total_predicted_ltv,
    ROUND(AVG(predicted_LTV_INR), 2) AS avg_predicted_ltv
FROM churn_predictions;

SELECT 
    Content_Category, -- exact column name check kara
    COUNT(*) AS total_engagements
FROM content_engagement
GROUP BY Content_Category
ORDER BY total_engagements DESC;

SELECT 
    Time_Bucket,
    Hour_of_Day,
    COUNT(Session_ID) AS total_sessions,
    ROUND(AVG(Duration_Mins), 2) AS avg_duration_mins
FROM daily_sessions
GROUP BY Time_Bucket, Hour_of_Day
ORDER BY total_sessions DESC;

SELECT 
    City,
    Subscription_Plan, -- exact column name check kara
    COUNT(User_ID) AS total_users
FROM users
GROUP BY City, Subscription_Plan
ORDER BY City, total_users DESC;

SELECT 
    Trigger_Type, 
    COUNT(*) AS total_triggers,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM decision_triggers), 2) AS percentage
FROM decision_triggers
GROUP BY Trigger_Type
ORDER BY total_triggers DESC;

SELECT 
    Risk_Level, 
    COUNT(User_ID) AS total_users,
    ROUND(AVG(Predicted_LTV_INR), 2) AS avg_predicted_LTV
FROM churn_predictions
GROUP BY Risk_Level
ORDER BY total_users DESC;

SELECT 
    Primary_Reason, 
    COUNT(User_ID) AS high_risk_users
FROM churn_predictions
WHERE Risk_Level = 'High'
GROUP BY Primary_Reason
ORDER BY high_risk_users DESC;
