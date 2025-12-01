# Visualization Specifications

## Chart Design Guidelines

### Color Palette

**Chain Colors**:
- Base: `#0052FF` (Blue)
- Solana: `#9945FF` (Purple)

**Category Colors**:
- NFT: `#FF6B9D` (Pink)
- Game: `#00D4FF` (Cyan)
- Social: `#FFD700` (Gold)
- DEX: `#34C759` (Green)
- DeFi: `#FF9500` (Orange)
- CEX: `#FF3B30` (Red)
- Bridge: `#8E8E93` (Gray)

**Status Colors**:
- Success/Good: `#00D395` (Teal)
- Warning: `#FFD700` (Yellow)
- Error/Poor: `#FF3B30` (Red)

---

## KPI Tile Specifications

### Standard KPI Tile

**Dimensions**:
- Width: 25% of dashboard width
- Height: 120px
- Padding: 16px
- Border radius: 8px

**Typography**:
- Title: 14px, medium weight, gray
- Value: 36px, bold, color-coded
- Subtitle (if any): 12px, regular, light gray

**Example**:
```
┌──────────────────────────┐
│ Base - New Wallets (7D)  │ ← Title
│                          │
│       45,231             │ ← Value (large)
│                          │
│  ↗ +12% vs last week     │ ← Trend (optional)
└──────────────────────────┘
```

---

## Line Chart Specifications

### Standard Line Chart

**Dimensions**:
- Width: 33% of dashboard width (or 100% if solo)
- Height: 400px
- Aspect ratio: ~2:1

**Axes**:
- X-axis: Date (cohort_week)
  - Format: "MMM DD, YYYY" (e.g., "Nov 25, 2024")
  - Tick interval: Auto (weekly for 3-6mo range, monthly for 12-18mo)
  - Grid lines: Light gray, vertical every tick
- Y-axis: Count or percentage
  - Format: Comma-separated for counts (e.g., "45,231")
  - Format: Percentage with 1 decimal for rates (e.g., "23.5%")
  - Grid lines: Light gray, horizontal
  - Start from 0 (unless percentage)

**Line Styling**:
- Line width: 2px
- Smoothing: Catmull-Rom (optional, for aesthetics)
- Markers: None (unless <20 data points)
- Fill area: No (solid lines only)

**Legend**:
- Position: Top-right
- Format: "Base" (blue dot), "Solana" (purple dot)
- Interactive: Click to toggle series visibility

**Tooltip**:
- Trigger: Hover over line
- Content:
  ```
  Nov 25, 2024
  Base: 45,231 wallets
  Solana: 123,456 wallets
  ```
- Background: White with shadow
- Border: 1px solid light gray

**Example Chart**:
```
New Meaningful Wallets per Week
────────────────────────────────────────────────
150K ┤                              ╭──○ Solana
     │                          ╭───╯
100K ┤                      ╭───╯
     │                  ╭───╯
 50K ┤    ╭────────────╯     ●━━━━━ Base
     │╭───╯
   0 ┼─────────────────────────────────────────
     Aug  Oct  Dec  Feb  Apr  Jun  Aug  Oct
     2023            2024
```

---

## Stacked Bar Chart Specifications

### Consumer Categories Stacked Bar

**Dimensions**:
- Width: 66% of dashboard width
- Height: 400px

**Bars**:
- Bar width: 80% of available space
- Gap between bars: 20%
- Stack order (bottom to top): NFT, Game, Social
- Border radius: 4px (top corners only)

**Colors**:
- NFT: `#FF6B9D`
- Game: `#00D4FF`
- Social: `#FFD700`

**Axes**:
- X-axis: Date (weekly)
- Y-axis: Count (new_consumer_wallets)

**Faceting (Base vs Solana)**:
- Option 1: Side-by-side bars (Base left, Solana right)
- Option 2: Separate rows (Base top, Solana bottom)
- Recommended: Side-by-side

**Tooltip**:
```
Nov 25, 2024 - Base
NFT: 3,421 wallets
Game: 234 wallets
Social: 1,876 wallets
Total: 5,531 wallets
```

