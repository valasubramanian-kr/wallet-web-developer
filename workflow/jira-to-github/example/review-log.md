# Review Log: DCPPAY-20094
*Review session tracking for implementation plan*

---

## Review Session 1 - 2026-06-19T18:30:00Z

### Feedback Provided

User identified critical scope gap in the implementation plan:

1. **JIRA story requires tracking FSA/HSA-specific button clicks**, not just updating the enum value
2. **Current implementation problem**: All "Add Card" buttons (Credit/Debit, SNAP EBT, Gift, FSA/HSA) send generic START_NAVIGATE events without differentiating the payment method in the analytics payload
3. **Metrics cannot be calculated**:
   - (FSA/HSA add-card count) / # of checkout sessions
   - # of "Add FSA/HSA card" button clicks / # of clicks on "Add Card" dropdown
4. **Requirement**: Analyze and update Add, Edit, Delete, and Remove navigation analytics events to include payment method differentiation

### User Selection
Option: Provide review comments (direct argument)

**Feedback Quote**:
> "As story suggests, we also needs track number of "Add FSA/HSA card" button clicks. I believe as of now, all the Add card buttons for (Credit/Debit, SNAP EBT, Gift, FSA/HSA) send a generic start-navigate analytic event, doesn't differentiate what type of the card (payment method) is adding in the analytic payload. Analyse the scenarios of Add, Edit, Delete and Remove navigations and it's analytic event."

### Code Investigation Findings

**Confirmed user's analysis**:

From `PaymentMethodManager.tsx`:
```diff
Line 101-104: showAddCardForm (Credit/Debit)
  analyticsService.startNavigate(
    Analytics.Common.ComponentName.WALLET_ADD_CARD,
    Analytics.Common.UsageContext.ADD_CARD
  );

Line 133-136: showAddFsaHsaCardForm (FSA/HSA)
  analyticsService.startNavigate(
    Analytics.Common.ComponentName.WALLET_ADD_CARD,  // SAME!
    Analytics.Common.UsageContext.ADD_CARD            // SAME!
  );
```

**Solution identified**: `startNavigate` method already supports optional `componentType?: string` parameter (line 40 in analytics.ts) that can be used to pass payment method for differentiation.

### Changes Made

| Section | Update | Impact |
|---------|--------|--------|
| Summary | Added START_NAVIGATE analytics enhancement scope | Clarifies full scope |
| Architectural Approach | Documented scope expansion, added START_NAVIGATE details | Major update |
| Technical Approach | Added 3-step approach (enum + startNavigate enhancement + testing) | Significant expansion |
| Files to Change | Added PaymentMethodManager.tsx, PaymentMethodManager.test.tsx | 2 new files |
| Implementation Steps | Expanded from 5 to 8 steps | More detailed |
| Key Decisions | Added scope expansion, FSA/HSA only, use existing API | Documented decisions |
| Testing | Added 3 new test specs for componentType parameter | Enhanced coverage |
| Acceptance Criteria | Added AC2-AC6 for button click tracking | Aligned with JIRA |
| Risks & Mitigations | Added 3 new risks | Comprehensive |
| Revision History | Added Revision 2 section | Audit trail |

### Scope Impact

| Metric | Before | After | Delta |
|--------|--------|-------|-------|
| **Files to modify** | 3 | 5 | +2 |
| **Implementation steps** | 5 | 8 | +3 |
| **Test specs** | 3 | 6 | +3 |
| **Complexity** | Low | Low-Medium | +1 level |
| **Components changed** | 0 | 1 (PaymentMethodManager) | +1 |

### Status
Plan revised → pending approval (iteration 2)

**Next Steps**:
- User to review updated plan
- Decide if ALL card types should be updated (Credit/Debit, SNAP EBT, Gift) or FSA/HSA only
- Approve plan or provide additional feedback

---

## Review Session 2 - 2026-06-19T18:55:00Z

### Question Asked

**User**: "Should we update ALL card types or ONLY FSA/HSA?"

**Proposed Options**:
- FSA/HSA only (current plan)
- Update all card types for consistency:
  - Credit/Debit → 'credit card' / 'bank card'
  - SNAP EBT → 'ebt card'
  - Gift → 'gift card'
  - FSA/HSA → 'fsa/hsa'

### User Selection
Option: Update ALL card types for consistency

### Rationale
- **Consistency**: Provides uniform analytics pattern across all payment methods
- **Future-proofing**: Other teams may need similar metrics for other card types
- **Complete solution**: Fixes the generic START_NAVIGATE issue comprehensively
- **Low additional risk**: componentType parameter is optional and backward compatible

### Changes Made

| Section | Update | Impact |
|---------|--------|--------|
| Summary | "ALL card type actions" instead of "FSA/HSA card actions" | Clarifies full scope |
| Description | Listed all 5 payment method types with enum values | More detailed |
| Key Benefits | Added "consistent analytics" and "future-proofs" | Better justification |
| Technical Approach | Expanded to 6 functions (4 Add + Edit + Delete) | Comprehensive |
| Modified Files | Updated PaymentMethodManager.tsx to show all Add functions | More accurate |
| Implementation Steps | Step 2 now covers all 4 Add functions | More detailed |
| Key Decisions | Changed "FSA/HSA Only" to "All Card Types" | Major decision change |
| Testing | Expanded from 6 to 9 test specs | Comprehensive coverage |
| Revision History | Updated Revision 2 with session 2 details | Audit trail |

### Scope Impact

| Metric | Revision 2 (FSA/HSA only) | Revision 2 (All types) | Delta |
|--------|---------------------------|------------------------|-------|
| **Functions to update** | 3 functions | 6 functions | +3 |
| **Test specs** | 6 tests | 9 tests | +3 |
| **Add functions updated** | 1 (FSA/HSA) | 4 (All types) | +3 |
| **Complexity** | Low-Medium | Medium | +1 level |

### Status
Plan revised → pending approval (iteration 3)

**Next Steps**:
- User to review updated plan with ALL card types
- Approve plan or provide additional feedback
- Proceed to implementation

---

## Review Session 3 - 2026-06-19T19:05:00Z

### User Selection
Option: Approve and continue

### Status
✓ **Plan approved after 3 iterations**

### Final Scope Summary

**Implementation scope**:
- Update FSA_HSA_CARD enum value from 'fsa hsa card' to 'fsa/hsa'
- Add payment method differentiation to START_NAVIGATE analytics for ALL card types:
  - Credit Card: 'credit card'
  - SNAP EBT: 'ebt card'
  - Gift Card: 'gift card'
  - FSA/HSA: 'fsa/hsa'
- Update 6 functions in PaymentMethodManager.tsx (4 Add + Edit + Delete)
- Add 9 test specs across 3 test files
- Complexity: Medium

**Files to modify**: 5 files
**Implementation steps**: 8 steps
**Estimated impact**: Medium (6 functions, comprehensive analytics enhancement)

### Iterations Summary

| Iteration | Focus | Key Decision |
|-----------|-------|--------------|
| 1 | Initial plan | Enum update + targeted tests |
| 2 | Scope expansion | Add START_NAVIGATE analytics for FSA/HSA |
| 3 | Consistency | Expand to ALL card types (approved) |

### Next Steps

1. **Run `/branch`** - Create development branch for DCPPAY-20094
2. **Run `/code`** - Implement the approved plan
3. **Manual verification** - Test in browser console for all card types

---

*Review log generated: 2026-06-19T18:30:00Z*
*Updated: 2026-06-19T18:55:00Z*
*Approved: 2026-06-19T19:05:00Z*
