-- =====================================================
-- Metric: 30-Day Retention of New Meaningful Wallets
-- =====================================================
-- Purpose: Measure what % of new wallets remain active after 30 days
-- (cohort retention analysis)
--
-- Definition:
-- - Cohort: Weekly new meaningful wallets (from metric_01)
-- - Retained: Had at least 1 transaction during days 1-30 after first tx
-- =====================================================

WITH meaningful_wallets AS (
    -- Reuse logic from metric_01
    SELECT
        chain,
        address,
        first_tx_time,
        value_native,
        gas_spent_native,
        counterparty_is_cex,
        counterparty_category
    FROM {{ ref('core_first_tx_enriched') }}
    WHERE
        -- Dust filtering
        (chain = 'base' AND (value_native >= 0.001 OR gas_spent_native >= 0.0001))
        OR (chain = 'solana' AND gas_spent_native >= 0.00001)
        -- Not just CEX/bridge
        AND counterparty_is_cex = 0
        AND counterparty_category != 'bridge'
),

-- Define cohorts by week
cohorts AS (
    SELECT
        DATE_TRUNC('week', first_tx_time) AS cohort_week,
        chain,
        address,
        first_tx_time
    FROM meaningful_wallets
    WHERE
        first_tx_time >= CURRENT_DATE - INTERVAL '18' MONTH
        AND first_tx_time < CURRENT_DATE - INTERVAL '30' DAY  -- Need 30 days to measure retention
),

-- Find return transactions for Base
base_return_activity AS (
    SELECT DISTINCT
        c.cohort_week,
        c.chain,
        c.address
    FROM cohorts c
    INNER JOIN base.transactions t
        ON c.address = t."from"
        AND c.chain = 'base'
        AND t.block_time > c.first_tx_time  -- After first tx
        AND t.block_time <= c.first_tx_time + INTERVAL '30' DAY  -- Within 30 days
        AND t.success = true
),

-- Find return transactions for Solana
solana_return_activity AS (
    SELECT DISTINCT
        c.cohort_week,
        c.chain,
        c.address
    FROM cohorts c
    INNER JOIN solana.transactions t
        ON c.address = t.signer
        AND c.chain = 'solana'
        AND t.block_time > c.first_tx_time
        AND t.block_time <= c.first_tx_time + INTERVAL '30' DAY
        AND t.success = true
),

returned_users AS (
    SELECT * FROM base_return_activity
    UNION
    SELECT * FROM solana_return_activity
),

-- Calculate retention metrics
retention_metrics AS (
    SELECT
        c.cohort_week,
        c.chain,
        COUNT(DISTINCT c.address) AS cohort_size,
        COUNT(DISTINCT r.address) AS retained_30d
    FROM cohorts c
    LEFT JOIN returned_users r
        ON c.cohort_week = r.cohort_week
        AND c.chain = r.chain
        AND c.address = r.address
    GROUP BY c.cohort_week, c.chain
)

SELECT
    cohort_week,
    chain,
    cohort_size,
    retained_30d,
    CASE
        WHEN cohort_size > 0 THEN CAST(retained_30d AS DOUBLE) / cohort_size
        ELSE 0
    END AS retention_30d
FROM retention_metrics
ORDER BY
    cohort_week DESC,
    chain;

-- =====================================================
-- Expected Output Schema:
-- - cohort_week: Monday of the week
-- - chain: 'base' or 'solana'
-- - cohort_size: number of new meaningful wallets in that week
-- - retained_30d: number who returned within 30 days
-- - retention_30d: retention rate (0.0 to 1.0, e.g., 0.25 = 25%)
--
-- Usage: Line chart or bar chart with:
--   - X-axis: cohort_week
--   - Y-axis: retention_30d (formatted as percentage)
--   - Color: chain
--
-- Typical retention rates:
--   - Good: 20-30%
--   - Average: 10-20%
--   - Poor: <10%
--
-- Note: Only includes cohorts with 30+ days of history
-- =====================================================
