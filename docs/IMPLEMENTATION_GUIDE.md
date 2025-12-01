# Implementation Guide

## Step-by-Step Setup (Total Time: ~2-3 hours)

This guide walks you through setting up the entire New Crypto Entrants Dashboard from scratch using Dune Analytics.

---

## Phase 1: Dune Account Setup (10 minutes)

### Step 1.1: Create Dune Account
1. Go to https://dune.com
2. Click "Sign Up" (top right)
3. Choose authentication method:
   - Email + password
   - OR GitHub OAuth
   - OR Google OAuth
4. Verify email if required

### Step 1.2: Understand Dune Pricing
**Free Tier** (sufficient for this dashboard):
- 250 query execution credits per day
- Unlimited saved queries
- Public dashboards
- 48-hour data refresh

**Paid Tiers** (optional, for production use):
- Premium ($99/mo): 1000 credits/day, hourly refresh
- Pro ($399/mo): 5000 credits/day, 15-min refresh, private dashboards

**Recommendation**: Start with free tier, upgrade if dashboard gets heavy traffic.

---

## Phase 2: Create Core Views (30 minutes)

### Step 2.1: Create `core_address_first_activity` Query

1. Click "New Query" (top right)
2. Name: `core_address_first_activity`
3. Description: "First on-chain activity for all addresses (Base + Solana)"
4. Copy-paste SQL from: `sql/views/01_core_address_first_activity.sql`
5. Click "Run" to test
   - Expected runtime: 30-60 seconds
   - Expected rows: Millions (depends on chain activity)
6. If successful, click "Save"
7. Make query public: Settings → Public → Save

**Troubleshooting**:
- ❌ Error: "Table not found" → Check Dune table names (may change)
- ❌ Timeout → Add `LIMIT 10000` for testing, remove for production
- ❌ Syntax error → Ensure Dune v2 engine is selected (Settings)

### Step 2.2: Create `core_address_labels` Query

1. New Query → Name: `core_address_labels`
2. Description: "Address labels (CEX, protocol categories)"
3. Copy-paste SQL from: `sql/views/02_core_address_labels.sql`
4. Run and save (should complete in ~20 seconds)

**Note**: This query uses Dune's community labels. Coverage varies.

### Step 2.3: Create `core_first_tx_enriched` Query

1. New Query → Name: `core_first_tx_enriched`
2. Copy-paste SQL from: `sql/views/03_core_first_tx_enriched.sql`

**IMPORTANT**: Replace `{{ ref('core_address_first_activity') }}` with actual query:
```sql
-- Change this:
FROM {{ ref('core_address_first_activity') }} fa

-- To this (using your query ID):
FROM query_12345 fa  -- Replace 12345 with actual query ID
```

**How to find query ID**:
- Go to your saved query
- URL will be: `https://dune.com/queries/12345`
- Use `query_12345` in FROM clause

Repeat for `core_address_labels` references.

3. Run and save

---

## Phase 3: Create Metric Queries (40 minutes)

### Step 3.1: Create `metric_new_meaningful_wallets_weekly`

1. New Query → Name: `metric_new_meaningful_wallets_weekly`
2. Copy-paste SQL from: `sql/metrics/metric_01_new_meaningful_wallets_weekly.sql`
3. Replace `{{ ref('core_first_tx_enriched') }}` with `query_XXXXX` (your query ID)
4. Run and verify:
   - Expected columns: `cohort_week`, `chain`, `new_meaningful_wallets`
   - Expected rows: ~75-100 (18 months × 2 chains)
5. Save

**Expected Output Sample**:
```
cohort_week       | chain   | new_meaningful_wallets
2024-11-25        | base    | 45,231
2024-11-25        | solana  | 123,456
2024-11-18        | base    | 42,109
...
```

### Step 3.2: Create `metric_cex_to_selfcustody_weekly`

1. New Query → Name: `metric_cex_to_selfcustody_weekly`
2. Copy-paste SQL from: `sql/metrics/metric_02_cex_to_selfcustody_weekly.sql`
3. Replace all `{{ ref() }}` placeholders
4. Run and save

**Note**: This query is more complex (joins multiple tables), may take 60-90 seconds.

### Step 3.3: Create `metric_consumer_firsts_weekly`

