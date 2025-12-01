# Candidate Screening Guide

## How to Evaluate Applicants

Use this guide to quickly assess candidates and identify the best fit.

---

## ✅ **Red Flags (Reject Immediately)**

❌ **No Dune portfolio** - If they can't share dashboards they've built, skip them
❌ **Generic application** - Copy-paste responses, didn't read the job post
❌ **Unrealistic timeline** - Claims they can do it in "1 hour" (it takes at least 4)
❌ **No SQL experience** - This project requires SQL knowledge
❌ **Can't start within a week** - You want this done quickly

---

## 🟢 **Green Flags (Strong Candidates)**

✅ **Strong Dune portfolio** - 3+ dashboards, popular queries, good visualizations
✅ **Base or Solana experience** - Has worked with these chains before
✅ **Detailed questions** - Shows they reviewed your docs and thought about the project
✅ **Realistic timeline** - Says 4-8 hours, can deliver in 3-5 days
✅ **Clear communication** - Professional, responsive, asks good questions
✅ **Fair pricing** - $500-$1,500 range (not too cheap, not overpriced)

---

## 📊 **Portfolio Review Checklist**

When reviewing their Dune dashboards, look for:

### **Quality Indicators:**
- [ ] Dashboards are visually clean (not cluttered)
- [ ] Charts have proper titles and labels
- [ ] Data makes sense (no obvious errors)
- [ ] Multiple chart types (line, bar, area, etc.)
- [ ] Filters work correctly
- [ ] Dashboards have descriptions

