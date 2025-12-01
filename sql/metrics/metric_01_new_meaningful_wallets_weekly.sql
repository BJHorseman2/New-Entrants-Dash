-- =====================================================
-- Metric: New "Meaningful" Wallets per Week
-- =====================================================
-- Purpose: Track weekly new wallets that show genuine activity
-- (not dust, not just CEX/bridge interactions)
--
-- Definition:
-- - First transaction has non-trivial value OR gas
-- - First counterparty is NOT a CEX or bridge
-- =====================================================

WITH meaningful_wallets AS (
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
        -- Dust filtering: Base
        (chain = 'base' AND (
            value_native >= 0.001  -- At least 0.001 ETH value
            OR gas_spent_native >= 0.0001  -- OR at least 0.0001 ETH in gas
        ))
        -- Dust filtering: Solana
        OR (chain = 'solana' AND (
            gas_spent_native >= 0.00001  -- At least 0.00001 SOL in fees (roughly $0.001)
        ))
    AND
        -- Not just CEX or bridge interaction
        counterparty_is_cex = 0
        AND counterparty_category != 'bridge'
)

SELECT
    DATE_TRUNC('week', first_tx_time) AS cohort_week,
    chain,
    COUNT(DISTINCT address) AS new_meaningful_wallets
FROM meaningful_wallets
WHERE
    first_tx_time >= CURRENT_DATE - INTERVAL '18' MONTH  -- Last 18 months by default
GROUP BY
    DATE_TRUNC('week', first_tx_time),
    chain
ORDER BY
    cohort_week DESC,
    chain;

-- =====================================================
-- Expected Output Schema:
-- - cohort_week: Monday of the week (YYYY-MM-DD)
-- - chain: 'base' or 'solana'
-- - new_meaningful_wallets: count of distinct addresses
--
-- Usage: Line chart with:
--   - X-axis: cohort_week
--   - Y-axis: new_meaningful_wallets
--   - Color: chain
--
-- Typical values:
--   - Base: 10K-100K per week (depending on activity)
--   - Solana: 50K-500K per week
-- =====================================================
