# Data Sources Documentation

## Platform: Dune Analytics

**URL**: https://dune.com
**Pricing**: Free tier available (limited query execution units)
**Schema Docs**: https://docs.dune.com/data-tables

---

## Base (EVM Chain) Data Sources

### 1. `base.transactions`
Primary transaction table for Base chain.

**Schema**:
| Column | Type | Description |
|--------|------|-------------|
| `block_time` | timestamp | Block timestamp (UTC) |
| `block_number` | bigint | Block height |
| `hash` | varchar | Transaction hash (0x...) |
| `from` | varchar | Sender address |
| `to` | varchar | Recipient address (null for contract creation) |
| `value` | uint256 | Value transferred in Wei |
| `gas_price` | uint256 | Gas price in Wei |
| `gas_used` | uint256 | Gas actually used |
| `success` | boolean | Whether tx succeeded |
| `data` | varchar | Input data (calldata) |
| `nonce` | bigint | Sender nonce |

**Coverage**: Since August 9, 2023 (Base mainnet launch)
**Update Frequency**: Every ~15 minutes
**Usage**: Core table for identifying first transactions, calculating gas costs

---

### 2. `base.traces`
Internal transaction traces (contract calls, internal transfers).

**Schema** (selected columns):
| Column | Type | Description |
|--------|------|-------------|
| `block_time` | timestamp | Block timestamp |
| `tx_hash` | varchar | Parent transaction hash |
| `from` | varchar | Caller address |
| `to` | varchar | Callee address |
| `value` | uint256 | Value transferred |
| `call_type` | varchar | call, delegatecall, staticcall, etc. |
| `success` | boolean | Whether trace succeeded |

**Usage**: Advanced analytics (internal contract interactions)
**Note**: Not required for v1 metrics, but useful for future enhancements

---

### 3. `labels.addresses`
Community-maintained address labels (CEX, protocols, etc.)

**Schema**:
| Column | Type | Description |
|--------|------|-------------|
| `address` | varchar | Labeled address |
| `name` | varchar | Label name (e.g., "Binance", "Uniswap") |
| `label_type` | varchar | cex, dex, nft, defi, bridge, etc. |
| `blockchain` | varchar | Chain (base, ethereum, solana, etc.) |
| `author` | varchar | Who created the label |
| `created_at` | timestamp | When label was added |

**Coverage**:
- CEX addresses: ~95% of major exchanges
- Protocol contracts: ~80% of popular protocols
- Bridge contracts: ~90% of major bridges

**Update Frequency**: Community-driven (several updates per day)
**Usage**: Critical for categorizing addresses in `core_address_labels`

**Known CEX Labels on Base**:
- Binance (multiple deposit/hot wallet addresses)
- Coinbase (native Base support)
- Kraken
- Bybit
- OKX
- Bitfinex
- KuCoin

**Known Protocol Labels on Base**:
- DEXs: Uniswap, BaseSwap, Aerodrome, SushiSwap
- NFT: OpenSea, Zora, Mint.fun
- Social: Farcaster, friend.tech, BasePaint
- Bridges: Base Bridge (official), Stargate, Across

---

## Solana Data Sources

### 1. `solana.transactions`
Primary transaction table for Solana.

**Schema**:
| Column | Type | Description |
|--------|------|-------------|
| `block_time` | timestamp | Block timestamp (UTC) |
| `block_slot` | bigint | Slot number |
| `id` | varchar | Transaction signature (base58) |
| `signer` | varchar | Transaction signer (base58 pubkey) |
| `fee_payer` | varchar | Fee payer pubkey |
| `fee` | bigint | Fee in lamports (1 SOL = 1e9 lamports) |
| `success` | boolean | Whether tx succeeded |
| `account_keys` | array(varchar) | All accounts involved in tx |
| `instructions` | array(struct) | Program instructions |

**Coverage**: Since 2020, but practical analysis from 2022+
**Update Frequency**: Every ~15 minutes
**Usage**: Identifying first transactions, calculating fees

**Important Notes**:
- Solana txs can have multiple signers; we use `fee_payer` as the primary user
- `account_keys[0]` is typically the fee payer
- `account_keys[1+]` are program IDs and other accounts
- Value transfers are complex (not a simple "value" field like EVM)

---

### 2. `solana.account_activity`
Aggregated account-level activity.

**Schema**:
| Column | Type | Description |
|--------|------|-------------|
| `address` | varchar | Account address |
| `block_time` | timestamp | Activity timestamp |
| `tx_id` | varchar | Transaction signature |
| `balance_change` | bigint | Change in lamports |
| `token_balance_change` | struct | SPL token balance changes |

**Usage**: Alternative source for tracking account activity
**Note**: Can be used to verify first activity dates

---

### 3. `labels.addresses` (Solana)
Same table as Base, filtered by `blockchain = 'solana'`.

**Known CEX Labels on Solana**:
- Binance
- Coinbase
- FTX (historical)
- Kraken
- Bybit
- OKX

