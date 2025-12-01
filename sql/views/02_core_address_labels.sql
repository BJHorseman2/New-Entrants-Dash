-- =====================================================
-- View: core_address_labels
-- =====================================================
-- Purpose: Label addresses by type (CEX, bridge, contract, protocol category)
-- Uses Dune community labels + custom logic
--
-- Output: One row per (chain, address) with labels
-- =====================================================

WITH base_labels AS (
    SELECT
        'base' AS chain,
        address,
        -- CEX identification
        MAX(CASE
            WHEN label_type = 'cex' OR name IN ('Binance', 'Coinbase', 'Kraken', 'Bybit', 'OKX', 'Bitfinex')
            THEN 1
            ELSE 0
        END) AS is_cex,
        -- Bridge identification
        MAX(CASE
            WHEN label_type = 'bridge' OR name LIKE '%Bridge%' OR name LIKE '%Portal%'
            THEN 1
            ELSE 0
        END) AS is_bridge,
        -- Contract identification (for Base, check if address has code)
        MAX(CASE
            WHEN namespace = 'base' AND label_type IN ('project', 'dex', 'nft', 'defi')
            THEN 1
            ELSE 0
        END) AS is_contract,
        -- Primary category with priority order: dex > nft > game > social > defi > bridge > other
        CASE
            WHEN MAX(CASE WHEN label_type = 'cex' THEN 1 ELSE 0 END) = 1 THEN 'cex'
            WHEN MAX(CASE WHEN label_type = 'dex' OR name IN ('Uniswap', 'BaseSwap', 'Aerodrome', 'SushiSwap') THEN 1 ELSE 0 END) = 1 THEN 'dex'
            WHEN MAX(CASE WHEN label_type = 'nft' OR name LIKE '%NFT%' OR name IN ('OpenSea', 'Zora', 'Mint', 'Foundation') THEN 1 ELSE 0 END) = 1 THEN 'nft'
            WHEN MAX(CASE WHEN name LIKE '%Game%' OR name LIKE '%Gaming%' OR name IN ('Parallel', 'Farworld') THEN 1 ELSE 0 END) = 1 THEN 'game'
            WHEN MAX(CASE WHEN name LIKE '%Social%' OR name IN ('Farcaster', 'Lens', 'friend.tech', 'BasePaint') THEN 1 ELSE 0 END) = 1 THEN 'social'
            WHEN MAX(CASE WHEN label_type = 'defi' THEN 1 ELSE 0 END) = 1 THEN 'defi'
            WHEN MAX(CASE WHEN label_type = 'bridge' THEN 1 ELSE 0 END) = 1 THEN 'bridge'
            WHEN MAX(CASE WHEN label_type IS NOT NULL THEN 1 ELSE 0 END) = 1 THEN 'other'
            ELSE 'unknown'
        END AS primary_category
    FROM labels.addresses
    WHERE blockchain = 'base' OR blockchain IS NULL  -- Some labels are cross-chain
    GROUP BY address
),

solana_labels AS (
    SELECT
        'solana' AS chain,
        address,
        -- CEX identification
        MAX(CASE
            WHEN label_type = 'cex' OR name IN ('Binance', 'Coinbase', 'Kraken', 'Bybit', 'OKX', 'FTX', 'Phantom Wallet')
            THEN 1
            ELSE 0
        END) AS is_cex,
        -- Bridge identification
        MAX(CASE
            WHEN label_type = 'bridge' OR name LIKE '%Bridge%' OR name IN ('Wormhole', 'Portal', 'Allbridge')
            THEN 1
            ELSE 0
        END) AS is_bridge,
        -- Program/contract identification
        MAX(CASE
            WHEN label_type IN ('project', 'dex', 'nft', 'defi', 'program')
            THEN 1
            ELSE 0
        END) AS is_contract,
        -- Primary category
        CASE
            WHEN MAX(CASE WHEN label_type = 'cex' THEN 1 ELSE 0 END) = 1 THEN 'cex'
            WHEN MAX(CASE WHEN label_type = 'dex' OR name IN ('Orca', 'Raydium', 'Jupiter', 'Serum') THEN 1 ELSE 0 END) = 1 THEN 'dex'
            WHEN MAX(CASE WHEN label_type = 'nft' OR name LIKE '%NFT%' OR name IN ('Magic Eden', 'Tensor', 'Solanart') THEN 1 ELSE 0 END) = 1 THEN 'nft'
            WHEN MAX(CASE WHEN name LIKE '%Game%' OR name IN ('Star Atlas', 'Aurory', 'Genopets', 'Stepn') THEN 1 ELSE 0 END) = 1 THEN 'game'
            WHEN MAX(CASE WHEN name LIKE '%Social%' OR name IN ('Dialect', 'Grape') THEN 1 ELSE 0 END) = 1 THEN 'social'
            WHEN MAX(CASE WHEN label_type = 'defi' THEN 1 ELSE 0 END) = 1 THEN 'defi'
            WHEN MAX(CASE WHEN label_type = 'bridge' THEN 1 ELSE 0 END) = 1 THEN 'bridge'
            WHEN MAX(CASE WHEN label_type IS NOT NULL THEN 1 ELSE 0 END) = 1 THEN 'other'
            ELSE 'unknown'
        END AS primary_category
    FROM labels.addresses
    WHERE blockchain = 'solana' OR blockchain IS NULL
    GROUP BY address
),

-- Combine and handle addresses with no labels
all_addresses AS (
    SELECT * FROM base_labels
    UNION ALL
    SELECT * FROM solana_labels
)

SELECT
    chain,
    address,
    COALESCE(is_cex, 0) AS is_cex,
    COALESCE(is_bridge, 0) AS is_bridge,
    COALESCE(is_contract, 0) AS is_contract,
    COALESCE(primary_category, 'unknown') AS primary_category
FROM all_addresses;

-- =====================================================
-- Expected Output Schema:
-- - chain: 'base' or 'solana'
-- - address: wallet address
-- - is_cex: 1 if CEX wallet, 0 otherwise
-- - is_bridge: 1 if bridge contract, 0 otherwise
-- - is_contract: 1 if smart contract/program, 0 otherwise
-- - primary_category: 'cex' | 'dex' | 'nft' | 'game' | 'social' | 'defi' | 'bridge' | 'other' | 'unknown'
--
-- Coverage: Depends on Dune community labels (~80-95% for major addresses)
-- Note: Addresses not in labels table will not appear in this view
-- =====================================================
