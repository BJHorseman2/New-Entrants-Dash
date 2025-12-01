-- =====================================================
-- Metric: First-Time Consumer Actions per Week
-- =====================================================
-- Purpose: Track wallets whose first interaction is with
-- consumer apps (NFT, games, social) vs. financial apps
--
-- Definition:
-- - First tx counterparty is labeled as: nft, game, or social
-- - These are "consumer-first" entrants (vs. DeFi-first)
-- =====================================================

WITH consumer_first_wallets AS (
    SELECT
        chain,
        address,
        first_tx_time,
        counterparty_category
    FROM {{ ref('core_first_tx_enriched') }}
    WHERE
        counterparty_category IN ('nft', 'game', 'social')
)

SELECT
    DATE_TRUNC('week', first_tx_time) AS cohort_week,
    chain,
    counterparty_category,
    COUNT(DISTINCT address) AS new_consumer_wallets
FROM consumer_first_wallets
WHERE
    first_tx_time >= CURRENT_DATE - INTERVAL '18' MONTH
GROUP BY
    DATE_TRUNC('week', first_tx_time),
    chain,
    counterparty_category
ORDER BY
    cohort_week DESC,
    chain,
    counterparty_category;

-- =====================================================
-- Expected Output Schema:
-- - cohort_week: Monday of the week
-- - chain: 'base' or 'solana'
-- - counterparty_category: 'nft', 'game', or 'social'
-- - new_consumer_wallets: count of addresses
--
-- Usage: Stacked bar chart with:
--   - X-axis: cohort_week
--   - Y-axis: new_consumer_wallets
--   - Stack: counterparty_category
--   - Facet/Color: chain
--
-- This helps understand what's driving consumer adoption
-- (e.g., is it NFT trading, gaming, or social apps?)
-- =====================================================

-- =====================================================
-- Additional Query: Last 30 Days Consumer Category Split
-- (For donut chart)
-- =====================================================
/*
SELECT
    chain,
    counterparty_category,
    COUNT(DISTINCT address) AS new_consumer_wallets
FROM {{ ref('core_first_tx_enriched') }}
WHERE
    counterparty_category IN ('nft', 'game', 'social')
    AND first_tx_time >= CURRENT_DATE - INTERVAL '30' DAY
GROUP BY
    chain,
    counterparty_category
ORDER BY
    chain,
    new_consumer_wallets DESC;
*/
