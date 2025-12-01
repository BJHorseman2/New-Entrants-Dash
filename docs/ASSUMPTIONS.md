# Assumptions and Filtering Logic

## Overview

This document details all assumptions, thresholds, and filtering logic used in the New Entrants Dashboard. These decisions balance precision with practicality given available data.

---

## 1. Defining "First Transaction"

### Base (EVM)
**Assumption**: A wallet's first transaction is the earliest successful transaction where the wallet appears as `from` address.

**Rationale**:
- `from` = externally owned account (EOA) initiating the tx
- `to` can be contract or EOA receiving funds/calls
- Filters out contract creation as "first activity" (focuses on user wallets)

**Edge Cases**:
- ❌ **Contract wallets** (Gnosis Safe, etc.): Counted as user if they initiate transactions
  - *Impact*: May slightly inflate "new user" count
  - *Mitigation*: Future enhancement to detect multi-sig patterns
- ❌ **Receiving funds as first activity**: NOT counted (must actively send a tx)
  - *Rationale*: We want users who actively use the chain, not passive recipients

### Solana
**Assumption**: A wallet's first transaction is the earliest successful transaction where the wallet is the `fee_payer`.

**Rationale**:
- `fee_payer` = primary signer, typically the user wallet
- Solana txs can have multiple signers; fee_payer is most reliable indicator of "ownership"

**Edge Cases**:
- ❌ **Program-derived addresses (PDAs)**: May appear as signers
  - *Impact*: Minimal (PDAs rarely pay fees)
- ❌ **Fee delegation**: Some apps pay fees for users
  - *Impact*: Those users won't be counted as "first-timers" until they pay their own fees
  - *Known affected apps*: Some gaming/social apps with sponsored transactions

**Known Limitation**: If a user's first 10 transactions are all sponsored (fee paid by app), they won't appear until their first self-paid tx.

---

## 2. Dust Filtering

### Why Filter Dust?
Bots, testing, and trivial interactions create noise. We want meaningful economic activity.

### Base Thresholds

**Criteria** (either condition):
- Transaction value ≥ 0.001 ETH (~$2-3 at $2000 ETH)
- OR gas spent ≥ 0.0001 ETH (~$0.20-0.30)

**Rationale**:
- 0.001 ETH = minimum "real" value transfer (not a test)
- 0.0001 ETH gas = ~5,000 gas at 20 gwei (roughly a simple contract call)
- Excludes: Token approvals with zero value, failed test txs, micro-transactions

**Examples**:
| Scenario | Value | Gas | Included? |
|----------|-------|-----|-----------|
| NFT mint | 0.05 ETH | 0.002 ETH | ✅ Yes |
| ERC20 approval | 0 ETH | 0.0005 ETH | ✅ Yes (gas > threshold) |
| Failed test tx | 0 ETH | 0.00002 ETH | ❌ No |
| DEX swap | 0.002 ETH | 0.001 ETH | ✅ Yes |
| Bot spam | 0.0001 ETH | 0.00001 ETH | ❌ No |

**Adjustment Guidance**:
- If ETH price spikes >$5000: Consider raising thresholds
- If ETH price crashes <$1000: Consider lowering thresholds
- Monitor the % of transactions filtered to ensure not removing real users

---

### Solana Thresholds

**Criteria**:
- Gas spent ≥ 0.00001 SOL (~$0.001 at $100 SOL)

**Rationale**:
- Solana fees are extremely low (~0.000005 SOL per tx)
- Value transfers are harder to track (SPL token transfers, complex instructions)
- Gas threshold is more reliable signal than value
- 0.00001 SOL = roughly 2x the minimum fee (filters out empty/failed txs)

**Why No Value Threshold?**
- Solana transaction structure doesn't have a simple "value" field like EVM
- Value is embedded in instruction data (requires instruction parsing)
- For v1, we rely solely on gas/fee as the filtering mechanism

**Examples**:
| Scenario | Fee | Included? |
|----------|-----|-----------|
| NFT mint | 0.00005 SOL | ✅ Yes |
| Token swap | 0.000007 SOL | ✅ Yes |
| Failed tx | 0.000005 SOL | ❌ No (right at minimum) |
| Gaming action | 0.00002 SOL | ✅ Yes |

