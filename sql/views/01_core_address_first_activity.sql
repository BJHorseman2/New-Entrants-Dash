-- =====================================================
-- View: core_address_first_activity
-- =====================================================
-- Purpose: Identify the first on-chain activity for every address
-- on Base and Solana
--
-- Output: One row per (chain, address) with first transaction details
-- =====================================================

WITH base_first_activity AS (
    SELECT
        'base' AS chain,
        "from" AS address,
        MIN(block_time) AS first_tx_time,
        MIN_BY(hash, block_time) AS first_tx_hash
    FROM base.transactions
    WHERE
        success = true  -- Only successful transactions
        AND "from" IS NOT NULL
        AND block_time >= TIMESTAMP '2023-08-09'  -- Base mainnet launch
    GROUP BY "from"
),

solana_first_activity AS (
    SELECT
        'solana' AS chain,
        signer AS address,
        MIN(block_time) AS first_tx_time,
        MIN_BY(id, block_time) AS first_tx_hash
    FROM solana.transactions
    WHERE
        success = true
        AND signer IS NOT NULL
        AND block_time >= TIMESTAMP '2022-01-01'  -- Practical Solana analysis start
        -- Fee payer is typically the primary signer
        AND signer = fee_payer
    GROUP BY signer
)

-- Combine both chains
SELECT
    chain,
    address,
    first_tx_time,
    first_tx_hash
FROM base_first_activity

UNION ALL

SELECT
    chain,
    address,
    first_tx_time,
    first_tx_hash
FROM solana_first_activity

ORDER BY first_tx_time DESC;

-- =====================================================
-- Expected Output Schema:
-- - chain: 'base' or 'solana'
-- - address: wallet address (Base: 0x..., Solana: base58 pubkey)
-- - first_tx_time: timestamp of first successful transaction
-- - first_tx_hash: transaction hash/signature
--
-- Row count: ~Millions (every unique address that has transacted)
-- Update frequency: Real-time (as new addresses appear)
-- =====================================================
