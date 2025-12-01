# New Entrants to Crypto Dashboard
**Base + Solana Analytics**

## Overview

This is a production-grade analytics dashboard that tracks **net new entrants** into the crypto ecosystem, focusing on Base and Solana chains.

The goal is to answer: **"Are there actually new humans entering crypto, or are we just recycling the same degens and bots?"**

## Platform Choice: Dune Analytics

**Recommended Platform:** Dune Analytics

**Justification:**
- ✅ Native support for both Base (EVM) and Solana
- ✅ Excellent community and pre-existing labels (CEX addresses, protocols)
- ✅ Fast query performance with materialized views
- ✅ Rich visualization capabilities
- ✅ Free tier available for development
- ✅ Active development and regular schema updates
- ✅ Better Solana support than Flipside (more complete transaction data)
- ✅ Easier to share dashboards publicly

## Key Metrics

### 1. New "Meaningful" Wallets (Weekly)
- Filters out dust transactions and bot activity
- Excludes wallets that only interact with CEX/bridge contracts
- Tracks genuine new user acquisition

### 2. CEX → Self-Custody First-Timers (Weekly)
- Identifies users moving from centralized exchanges to self-custody
- Tracks the first independent transaction after CEX withdrawal
- Key indicator of users "graduating" to true crypto usage

### 3. First-Time Consumer Actions (Weekly)
- Tracks wallets whose first interaction is with:
  - NFT marketplaces/contracts
  - Gaming protocols
  - Social platforms
- Identifies consumer-first vs. finance-first entrants

### 4. 30-Day Retention
- Cohort analysis of new wallets
- Measures if new entrants stick around
- Critical for understanding sustainable growth vs. one-time users

## Project Structure

```
New-Entrants-Dash/
├── README.md                           # This file
├── docs/
│   ├── IMPLEMENTATION_GUIDE.md        # Step-by-step setup guide
│   ├── DATA_SOURCES.md                # Dune tables and schema reference
│   ├── ASSUMPTIONS.md                 # Filtering logic and thresholds
│   └── DASHBOARD_SPEC.md              # Dashboard layout and components
├── sql/
│   ├── views/
│   │   ├── 01_core_address_first_activity.sql
│   │   ├── 02_core_address_labels.sql
│   │   └── 03_core_first_tx_enriched.sql
│   ├── metrics/
│   │   ├── metric_01_new_meaningful_wallets_weekly.sql
│   │   ├── metric_02_cex_to_selfcustody_weekly.sql
│   │   ├── metric_03_consumer_firsts_weekly.sql
│   │   └── metric_04_retention_30d_weekly.sql
│   └── helpers/
│       ├── base_cex_addresses.sql
│       └── solana_cex_addresses.sql
└── dashboard/
    ├── dashboard_config.json          # Dashboard configuration
    └── visualization_specs.md         # Chart specifications
```

## Quick Start

### Prerequisites
- Dune Analytics account (free tier works)
- Basic SQL knowledge for customization

### Setup (5 minutes)