**Known Limitation**: Sponsored transactions (fee = 0) are excluded, which may undercount gaming/social users.

**Future Enhancement**: Parse instruction data to extract value transfers, use as secondary filter.

---

## 3. CEX Address Identification

### Label Source
Dune community labels (`labels.addresses` where `label_type = 'cex'`)

### Coverage
- ✅ Major exchanges (Binance, Coinbase, Kraken, Bybit, OKX, etc.): ~95% coverage
- ⚠️ Mid-tier exchanges: ~70% coverage
- ❌ Small/regional exchanges: ~30% coverage

### Known CEXs on Base
- Coinbase (native, best coverage)
- Binance (hot wallets, deposit addresses)
- Kraken
- Bybit
- OKX

### Known CEXs on Solana
- Binance
- Coinbase
- FTX (historical, inactive)
- Kraken
- Bybit
- OKX
- Phantom (wallet, not CEX, but sometimes mislabeled)

### Handling Multiple Labels
If an address has both `cex` and another label (e.g., `dex`), CEX takes priority.

**Priority Order**:
1. CEX (highest)
2. Bridge
3. DEX
4. NFT
5. Game
6. Social
7. DeFi
8. Other
9. Unknown (lowest)

**Edge Cases**:
- ❌ **CEX deposit addresses change**: Old addresses may not be labeled
  - *Impact*: Undercount of CEX → self-custody metric
  - *Mitigation*: Dune community actively updates labels
