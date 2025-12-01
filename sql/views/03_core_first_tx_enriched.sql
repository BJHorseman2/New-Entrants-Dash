-- =====================================================
-- View: core_first_tx_enriched
-- =====================================================
-- Purpose: Enrich first transaction data with counterparty info,
-- value, gas, and labels
--
-- Output: One row per (chain, address) with enriched first tx
-- =====================================================

WITH base_first_tx_details AS (
    SELECT
        fa.chain,
        fa.address,
        fa.first_tx_time,
        fa.first_tx_hash,
        t."to" AS first_counterparty,
        CAST(t.value AS DOUBLE) / 1e18 AS value_native,  -- Wei to ETH
        CAST(t.gas_used * t.gas_price AS DOUBLE) / 1e18 AS gas_spent_native  -- Wei to ETH
    FROM {{ ref('core_address_first_activity') }} fa
    INNER JOIN base.transactions t
        ON fa.first_tx_hash = t.hash
        AND fa.chain = 'base'
),

solana_first_tx_details AS (
    SELECT
        fa.chain,
        fa.address,
        fa.first_tx_time,
        fa.first_tx_hash,
        -- For Solana, we'll use the first account in the account_keys as counterparty
        -- This is a simplification; Solana tx structure is more complex
        t.account_keys[1] AS first_counterparty,  -- Index 0 is the signer, 1 is typically the program/target
        0 AS value_native,  -- Solana value transfer is complex; set to 0 for now
        CAST(t.fee AS DOUBLE) / 1e9 AS gas_spent_native  -- Lamports to SOL
    FROM {{ ref('core_address_first_activity') }} fa
    INNER JOIN solana.transactions t
        ON fa.first_tx_hash = t.id
        AND fa.chain = 'solana'
),

combined_first_tx AS (
    SELECT * FROM base_first_tx_details
    UNION ALL
    SELECT * FROM solana_first_tx_details
)

-- Join with labels
SELECT
    c.chain,
    c.address,
    c.first_tx_time,
    c.first_tx_hash,
    c.first_counterparty,
    c.value_native,
    c.gas_spent_native,
    COALESCE(l.is_cex, 0) AS counterparty_is_cex,
    COALESCE(l.primary_category, 'unknown') AS counterparty_category
FROM combined_first_tx c
LEFT JOIN {{ ref('core_address_labels') }} l
    ON c.first_counterparty = l.address
    AND c.chain = l.chain;

-- =====================================================
-- Expected Output Schema:
-- - chain: 'base' or 'solana'
-- - address: wallet address
-- - first_tx_time: timestamp of first transaction
-- - first_tx_hash: transaction hash/signature
-- - first_counterparty: address/program they interacted with
-- - value_native: value in native token (ETH for Base, SOL for Solana)
-- - gas_spent_native: gas cost in native token
-- - counterparty_is_cex: 1 if counterparty is CEX, 0 otherwise
-- - counterparty_category: category of counterparty address
--
-- Note: Solana value_native is approximate due to complex tx structure
-- Note: Uses {{ ref() }} syntax - replace with actual view names in Dune
-- =====================================================