1. **Create Dune Account**: Sign up at [dune.com](https://dune.com)

2. **Create Queries**:
   - Copy each SQL file from `sql/views/` and `sql/metrics/`
   - Create a new query in Dune for each file
   - Run queries in order (views first, then metrics)

3. **Build Dashboard**:
   - Create a new dashboard in Dune
   - Add visualizations using the metric queries
   - Follow `docs/DASHBOARD_SPEC.md` for layout

4. **Customize**:
   - Adjust thresholds in `docs/ASSUMPTIONS.md`
   - Modify filtering logic as needed

## Data Model

### Core Views

#### 1. `core_address_first_activity`
- One row per (chain, address)
- Captures the very first on-chain transaction
- Foundation for all cohort analysis

#### 2. `core_address_labels`
- One row per (chain, address)
- Categorizes addresses: CEX, bridge, contract, DEX, NFT, game, social
- Uses Dune's community labels + custom logic

#### 3. `core_first_tx_enriched`
- Joins first activity with transaction details
- Enriches with counterparty labels
- Includes value and gas metrics

### Metrics Queries

Each metric query builds on the core views to produce weekly aggregations ready for visualization.

## Key Assumptions & Thresholds

### Dust Filtering
- **Base**: Transactions with value < 0.001 ETH OR gas < 0.0001 ETH are considered dust
- **Solana**: Transactions with value < 0.01 SOL OR fees < 0.00001 SOL are considered dust

### Label Priority (when multiple labels exist)
1. CEX (highest priority)
2. Bridge
3. DEX
4. NFT
5. Game
6. Social
7. DeFi
8. Other
9. Unknown (lowest priority)

### CEX → Self-Custody Definition
- First incoming tx is from a known CEX address
- First outgoing tx (within 7 days) goes to non-CEX, non-bridge address
- Indicates user taking true self-custody

### Retention Definition
- "Active" = any on-chain transaction
- Measured from day 1-30 after first transaction
- Simple but effective proxy for engagement

## Dashboard Components

### Top Row Charts
1. **New Meaningful Wallets** - Line chart, weekly trend by chain
2. **CEX → Self-Custody Users** - Line chart, weekly trend by chain
3. **30-Day Retention** - Line/bar chart, cohort retention % by chain

### Second Row Charts
4. **Consumer-First Wallets** - Stacked bar, weekly by category (NFT/game/social)
5. **Category Split** - Donut chart, last 30 days breakdown

### KPI Tiles
- New meaningful wallets (last 7 days) - Base
- New meaningful wallets (last 7 days) - Solana
- CEX → self-custody (last 7 days) - Combined
- Latest cohort 30-day retention

### Filters
- Time range: Last 3M / 6M / 12M / All
- Chain: Base / Solana / Both

## Performance Expectations

- **Query Runtime**: < 60 seconds for standard time ranges (last 12 months)
- **Dashboard Load**: < 90 seconds for initial load
- **Data Freshness**: Dune updates every ~15 minutes
- **Historical Coverage**:
  - Base: Since August 2023 (mainnet launch)
  - Solana: Since 2020 (but practical analysis from 2022+)

## Known Limitations

### Label Coverage
- CEX labels: ~95% coverage of major exchanges (Binance, Coinbase, Kraken, etc.)
- Protocol labels: ~80% coverage (major DEXs, NFT markets, games)
- Long-tail protocols may be labeled as "unknown"

### Edge Cases
- Multi-sig wallets counted as single addresses
- Smart contract wallets (Gnosis Safe, etc.) may skew metrics
- Solana: Program-owned accounts vs. user wallets sometimes ambiguous
- Bridge transactions: Some bridges use different patterns (may not catch all)

### Data Quality
- Relies on Dune's labeling accuracy
- Historical labels may be incomplete (older transactions)
- CEX deposit addresses change over time (may miss some old patterns)

## Extending the Dashboard

### Adding New Chains
1. Add chain to `core_address_first_activity` (modify UNION query)
2. Update label sources in `core_address_labels`
3. Add chain-specific dust thresholds
4. Update dashboard filters

### Adding New Metrics
1. Build on existing core views
2. Follow weekly aggregation pattern
3. Add to dashboard with appropriate visualization

### Improving Labels
1. Contribute to Dune community labels: [dune.com/labels](https://dune.com/labels)
2. Add custom label logic to `core_address_labels`
3. Submit PR with updated SQL

## Support & Resources

- **Dune Docs**: [docs.dune.com](https://docs.dune.com)
- **Dune Discord**: [discord.gg/dune](https://discord.gg/dune)
- **Base Docs**: [docs.base.org](https://docs.base.org)
- **Solana Docs**: [docs.solana.com](https://docs.solana.com)

## License

MIT License - Feel free to fork, modify, and use for your own analytics needs.

## Contributing

Improvements welcome! Key areas:
- Better CEX detection logic
- More granular protocol categorization
- Advanced retention metrics (7-day, 90-day)
- Cross-chain analysis (users active on both Base + Solana)

---

**Built for understanding real crypto adoption, not vanity metrics.** 🔍
