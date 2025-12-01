-- =====================================================
-- Helper Query: Consumer Category Split (Last 30 Days)
-- =====================================================
-- Purpose: Aggregate consumer categories for donut chart
-- Used by: Dashboard donut chart visualization
-- =====================================================

SELECT
    chain,
    counterparty_category,
    SUM(new_consumer_wallets) AS total_consumer_wallets,
    -- Calculate percentage (useful for visualization)
    ROUND(
        100.0 * SUM(new_consumer_wallets) /
        SUM(SUM(new_consumer_wallets)) OVER (PARTITION BY chain),
        1
    ) AS percentage
FROM {{ ref('metric_consumer_firsts_weekly') }}
WHERE
    cohort_week >= CURRENT_DATE - INTERVAL '30' DAY
    AND counterparty_category IN ('nft', 'game', 'social')
GROUP BY
    chain,
    counterparty_category
ORDER BY
    chain,
    total_consumer_wallets DESC;

-- =====================================================
-- Expected Output (Example):
-- chain   | counterparty_category | total_consumer_wallets | percentage
-- base    | nft                   | 15,234                 | 62.0%
-- base    | social                | 5,678                  | 23.1%
-- base    | game                  | 3,654                  | 14.9%
-- solana  | nft                   | 45,678                 | 55.2%
-- solana  | game                  | 25,432                 | 30.7%
-- solana  | social                | 11,654                 | 14.1%
-- =====================================================
