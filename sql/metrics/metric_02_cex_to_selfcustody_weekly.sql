-- =====================================================
-- Metric: CEX → Self-Custody First-Timers per Week
-- =====================================================
-- Purpose: Track users moving from CEX to self-custody
-- (a key indicator of "graduating" to real crypto usage)
--
-- Definition:
-- - First incoming transaction is from a CEX
-- - First outgoing transaction (within 7 days) goes to non-CEX, non-bridge
-- =====================================================

WITH cex_first_deposit AS (
    -- Addresses whose first tx counterparty was a CEX
    SELECT
        chain,
        address,
        first_tx_time,
        counterparty_is_cex
    FROM {{ ref('core_first_tx_enriched') }}
    WHERE counterparty_is_cex = 1
),

-- Find first outgoing transaction for Base addresses
base_first_outgoing AS (
    SELECT
        cfd.chain,
        cfd.address,
        cfd.first_tx_time AS cex_deposit_time,
        MIN(t.block_time) AS first_outgoing_time,
        MIN_BY(t."to", t.block_time) AS first_outgoing_to
    FROM cex_first_deposit cfd
    INNER JOIN base.transactions t
        ON cfd.address = t."from"
        AND cfd.chain = 'base'
        AND t.block_time > cfd.first_tx_time  -- After the CEX deposit
        AND t.block_time <= cfd.first_tx_time + INTERVAL '7' DAY  -- Within 7 days
        AND t.success = true
    GROUP BY cfd.chain, cfd.address, cfd.first_tx_time
),

-- Find first outgoing transaction for Solana addresses
solana_first_outgoing AS (
    SELECT
        cfd.chain,
        cfd.address,
        cfd.first_tx_time AS cex_deposit_time,
        MIN(t.block_time) AS first_outgoing_time,
        MIN_BY(t.account_keys[1], t.block_time) AS first_outgoing_to
    FROM cex_first_deposit cfd
    INNER JOIN solana.transactions t
        ON cfd.address = t.signer
        AND cfd.chain = 'solana'
        AND t.block_time > cfd.first_tx_time
        AND t.block_time <= cfd.first_tx_time + INTERVAL '7' DAY
        AND t.success = true
    GROUP BY cfd.chain, cfd.address, cfd.first_tx_time
),

combined_outgoing AS (
    SELECT * FROM base_first_outgoing
    UNION ALL
    SELECT * FROM solana_first_outgoing
),

-- Filter for self-custody (non-CEX, non-bridge destinations)
self_custody_users AS (
    SELECT
        co.chain,
        co.address,
        co.cex_deposit_time
    FROM combined_outgoing co
    LEFT JOIN {{ ref('core_address_labels') }} l
        ON co.first_outgoing_to = l.address
        AND co.chain = l.chain
    WHERE
        COALESCE(l.is_cex, 0) = 0  -- Not a CEX
        AND COALESCE(l.primary_category, 'unknown') != 'bridge'  -- Not a bridge
)

SELECT
    DATE_TRUNC('week', cex_deposit_time) AS cohort_week,
    chain,
    COUNT(DISTINCT address) AS cex_to_selfcustody_new_users
FROM self_custody_users
WHERE
    cex_deposit_time >= CURRENT_DATE - INTERVAL '18' MONTH
GROUP BY
    DATE_TRUNC('week', cex_deposit_time),
    chain
ORDER BY
    cohort_week DESC,
    chain;

-- =====================================================
-- Expected Output Schema:
-- - cohort_week: Monday of the week
-- - chain: 'base' or 'solana'
-- - cex_to_selfcustody_new_users: count of addresses
--
-- Usage: Line chart with:
--   - X-axis: cohort_week
--   - Y-axis: cex_to_selfcustody_new_users
--   - Color: chain
--
-- This is a subset of all new wallets - represents "true" adoption
-- =====================================================