1. New Query → Name: `metric_consumer_firsts_weekly`
2. Copy-paste SQL from: `sql/metrics/metric_03_consumer_firsts_weekly.sql`
3. Replace placeholders and run

**Expected Output Sample**:
```
cohort_week | chain   | counterparty_category | new_consumer_wallets
2024-11-25  | base    | nft                   | 3,421
2024-11-25  | base    | game                  | 234
2024-11-25  | base    | social                | 1,876
2024-11-25  | solana  | nft                   | 12,345
...
```

### Step 3.4: Create `metric_retention_30d_weekly`

1. New Query → Name: `metric_retention_30d_weekly`
2. Copy-paste SQL from: `sql/metrics/metric_04_retention_30d_weekly.sql`
3. Replace placeholders and run

**Note**: This query is the slowest (self-joins transaction tables), may take 90-120 seconds.

**Expected Output Sample**:
```
cohort_week | chain   | cohort_size | retained_30d | retention_30d
2024-10-21  | base    | 45,231      | 9,872        | 0.218
2024-10-21  | solana  | 123,456     | 34,567       | 0.280
...
```

---

## Phase 4: Build Dashboard (40 minutes)

### Step 4.1: Create New Dashboard

1. Click "Create" → "New Dashboard"
2. Name: "New Crypto Entrants: Base + Solana"
3. Description: "Tracking real user growth, not vanity metrics"
4. Click "Create"

### Step 4.2: Add KPI Tiles

**Tile 1: Base New Wallets (7D)**

1. Click "+ Add Visualization"
2. Select query: `metric_new_meaningful_wallets_weekly`
3. Visualization type: "Counter"
4. Configuration:
   - Value column: `new_meaningful_wallets`
   - Aggregation: SUM
   - Filter: `chain = 'base' AND cohort_week >= now() - interval '7 days'`