### **Complexity Indicators:**
- [ ] Multi-chain dashboards (bonus)
- [ ] Complex SQL (joins, window functions, CTEs)
- [ ] Cohort analysis or retention metrics (highly relevant!)
- [ ] Custom metrics (not just copying others' queries)

### **Red Flags in Portfolio:**
- ❌ Only 1 dashboard or simple queries
- ❌ Broken dashboards (errors, no data)
- ❌ Copied queries with no modifications
- ❌ No cohesive theme or design sense

---

## 🎯 **Screening Questions to Ask**

### **Round 1: Initial Screening (Ask Everyone)**

1. **"Share 2-3 Dune dashboards you've built. Which one are you most proud of and why?"**
   - Good answer: Shares links + explains the technical challenge
   - Bad answer: Vague, no links, or links to other people's work

2. **"Have you worked with Base or Solana data on Dune before?"**
   - Good: "Yes, built [link] for Solana NFT tracking"
   - Acceptable: "No, but I've worked with Ethereum and Polygon"
   - Bad: "What's Base?"

3. **"What's your availability? When can you start and how many hours per day?"**
   - Good: "Can start tomorrow, 4-6 hours per day"
   - Acceptable: "Can start in 2-3 days, 2-3 hours per day"
   - Bad: "Maybe next week, 1 hour per day"

4. **"What's your rate for this project? Fixed price or hourly?"**
   - Good: "$800 fixed" or "$100/hr for 6-8 hours"
   - Bad: "$3,000 fixed" (overpriced) or "$50 total" (too cheap, won't deliver quality)

---

### **Round 2: Technical Validation (Top 2-3 Candidates)**

5. **"I've provided all the SQL already. Can you describe your process for implementing it in Dune?"**
   - Good answer: "I'll create queries in order (views first), test with LIMIT, replace {{ ref() }} with query IDs, then build dashboard"
   - Bad answer: "I'll just copy-paste it" (too simple, misses nuance)

6. **"The SQL uses `{{ ref() }}` syntax which Dune doesn't support. How will you handle this?"**
   - Good: "Replace with query_XXXXX references after creating each query"
   - Bad: "What's ref()?" (hasn't reviewed the code)

7. **"How will you validate the data is correct once the dashboard is built?"**
   - Good: "Check recent cohorts match known events, compare retention rates to industry benchmarks, spot-check CEX addresses"
   - Bad: "If it runs without errors, it's correct" (not thorough)

8. **"What questions do you have after reviewing the implementation guide?"**
   - Good: Specific questions about Dune limits, data freshness, label coverage
   - Bad: "No questions" (didn't read it) or "Can you explain what the dashboard does?" (very bad)

---

## 🏆 **Ideal Candidate Profile**

The perfect candidate will:
- **Portfolio**: 5+ Dune dashboards, at least one with 1000+ views
- **Experience**: Has built cohort analysis or retention dashboards before
- **Availability**: Can start within 24-48 hours, deliver in 3-5 days
- **Communication**: Responds within a few hours, asks clarifying questions
- **Price**: $600-$1,000 (fair for 6-8 hours of work at $100-150/hr)
- **Bonus**: Has worked with Base or Solana, understands CEX flows

---

## 💰 **Pricing Expectations**

### **Fair Market Rates:**

| Experience Level | Hourly Rate | Fixed Price (6 hrs) | Timeline |
|------------------|-------------|---------------------|----------|
| Junior Dune Dev | $50-$75/hr | $300-$450 | 8-10 hrs |
| Mid-level | $75-$125/hr | $450-$750 | 6-8 hrs |
| Senior | $125-$200/hr | $750-$1,200 | 4-6 hrs |

**Red Flags:**
- ❌ Below $300 total: Quality will suffer
- ❌ Above $2,000: Overpriced for this scope
- ✅ Sweet spot: $600-$1,000 for experienced mid-level dev

---

## 🔍 **How to Verify Portfolio**

### **Check Dune Profile:**
1. Click their Dune username
2. Go to their "Queries" tab
3. Look for:
   - Number of queries (20+ is good)
   - Stars on queries (community validation)
   - Recent activity (active in last 30 days)

### **Check Dashboard Quality:**
1. Open 2-3 of their dashboards
2. Test filters (do they work?)
3. Hover over charts (are tooltips informative?)
4. Check query runtime (under 60s is good)
5. Read dashboard description (is it clear?)

### **Verify It's Their Work:**
- Check query author (should match their username)
- Look for "Forked from" (some forking is OK, but they should have originals too)
- Check commit history (did they actually write the SQL?)

---

## 📝 **Interview Script (15-minute call)**

### **Opening (2 min):**
"Thanks for applying! I've reviewed your portfolio—[mention specific dashboard]. Let's discuss the project briefly."

### **Questions (10 min):**

1. **"Walk me through how you'd approach this project, step by step."**
   - Listen for: structured thinking, mentions testing, knows Dune workflow

2. **"What challenges do you anticipate?"**
   - Good: Mentions query performance, label coverage, Solana complexity
   - Bad: "No challenges, it's straightforward"

3. **"Tell me about a Dune dashboard you built that's similar to this one."**
   - Look for: Cohort analysis, multi-chain, retention metrics experience

4. **"If you encounter a query timeout, how would you debug it?"**
   - Good: Add LIMIT for testing, check indexes, reduce time range, optimize joins
   - Bad: "Just wait or try again"

### **Closing (3 min):**
"Great! A few logistics:
- When can you start?
- What's your final price?
- How will you communicate progress? (daily updates, Slack, etc.)
- Any questions for me?"

---

## ✅ **Final Decision Matrix**

Score each candidate (1-5) on:

| Criteria | Weight | Candidate A | Candidate B | Candidate C |
|----------|--------|-------------|-------------|-------------|
| Portfolio Quality | 30% | ___ | ___ | ___ |
| Relevant Experience | 25% | ___ | ___ | ___ |
| Availability/Speed | 20% | ___ | ___ | ___ |
| Communication | 15% | ___ | ___ | ___ |
| Price | 10% | ___ | ___ | ___ |
| **Total** | 100% | ___ | ___ | ___ |

**Scoring Guide:**
- 5 = Excellent (exceeds expectations)
- 4 = Good (meets all requirements)
- 3 = Acceptable (meets most requirements)
- 2 = Weak (concerns)
- 1 = Poor (red flags)

**Decision:**
- Score 4.0+: Hire immediately
- Score 3.0-3.9: Consider if no better options
- Score <3.0: Pass

---

## 🚩 **Common Scams to Avoid**

❌ **Portfolio padding**: They link to popular dashboards they didn't create
   - *Check*: Verify author on Dune

❌ **Bait and switch**: Quote low price, then add "extra" fees
   - *Prevent*: Get fixed price upfront, use escrow

❌ **Outsourcing**: They hire someone cheaper to do the work
   - *Prevent*: Require video calls, ask technical questions

❌ **Slow-walking**: Deliberately work slowly to bill more hours
   - *Prevent*: Use fixed price, set clear milestones

---

## 📅 **Hiring Timeline**

**Day 1-2**: Post job, collect applications
**Day 2-3**: Screen portfolios, ask initial questions
**Day 3-4**: Interview top 2-3 candidates
**Day 4**: Make offer, sign contract
**Day 5-9**: Developer implements dashboard
**Day 10**: Review, request revisions if needed
**Day 11**: Final approval and payment

**Total**: ~2 weeks from posting to completion

---

## 💡 **Pro Tips**

1. **Test task**: Ask finalists to explain how they'd optimize one specific query (include the query)

2. **Milestone payments**:
   - 30% upfront
   - 40% when queries are working
   - 30% when dashboard is complete

3. **Communication**: Set expectation for daily updates (even if just "still working on X")

4. **Ownership**: Clarify that you own all code/queries (should be default, but state it)

5. **Revisions**: Include 1-2 rounds of minor revisions in the contract

---

**Good luck hiring! If you need help evaluating a specific candidate, send me their portfolio and I'll give you my assessment.** 🎯