**Example Chart**:
```
First-Time Consumer Actions per Week
────────────────────────────────────────────────
     Base          Solana
      │              │
  ┌───┐          ┌───┐
  │ S │          │ S │   S = Social
  ├───┤          ├───┤   G = Game
  │ G │          │ G │   N = NFT
  ├───┤          ├───┤
  │ N │          │ N │
  └───┘          └───┘
 Week 1         Week 1
```

---

## Donut Chart Specifications

### Consumer Category Split

**Dimensions**:
- Width: 33% of dashboard width
- Height: 400px
- Donut width: 60% (inner radius = 40%, outer radius = 100%)

**Slices**:
- Order: Largest to smallest (clockwise from 12 o'clock)
- Colors: NFT (pink), Game (cyan), Social (gold)
- Border: 2px white gap between slices

**Labels**:
- Position: Outside the donut, connected with thin line
- Content: `"{Category}: {Percentage}% ({Count})"`
  - Example: "NFT: 62% (15,234)"
- Font size: 14px
- Font weight: Medium

**Center Text**:
- Line 1: "Total"
- Line 2: "24,567" (sum of all categories)
- Font size: 24px (line 2), 12px (line 1)

**Tooltip**:
```
NFT
15,234 wallets
62% of total
```

**Example Chart**:
```
   Consumer Category Split (Last 30 Days)
   ┌─────────────────────────────┐
   │                             │
   │          ╱──────╲          │
   │        ╱  Total  ╲        │  NFT: 62%
   │       │  24,567   │       │──
   │        ╲          ╱        │
   │          ╲──────╱          │
   │    ╱──────────────╲       │  Game: 23%
   │  ╱                  ╲     │──
   │ ╱                    ╲    │
   │                           │  Social: 15%
   └─────────────────────────────┘──
```

---

## Responsive Breakpoints

### Desktop (>1200px)
- KPI tiles: 4 per row
- Main charts: 3 per row
- Consumer charts: 2 per row (stacked bar 66%, donut 33%)

### Tablet (768px - 1200px)
- KPI tiles: 2 per row
- Main charts: 1 per row (stacked vertically)
- Consumer charts: 1 per row

### Mobile (<768px)
- All components: 1 per row (100% width)
- Chart height: Reduce to 300px
- Font sizes: Reduce by 10%
- Tooltip: Simplified (remove secondary info)

---

## Accessibility

### Color Contrast
- All text: WCAG AA compliant (4.5:1 minimum)
- Chart lines: 3:1 against background
- Use patterns in addition to color for critical distinctions

### Keyboard Navigation
- Tab through filters and charts
- Arrow keys to navigate chart data points
- Enter to activate tooltips
- Esc to close tooltips

### Screen Reader Support
- All charts: Provide alt text summary
- Data tables: Available as alternative to charts
- Tooltips: ARIA labels for screen readers

**Example Alt Text**:
```
"Line chart showing new meaningful wallets per week
for Base and Solana from Aug 2023 to Nov 2024.
Base grew from 5,000 to 45,000 wallets/week.
Solana grew from 50,000 to 120,000 wallets/week."
```

---

## Animation & Interaction

### Chart Loading
- Skeleton loader while query runs
- Fade in when data loads (300ms)
- No animation on chart render (data clarity > aesthetics)

### Hover Effects
- Line charts: Highlight hovered line (increase width to 3px)
- Bar charts: Lighten hovered bar by 10%
- Cursor: Change to pointer on interactive elements

### Filter Updates
- Smooth transition when data changes (500ms)
- Show loading indicator on charts being updated
- Disable interactions while loading

---

## Export Formats

### CSV Export
- Include all data points (not just visible range)
- Headers: `cohort_week, chain, metric_value`
- Date format: ISO 8601 (YYYY-MM-DD)

### PNG Export
- Resolution: 1920x1080 (full dashboard) or 800x600 (individual chart)
- DPI: 150 (web) or 300 (print)
- Background: White
- Include title and legend

---

## Performance Guidelines

### Chart Rendering
- Max data points per line: 500 (downsample if more)
- Max bars in stacked bar: 100 (use time aggregation if more)
- Debounce filter changes: 300ms

### Data Loading
- Show skeleton within 100ms
- Display data within 2 seconds (target)
- Timeout warning at 30 seconds
- Error message at 60 seconds

---

**Last Updated**: 2025-12-01
**Design System**: Based on Dune Analytics + custom specifications