5. Title: "Base - New Meaningful Wallets (7D)"
6. Color: Blue (#0052FF)
7. Position: Top-left

**Repeat for Tiles 2-4** (Solana, CEX→Self-Custody, Retention) per `docs/DASHBOARD_SPEC.md`.

### Step 4.3: Add Line Charts

**Chart 1: New Meaningful Wallets (Weekly)**

1. Add Visualization → Select `metric_new_meaningful_wallets_weekly`
2. Visualization type: "Line Chart"
3. Configuration:
   - X-axis: `cohort_week`
   - Y-axis: `new_meaningful_wallets`
   - Group by: `chain`
   - Colors: Base = Blue, Solana = Purple (use color picker)
4. Title: "New Meaningful Wallets per Week"
5. Position: Row 2, full width

**Repeat for Charts 2-3** (CEX→Self-Custody, Retention) per spec.

### Step 4.4: Add Consumer Analysis Charts

**Chart 4: Consumer-First Wallets (Stacked Bar)**

1. Add Visualization → Select `metric_consumer_firsts_weekly`
2. Visualization type: "Stacked Bar Chart"
3. Configuration:
   - X-axis: `cohort_week`
   - Y-axis: `new_consumer_wallets`
   - Stack by: `counterparty_category`
   - Group by: `chain` (creates side-by-side bars)
   - Colors: NFT=Pink, Game=Cyan, Social=Yellow
4. Title: "First-Time Consumer Actions per Week"

**Chart 5: Category Split (Donut)**

1. Add Visualization
2. First, create a new query for last 30 days:
```sql
SELECT
    counterparty_category,
    SUM(new_consumer_wallets) AS total
FROM query_XXXXX  -- Your metric_consumer_firsts_weekly query ID
WHERE cohort_week >= CURRENT_DATE - INTERVAL '30' DAY
GROUP BY counterparty_category
ORDER BY total DESC
```
3. Save query as `metric_consumer_category_split_30d`
4. Add to dashboard as "Donut Chart"
5. Configuration:
   - Slice: `counterparty_category`
   - Value: `total`
   - Show percentages: ✓

### Step 4.5: Add Filters

Dune filters are dashboard-level. To add:

1. Click "Add Filter" (top of dashboard)
2. Filter 1: Time Range
   - Parameter name: `TimeRange`
   - Type: Dropdown
   - Options: `3`, `6`, `12`, `18` (months)
   - Default: `12`
3. Filter 2: Chain
   - Parameter name: `Chain`
   - Type: Multi-select
   - Options: `base`, `solana`
   - Default: Both selected

**Update Queries to Use Filters**:

Go back to each metric query and add:
```sql
WHERE cohort_week >= CURRENT_DATE - INTERVAL '{{TimeRange}}' MONTH
AND chain IN ({{Chain}})
```

---

## Phase 5: Testing & Validation (20 minutes)

### Step 5.1: Data Validation

**Sanity Checks**:

1. **Volume Check**: Do the numbers look reasonable?
   - Base: 10K-100K new wallets/week (typical)
   - Solana: 50K-500K new wallets/week
   - If 10x off, check dust thresholds

2. **Trend Check**: Do trends align with known events?
   - Base: Should see growth since Aug 2023 launch
   - Solana: May see dip during FTX collapse (Nov 2022), recovery in 2023

3. **Retention Check**: Are retention rates plausible?
   - Good: 20-30%
   - Average: 10-20%
   - If >50%: Likely a bug (too permissive)
   - If <5%: Likely a bug (too restrictive)

4. **Category Check**: Do consumer categories make sense?
   - Solana should have more gaming (Stepn, etc.)
   - Base should have more social (Farcaster, friend.tech)

### Step 5.2: Visual Testing

- [ ] All charts render without errors
- [ ] Colors match brand guidelines (Base=Blue, Solana=Purple)
- [ ] Tooltips show correct values
- [ ] Filters apply correctly
- [ ] Mobile view is readable (test on phone)

### Step 5.3: Performance Testing

- [ ] Dashboard loads in <90 seconds
- [ ] Individual queries complete in <60 seconds
- [ ] No timeout errors

**If Slow**:
- Add `LIMIT 1000` to development queries (remove for prod)
- Use Dune's materialized views (paid feature)
- Reduce time range (e.g., last 12 months instead of all time)

---

## Phase 6: Documentation & Sharing (20 minutes)

### Step 6.1: Add Dashboard Description

1. Edit dashboard settings
2. Add description:
```markdown
# New Crypto Entrants: Base + Solana

Tracking net new entrants into crypto, focusing on:
- ✅ Meaningful wallets (not bots/dust)
- ✅ CEX → self-custody "graduation"
- ✅ Consumer-first adoption (NFT/game/social)
- ✅ 30-day retention

Data sources: Base + Solana on-chain data via Dune Analytics.

Filters out vanity metrics. Shows real human growth.
```

### Step 6.2: Make Dashboard Public

1. Dashboard Settings → Visibility
2. Select "Public"
3. Copy share link (e.g., `https://dune.com/username/new-crypto-entrants`)

### Step 6.3: Create GitHub README

Update your GitHub repo's README.md with:
```markdown
# New Crypto Entrants Dashboard

**Live Dashboard**: [View on Dune](https://dune.com/username/new-crypto-entrants)

## Quick Links
- [Setup Guide](docs/IMPLEMENTATION_GUIDE.md)
- [Data Sources](docs/DATA_SOURCES.md)
- [Assumptions](docs/ASSUMPTIONS.md)
- [Dashboard Spec](docs/DASHBOARD_SPEC.md)

## Queries
1. [core_address_first_activity](https://dune.com/queries/12345)
2. [core_address_labels](https://dune.com/queries/12346)
3. [core_first_tx_enriched](https://dune.com/queries/12347)
4. [metric_new_meaningful_wallets_weekly](https://dune.com/queries/12348)
5. [metric_cex_to_selfcustody_weekly](https://dune.com/queries/12349)
6. [metric_consumer_firsts_weekly](https://dune.com/queries/12350)
7. [metric_retention_30d_weekly](https://dune.com/queries/12351)
```

---

## Phase 7: Maintenance & Monitoring (Ongoing)

### Weekly Tasks
- [ ] Check dashboard for errors
- [ ] Monitor query performance (should be <60s)
- [ ] Review data for anomalies (sudden spikes/drops)

### Monthly Tasks
- [ ] Update label coverage (check for new CEXs, protocols)
- [ ] Adjust dust thresholds if crypto prices change significantly
- [ ] Review retention trends (are they improving?)

### Quarterly Tasks
- [ ] Add new chains (if requested)
- [ ] Implement new metrics (7-day retention, cross-chain users, etc.)
- [ ] Review assumptions document (any changes needed?)

---

## Troubleshooting

### Common Errors

#### Error: "Query timeout"
**Cause**: Query too complex or Dune is slow
**Fix**:
1. Add `LIMIT 1000` for testing
2. Use shorter time ranges
3. Upgrade to Dune Premium (faster execution)

#### Error: "Table not found: base.transactions"
**Cause**: Dune table names changed
**Fix**:
1. Check Dune docs: https://docs.dune.com/data-tables
2. Update table names in SQL

#### Error: "Column 'from' not found"
**Cause**: Reserved keyword (from is SQL keyword)
**Fix**:
Use double quotes: `"from"` instead of `from`

#### Error: "Division by zero"
**Cause**: Empty cohorts (cohort_size = 0)
**Fix**:
Add CASE statement:
```sql
CASE WHEN cohort_size > 0 THEN retained / cohort_size ELSE 0 END
```

### Data Quality Issues

#### Issue: New wallet counts seem too high
**Check**: Dust thresholds may be too low
**Fix**: Increase thresholds (see `ASSUMPTIONS.md` section 2)

#### Issue: New wallet counts seem too low
**Check**: Filters may be too restrictive
**Fix**: Lower dust thresholds or remove CEX/bridge filter temporarily

#### Issue: Retention is 0% for all cohorts
**Check**: Likely a join error (not matching addresses correctly)
**Fix**: Verify `chain` field is included in all joins

#### Issue: Consumer categories show 0 wallets
**Check**: Label coverage may be poor
**Fix**: Review `labels.addresses` table, add custom labels

---

## Advanced: Custom Enhancements

### Add New Chain (e.g., Ethereum)

1. Update `core_address_first_activity`:
```sql
UNION ALL
SELECT
    'ethereum' AS chain,
    "from" AS address,
    MIN(block_time) AS first_tx_time,
    MIN_BY(hash, block_time) AS first_tx_hash
FROM ethereum.transactions
WHERE success = true AND "from" IS NOT NULL
GROUP BY "from"
```

2. Update `core_address_labels` (add Ethereum labels)
3. Update all metrics (they should automatically include new chain)
4. Update dashboard filters to include "Ethereum"

### Add 7-Day Retention

1. Copy `metric_retention_30d_weekly.sql`
2. Change to:
```sql
AND t.block_time <= c.first_tx_time + INTERVAL '7' DAY  -- Was 30
```
3. Rename to `metric_retention_7d_weekly`
4. Add to dashboard as new chart

### Add Wallet Size Segmentation

1. Update `core_first_tx_enriched`:
```sql
, CASE
    WHEN value_native >= 1 THEN 'whale'
    WHEN value_native >= 0.1 THEN 'dolphin'
    WHEN value_native >= 0.01 THEN 'shrimp'
    ELSE 'plankton'
  END AS wallet_size_category
```
2. Add filter to metrics queries
3. Create segmented charts

---

## Resources

### Dune Resources
- Dune Docs: https://docs.dune.com
- Dune Discord: https://discord.gg/dune
- Dune SQL Reference: https://docs.dune.com/query-engine/Functions-and-operators/
- Dune Community Queries: https://dune.com/browse/queries

### Chain Resources
- Base Docs: https://docs.base.org
- Base Block Explorer: https://basescan.org
- Solana Docs: https://docs.solana.com
- Solana Explorer: https://explorer.solana.com

### SQL Help
- DuckDB Docs (Dune's engine): https://duckdb.org/docs/
- PostgreSQL Docs (similar syntax): https://postgresql.org/docs/

---

## Support

### For Dashboard Issues
1. Check GitHub issues: https://github.com/[your-repo]/issues
2. Post in Dune Discord: #help channel
3. Email: [your-email]

### For Feature Requests
1. Open GitHub issue with "enhancement" label
2. Describe use case and expected behavior
3. Bonus: Include draft SQL if possible

---

**Dashboard Status**: ✅ Ready for Production

**Last Updated**: 2025-12-01

**Setup Time**: ~2-3 hours for first-time setup, ~30 minutes for experienced users

---

Good luck building! 🚀