**Known Protocol Labels on Solana**:
- DEXs: Orca, Raydium, Jupiter, Serum (deprecated)
- NFT: Magic Eden, Tensor, Solanart
- Games: Star Atlas, Aurory, Genopets, Stepn
- Social: Dialect, Grape Protocol
- Bridges: Wormhole, Portal, Allbridge

---

## Label Coverage Analysis

### CEX Coverage (by Volume)

| Exchange | Base Coverage | Solana Coverage |
|----------|---------------|-----------------|
| Binance | ✅ 95%+ | ✅ 95%+ |
| Coinbase | ✅ 99% | ✅ 90% |
| Kraken | ✅ 85% | ✅ 80% |
| Bybit | ✅ 80% | ✅ 75% |
| OKX | ✅ 75% | ✅ 70% |
| Smaller CEXs | ⚠️ 50% | ⚠️ 40% |

**Gaps**:
- Newer CEX deposit addresses may not be labeled immediately
- Smaller regional exchanges (e.g., Asian markets) have lower coverage
- CEXs that don't publicly announce their addresses

---

### Protocol Coverage (by TVL/Users)

| Category | Base Coverage | Solana Coverage |
|----------|---------------|-----------------|
| Major DEXs | ✅ 95% | ✅ 90% |
| Major NFT Markets | ✅ 90% | ✅ 95% |
| Top 20 Games | ⚠️ 60% | ✅ 85% |
| Social Protocols | ⚠️ 70% | ⚠️ 50% |
| DeFi Protocols | ✅ 85% | ✅ 80% |
| Bridges | ✅ 90% | ✅ 90% |

**Gaps**:
- New/emerging protocols (labels lag by days/weeks)
- Niche protocols with <$1M TVL
- Experimental/testnet contracts

---

## Data Quality Considerations

### Completeness

**Base**:
- ✅ 100% of blocks since launch (no gaps)
- ✅ All successful transactions captured
- ⚠️ Failed transactions included (filtered out in queries)

**Solana**:
- ✅ ~99.9% of slots (rare outages lead to gaps)
- ✅ Most transaction types captured
- ⚠️ Some vote transactions excluded (by design)
- ⚠️ Failed transactions included (filtered out in queries)

---

### Accuracy

**Transaction Counts**:
- ✅ Exact (no sampling)
- ✅ Deduplicated (no double-counting)

**Timestamps**:
- ✅ Base: Block timestamp (accurate to ~2 seconds)
- ✅ Solana: Slot timestamp (accurate to ~400ms)

**Labels**:
- ⚠️ Community-driven (occasional errors)
- ⚠️ May be outdated for address ownership changes
- ⚠️ Priority logic required when multiple labels exist

---

### Freshness

**Dune Data Lag**:
- Base: ~5-10 minutes behind chain head
- Solana: ~10-15 minutes behind chain head

**Label Updates**:
- Real-time when contributors add labels
- Batch updates: Daily for major protocols

---

## Alternative Data Sources (Not Used, but Considered)

### Flipside Crypto
**Pros**: Good Solana support, generous free tier
**Cons**: Slower query performance, fewer community labels
**Verdict**: Dune chosen for better Base support and UX

### Nansen
**Pros**: Best label coverage, advanced analytics
**Cons**: Expensive ($150+/mo), limited Solana support
**Verdict**: Too costly for this use case

### Artemis
**Pros**: Aggregated metrics across chains
**Cons**: No raw transaction access, limited customization
**Verdict**: Not granular enough for custom cohort analysis

### Direct Node Querying
**Pros**: Most accurate, real-time
**Cons**: Infrastructure cost, complex ETL, slow historical queries
**Verdict**: Overkill for dashboard use case

---

## Extending Data Sources

### Adding New Chains

To add Ethereum, Polygon, Arbitrum, etc.:
1. Check if Dune has `{chain}.transactions` table
2. Add to `core_address_first_activity` UNION
3. Update label filtering in `core_address_labels`
4. Adjust dust thresholds for chain-specific gas costs

### Custom Labels

To add custom address labels:
1. Contribute to Dune community labels: https://dune.com/labels
2. OR create a separate `custom_labels` table in Dune:
```sql
WITH custom_labels AS (
    SELECT '0x1234...' AS address, 'base' AS chain, 'my_protocol' AS label
    UNION ALL
    SELECT '0x5678...' AS address, 'base' AS chain, 'my_cex' AS label
)
```
3. LEFT JOIN in `core_address_labels`

---

## Data Source References

- Dune Docs: https://docs.dune.com
- Base Chain Specs: https://docs.base.org
- Solana Specs: https://docs.solana.com
- Dune Community Labels: https://dune.com/labels
- Base Block Explorer: https://basescan.org
- Solana Block Explorer: https://explorer.solana.com

---

**Last Updated**: 2025-12-01
**Schema Version**: Dune v2 (DuckDB engine)
