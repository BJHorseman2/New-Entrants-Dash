# Dashboard Specification

## Dashboard Layout

### Dashboard Title
**"New Crypto Entrants: Base + Solana"**

Subtitle: *Tracking real user growth, not vanity metrics*

---

## Top Row: KPI Tiles (4 tiles)

### Tile 1: Base - New Meaningful Wallets (7D)
- **Metric**: New meaningful wallets (last 7 days) - Base only
- **Visualization**: Large number with trend indicator
- **SQL**:
```sql
SELECT SUM(new_meaningful_wallets)
FROM metric_new_meaningful_wallets_weekly
WHERE chain = 'base'
AND cohort_week >= CURRENT_DATE - INTERVAL '7' DAY
```
- **Format**: Number with comma separator (e.g., "12,543")
- **Color**: Blue (#0052FF - Base brand color)

### Tile 2: Solana - New Meaningful Wallets (7D)
- **Metric**: New meaningful wallets (last 7 days) - Solana only
- **SQL**: Same as Tile 1, but `chain = 'solana'`
- **Format**: Number with comma separator
- **Color**: Purple (#14F195 - Solana brand color)

### Tile 3: CEX → Self-Custody (7D)
- **Metric**: CEX to self-custody first-timers (last 7 days) - both chains
- **SQL**:
```sql
SELECT SUM(cex_to_selfcustody_new_users)
FROM metric_cex_to_selfcustody_weekly
WHERE cohort_week >= CURRENT_DATE - INTERVAL '7' DAY
```
- **Format**: Number with comma separator
- **Color**: Green (#00D395)

### Tile 4: Latest Cohort Retention
- **Metric**: 30-day retention for most recent cohort (30+ days old)
- **SQL**:
```sql
SELECT retention_30d
FROM metric_retention_30d_weekly
ORDER BY cohort_week DESC
LIMIT 1
```
- **Format**: Percentage (e.g., "23.5%")
- **Color**: Orange if >20%, Yellow if 10-20%, Red if <10%

---

## Second Row: Main Charts (3 charts)

### Chart 1: New Meaningful Wallets (Weekly Trend)
- **Type**: Line chart
- **Data Source**: `metric_new_meaningful_wallets_weekly`
- **X-axis**: `cohort_week` (date)
- **Y-axis**: `new_meaningful_wallets` (count)
- **Series**: `chain` (Base vs Solana)
- **Colors**:
  - Base: Blue (#0052FF)
  - Solana: Purple (#9945FF)
- **Time Range**: Last 12 months by default (filterable)
- **Features**:
  - Tooltip showing exact values
  - Dual Y-axis if scale difference is >10x
  - Trend line (7-day moving average) - optional
- **Title**: "New Meaningful Wallets per Week"

### Chart 2: CEX → Self-Custody Users (Weekly Trend)
- **Type**: Line chart
- **Data Source**: `metric_cex_to_selfcustody_weekly`
- **X-axis**: `cohort_week`
- **Y-axis**: `cex_to_selfcustody_new_users`
- **Series**: `chain`
- **Colors**: Same as Chart 1
- **Time Range**: Last 12 months
- **Title**: "CEX → Self-Custody New Users per Week"

### Chart 3: 30-Day Retention by Cohort
- **Type**: Line chart with markers (or bar chart)
- **Data Source**: `metric_retention_30d_weekly`
- **X-axis**: `cohort_week`
- **Y-axis**: `retention_30d` (formatted as percentage)
- **Series**: `chain`
- **Colors**: Same as Chart 1
- **Time Range**: Last 12 months
- **Features**:
  - Reference line at 20% (good retention threshold)
  - Markers on data points
- **Title**: "30-Day Retention by Weekly Cohort"

---

## Third Row: Consumer Analysis (2 charts)

### Chart 4: Consumer-First Wallets (Weekly, by Category)
- **Type**: Stacked bar chart
- **Data Source**: `metric_consumer_firsts_weekly`
- **X-axis**: `cohort_week`
- **Y-axis**: `new_consumer_wallets` (count)
- **Stack**: `counterparty_category` (NFT, Game, Social)
- **Facet**: `chain` (side-by-side or separate rows)
- **Colors**:
  - NFT: Pink (#FF6B9D)
  - Game: Cyan (#00D4FF)
  - Social: Yellow (#FFD700)
- **Time Range**: Last 6 months
- **Title**: "First-Time Consumer Actions per Week"

### Chart 5: Consumer Category Split (Last 30 Days)
- **Type**: Donut chart (or pie chart)
- **Data Source**: Custom query:
```sql
SELECT
    counterparty_category,
    SUM(new_consumer_wallets) AS total
FROM metric_consumer_firsts_weekly
WHERE cohort_week >= CURRENT_DATE - INTERVAL '30' DAY
GROUP BY counterparty_category
```
- **Slices**: NFT, Game, Social
- **Colors**: Same as Chart 4
- **Title**: "Consumer Category Split (Last 30 Days)"
- **Features**: Show percentage + absolute count

---

## Filters Panel (Left Sidebar or Top Bar)

### Filter 1: Time Range
- **Type**: Dropdown
- **Options**:
  - Last 3 Months
  - Last 6 Months
  - Last 12 Months (default)
  - All Time
- **Applies to**: All charts except donut chart (always 30 days)

### Filter 2: Chain
- **Type**: Multi-select checkbox
- **Options**:
  - Base (checked by default)
  - Solana (checked by default)
  - Both (default)
- **Applies to**: All charts

### Filter 3: Date Range (Advanced)
- **Type**: Date picker (start date - end date)
- **Default**: Empty (uses Time Range filter instead)
- **Overrides**: Time Range dropdown if specified

---

## Dashboard Settings

### Refresh Rate
- **Auto-refresh**: Every 6 hours
- **Manual refresh**: Available via button

### Data Freshness Indicator
- **Display**: "Last updated: X hours ago" in footer
- **Source**: Dune's last query execution timestamp

### Export Options
- **CSV Export**: Available for each chart
- **Image Export**: PNG download for each chart
- **Share Link**: Public link to dashboard

---

## Responsive Design

### Desktop (>1200px)
- Top row: 4 KPI tiles in single row
- Second row: 3 charts side-by-side
- Third row: 2 charts side-by-side

### Tablet (768px - 1200px)
- Top row: 2 tiles per row (2 rows total)
- Second row: Charts stacked (1 per row)
- Third row: Charts stacked

### Mobile (<768px)
- All tiles and charts stacked vertically
- Simplified tooltips
- Horizontal scrolling for wide tables

---

## Performance Optimization

### Query Caching
- Cache results for 1 hour
- Materialized views for core tables (update daily)

### Incremental Loading
- Load KPI tiles first (fastest queries)
- Load charts progressively
- Show loading skeleton while queries run

### Query Timeouts
- Max query time: 60 seconds
- Fallback message if timeout occurs

---

## Dune-Specific Implementation Notes

### Creating the Dashboard in Dune

1. **Create Queries**:
   - Create 7 queries in Dune (3 views + 4 metrics)
   - Save each with descriptive names
   - Make them public (or team-only)

2. **Create Dashboard**:
   - Go to "Create" → "New Dashboard"
   - Name: "New Crypto Entrants: Base + Solana"

3. **Add Visualizations**:
   - Click "Add Visualization"
   - Select query
   - Choose chart type
   - Configure axes, colors, etc.
   - Position on grid

4. **Add Filters**:
   - Use Dune's parameter system
   - Add `{{TimeRange}}` and `{{Chain}}` parameters to queries
   - Link to dashboard filters

5. **Styling**:
   - Use Dune's theme system
   - Set brand colors in palette
   - Configure fonts and spacing

### Dune Query Parameters

Example parameterization:
```sql
WHERE cohort_week >= CURRENT_DATE - INTERVAL '{{TimeRange}}' MONTH
AND chain IN ({{Chain}})
```

### Dune Embedding (Optional)

For embedding in external website:
```html
<iframe
  src="https://dune.com/embeds/[dashboard-id]"
  width="100%"
  height="800px"
  frameborder="0">
</iframe>
```

---

## Testing Checklist

- [ ] All KPI tiles show recent data
- [ ] Charts render correctly on desktop
- [ ] Charts render correctly on mobile
- [ ] Filters apply correctly to all charts
- [ ] Date range picker works
- [ ] Export to CSV works
- [ ] Export to PNG works
- [ ] Share link generates correctly
- [ ] Data updates within expected timeframe
- [ ] No query errors or timeouts
- [ ] Tooltips show correct values
- [ ] Colors match brand guidelines

---

## Future Enhancements

### Phase 2 Features
- [ ] 7-day and 90-day retention metrics
- [ ] Cross-chain user analysis (users active on both Base + Solana)
- [ ] Wallet cohort segmentation (whales vs. retail)
- [ ] Geographic distribution (if available)
- [ ] LTV (lifetime value) estimation

### Phase 3 Features
- [ ] Anomaly detection (unusual spikes/drops)
- [ ] Alerts (email/Slack when metrics change >X%)
- [ ] Predictive models (forecasting new user growth)
- [ ] Competitive benchmarking (vs. other chains)

---

**Dashboard Status**: ✅ Ready for Implementation

**Estimated Setup Time**: 2-3 hours (assuming queries are tested)