- ❌ **CEX internal transfers**: May appear as "first tx to CEX"
  - *Impact*: Minimal (these aren't counted as "meaningful" anyway)

---

## 4. Bridge Address Identification

### Label Source
Dune community labels (`label_type = 'bridge'` or name contains "Bridge"/"Portal")

### Major Bridges on Base
- Base Bridge (official Optimism bridge)
- Stargate
- Across Protocol
- Hop Protocol
- Synapse

### Major Bridges on Solana
- Wormhole (most popular)
- Portal (Wormhole rebrand)
- Allbridge

### Why Exclude Bridge Interactions?
**Assumption**: If a wallet's first tx is to/from a bridge, they're likely an existing crypto user bridging assets (not a "new entrant").

**Exceptions**:
- If someone's first tx is a bridge withdrawal followed by a DEX swap, we count the DEX swap as their first "meaningful" action
- This is handled by filtering bridge interactions in `metric_new_meaningful_wallets_weekly`

**Known Limitation**: A genuinely new user who uses a bridge as their first action (unlikely) would be excluded.

---

## 5. Protocol Categorization

### Categories
1. **CEX** - Centralized exchange wallets
2. **DEX** - Decentralized exchanges (Uniswap, Orca, etc.)
3. **NFT** - NFT marketplaces, minting contracts
4. **Game** - Gaming protocols, play-to-earn
5. **Social** - Social graphs, content platforms
6. **DeFi** - Lending, staking, other DeFi
7. **Bridge** - Cross-chain bridges
8. **Other** - Labeled but doesn't fit above
9. **Unknown** - Not labeled

### Base Protocol Examples

| Category | Examples |
|----------|----------|
| DEX | Uniswap, BaseSwap, Aerodrome, SushiSwap |
| NFT | OpenSea, Zora, Mint.fun, Foundation |
| Game | Parallel, Farworld (limited gaming on Base) |
| Social | Farcaster, friend.tech, BasePaint |
| DeFi | Aave, Compound, MakerDAO (if deployed) |

### Solana Protocol Examples

| Category | Examples |
|----------|----------|
| DEX | Orca, Raydium, Jupiter, Serum |
| NFT | Magic Eden, Tensor, Solanart |
| Game | Star Atlas, Aurory, Genopets, Stepn |
| Social | Dialect, Grape Protocol |
| DeFi | Marinade, Lido, Solend |

### Label Quality by Category

| Category | Base Accuracy | Solana Accuracy |
|----------|---------------|-----------------|
| DEX | 95% | 90% |
| NFT | 90% | 95% |
| Game | 60% | 85% |
| Social | 70% | 50% |
| DeFi | 85% | 80% |

**Why Gaming/Social Lower on Base?**
- Base is newer, fewer established games
- Social protocols often experimental, not yet labeled

---

## 6. "Meaningful" Wallet Definition

### Criteria (ALL must be true)
1. ✅ First tx passes dust filter (see section 2)
2. ✅ First counterparty is NOT a CEX
3. ✅ First counterparty is NOT a bridge

**Rationale**:
- Dust filter = real economic activity
- Not CEX = self-custodial from the start (or actively withdrawing)
- Not bridge = not just moving existing assets

**Examples**:

| First TX Counterparty | Value/Gas | Meaningful? |
|-----------------------|-----------|-------------|
| Uniswap (DEX) | 0.1 ETH | ✅ Yes |
| Coinbase (CEX) | 1 ETH | ❌ No (CEX) |
| Base Bridge | 0.5 ETH | ❌ No (bridge) |
| Zora (NFT) | 0.02 ETH | ✅ Yes |
| Unknown EOA | 0.0001 ETH | ❌ No (dust) |

**Known Limitation**: A user who buys crypto on a CEX, withdraws to self-custody, and immediately uses a dApp is counted. But a user who withdraws and just holds is not. This is intentional—we want active users.

---

## 7. CEX → Self-Custody Definition

### Criteria (ALL must be true)
1. ✅ First incoming tx is FROM a CEX address
2. ✅ First outgoing tx (within 7 days) is TO a non-CEX address
3. ✅ Outgoing destination is NOT a bridge
4. ✅ Outgoing destination is NOT another CEX

**Rationale**:
- First incoming from CEX = user withdrew from exchange
- First outgoing to non-CEX/non-bridge = user is actively using their wallet (not just transferring back to CEX)
- 7-day window = reasonable time for user to "graduate"

**Examples**:

| Day 0 | Day 1 | Day 2 | Self-Custody? |
|-------|-------|-------|---------------|
| Receive from Coinbase | — | Send to Uniswap | ✅ Yes |
| Receive from Binance | Send back to Binance | — | ❌ No (returned to CEX) |
| Receive from Kraken | — | Send to Base Bridge | ❌ No (bridge) |
| Receive from Bybit | — | (no activity) | ❌ No (no outgoing tx) |
| Receive from OKX | (8 days later) | Send to dApp | ❌ No (outside 7-day window) |

**Why 7 Days?**
- Too short (e.g., 1 day): Misses users who withdraw but don't immediately use
- Too long (e.g., 30 days): May include users who were inactive for weeks

**Adjustment Guidance**: If data shows most users take >7 days, increase to 14 days.

**Known Limitation**: Users who withdraw and use a dApp after 7 days are not counted as "CEX → self-custody" (but may still be "meaningful wallets").

---

## 8. Consumer-First Definition

### Criteria
First transaction counterparty is labeled as:
- `nft` (NFT marketplace or minting contract)
- `game` (gaming protocol)
- `social` (social platform)

**Rationale**: These are "consumer" use cases (vs. financial/trading).

**Why This Matters?**
Distinguishes users who enter crypto for:
- 🎨 **NFTs/Art** (cultural, collecting)
- 🎮 **Gaming** (entertainment, play-to-earn)
- 💬 **Social** (communication, identity)

vs. users who enter for:
- 💰 **DeFi/DEX** (trading, yield farming)
- 🏦 **Staking/Lending** (investment)

**Known Limitation**: A user who mints an NFT on day 1 but primarily trades on DEXs afterwards is still "consumer-first" (first tx defines cohort).

---

## 9. 30-Day Retention Definition

### Criteria
**Retained** = had at least 1 successful transaction during days 1-30 after first tx.

**Rationale**:
- Simple definition: any activity = retained
- More complex definitions (e.g., "2+ txs" or "$10+ volume") are possible but harder to interpret

**Examples**:

| First TX | Activity in Next 30 Days | Retained? |
|----------|--------------------------|-----------|
| Jan 1 | 1 tx on Jan 15 | ✅ Yes |
| Jan 1 | 10 txs on Jan 5, 10, 15, 20, 25 | ✅ Yes |
| Jan 1 | No activity | ❌ No |
| Jan 1 | 1 tx on Feb 5 (day 35) | ❌ No (outside window) |
| Jan 1 | Failed tx on Jan 10 | ❌ No (only successful txs count) |

**Why 30 Days?**
- Industry standard for retention analysis
- Long enough to see if user "sticks around"
- Short enough to get recent cohort data

**Why Only Successful Transactions?**
Failed transactions often indicate errors/bugs, not genuine engagement.

**Future Enhancements**:
- 7-day retention (short-term engagement)
- 90-day retention (long-term engagement)
- Retention tiers: 1 tx vs. 5+ txs vs. 20+ txs

---

## 10. Weekly Cohorts

### Definition
Cohorts are defined by **week of first transaction**, starting Monday.

**SQL**: `DATE_TRUNC('week', first_tx_time)` (Monday-based week)

**Rationale**:
- Weekly granularity balances noise reduction with responsiveness
- Daily cohorts = too noisy (high variance)
- Monthly cohorts = too slow (can't see trends quickly)

**Edge Case**: If a user's first tx is on Sunday, they're assigned to the week starting the previous Monday.

---

## 11. Time Ranges

### Default Time Range
**18 months** for most queries.

**Rationale**:
- Base launched Aug 2023, so 18 months = full history + buffer
- Solana has data back to 2020, but practical analysis starts ~2022

### Adjustable Ranges
Dashboard allows:
- Last 3 months
- Last 6 months
- Last 12 months (default display)
- All time

**Why Not Default to "All Time"?**
- Query performance (smaller range = faster)
- Older data may have label coverage issues

---

## 12. Known Limitations Summary

### Data Coverage
- ❌ CEX label coverage ~95% (missing some small exchanges)
- ❌ Protocol labels lag by days/weeks for new protocols
- ❌ Solana value transfers are approximated (complex tx structure)

### Behavioral Assumptions
- ❌ Contract wallets (Gnosis Safe, etc.) counted as users
- ❌ Sponsored transactions (fee = 0) excluded on Solana
- ❌ Users who receive funds but never send a tx are excluded

### Retention Limitations
- ❌ Only measures if user returned (not quality of engagement)
- ❌ 30-day window is arbitrary (7-day/90-day may be better for some use cases)

### Edge Cases
- ❌ Bridge users may be undercounted (if their first non-bridge tx is >7 days later)
- ❌ Privacy-focused users (using mixers, new addresses per tx) appear as multiple "new" users

---

## 13. Threshold Adjustment Guide

### When to Adjust Dust Thresholds

**Base**:
- If ETH < $1000: Lower to 0.0005 ETH value, 0.00005 ETH gas
- If ETH > $5000: Raise to 0.002 ETH value, 0.0002 ETH gas
- Monitor: % of transactions filtered (should be 5-15%)

**Solana**:
- If SOL < $50: Lower to 0.000005 SOL gas
- If SOL > $200: Raise to 0.00002 SOL gas
- Monitor: % of transactions filtered

### When to Adjust CEX → Self-Custody Window

- If avg time-to-first-outgoing-tx > 5 days: Increase to 10 or 14 days
- If avg time-to-first-outgoing-tx < 2 days: Decrease to 3 or 5 days

**How to Check**:
```sql
SELECT AVG(first_outgoing_time - cex_deposit_time)
FROM metric_cex_to_selfcustody_weekly
```

---

## 14. Future Refinements

### Short-Term (3 months)
- [ ] Add 7-day retention metric
- [ ] Distinguish EOAs vs. contract wallets
- [ ] Improve Solana value extraction (parse instruction data)

### Medium-Term (6 months)
- [ ] Cross-chain analysis (users on both Base + Solana)
- [ ] Wallet cohort segmentation (whales vs. retail based on first tx value)
- [ ] Geographic labels (if available from on-chain data)

### Long-Term (12 months)
- [ ] Predictive retention models (ML-based)
- [ ] LTV estimation (lifetime value of new cohorts)
- [ ] Anomaly detection (unusual spikes/drops in new users)

---

**Last Updated**: 2025-12-01
**Review Frequency**: Quarterly (or when major protocol changes occur)
