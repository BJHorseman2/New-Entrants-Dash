-- =====================================================
-- Helper Query: KPI Summary (All Metrics)
-- =====================================================
-- Purpose: Single query for all dashboard KPIs
-- Useful for: Quick dashboard overview, status checks
-- =====================================================

WITH last_7d_meaningful AS (
    SELECT
        chain,
        SUM(new_meaningful_wallets) AS new_wallets_7d
    FROM {{ ref('metric_new_meaningful_wallets_weekly') }}
    WHERE cohort_week >= CURRENT_DATE - INTERVAL '7' DAY
    GROUP BY chain
),

last_7d_cex_selfcustody AS (
    SELECT
        SUM(cex_to_selfcustody_new_users) AS cex_selfcustody_7d
    FROM {{ ref('metric_cex_to_selfcustody_weekly') }}
    WHERE cohort_week >= CURRENT_DATE - INTERVAL '7' DAY
),

latest_retention AS (
    SELECT
        chain,
        retention_30d AS latest_retention_30d
    FROM {{ ref('metric_retention_30d_weekly') }}
    WHERE cohort_week = (
        SELECT MAX(cohort_week)
        FROM {{ ref('metric_retention_30d_weekly') }}
    )
),

last_30d_consumer AS (
    SELECT
        chain,
        counterparty_category,
        SUM(new_consumer_wallets) AS consumer_wallets_30d
    FROM {{ ref('metric_consumer_firsts_weekly') }}
    WHERE cohort_week >= CURRENT_DATE - INTERVAL '30' DAY
    GROUP BY chain, counterparty_category
)

-- Combine all KPIs into a single summary
SELECT
    'Base' AS metric_name,
    'New Meaningful Wallets (7D)' AS metric_description,
    COALESCE(base_wallets.new_wallets_7d, 0) AS value
FROM last_7d_meaningful base_wallets
WHERE base_wallets.chain = 'base'

UNION ALL

SELECT
    'Solana' AS metric_name,
    'New Meaningful Wallets (7D)' AS metric_description,
    COALESCE(solana_wallets.new_wallets_7d, 0) AS value
FROM last_7d_meaningful solana_wallets
WHERE solana_wallets.chain = 'solana'

UNION ALL

SELECT
    'Combined' AS metric_name,
    'CEX → Self-Custody (7D)' AS metric_description,
    COALESCE(cex.cex_selfcustody_7d, 0) AS value
FROM last_7d_cex_selfcustody cex

UNION ALL

SELECT
    'Base' AS metric_name,
    '30-Day Retention (Latest Cohort)' AS metric_description,
    ROUND(COALESCE(ret.latest_retention_30d, 0) * 100, 1) AS value  -- Convert to percentage
FROM latest_retention ret
WHERE ret.chain = 'base'

UNION ALL

SELECT
    'Solana' AS metric_name,
    '30-Day Retention (Latest Cohort)' AS metric_description,
    ROUND(COALESCE(ret.latest_retention_30d, 0) * 100, 1) AS value
FROM latest_retention ret
WHERE ret.chain = 'solana';

-- =====================================================
-- Expected Output:
-- metric_name | metric_description                  | value
-- Base        | New Meaningful Wallets (7D)         | 45231
-- Solana      | New Meaningful Wallets (7D)         | 123456
-- Combined    | CEX → Self-Custody (7D)             | 12345
-- Base        | 30-Day Retention (Latest Cohort)    | 21.8
-- Solana      | 30-Day Retention (Latest Cohort)    | 28.0
-- =====================================================
