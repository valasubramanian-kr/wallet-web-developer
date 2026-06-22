---
# Implementation Plan: DCPPAY-20094
*Generated: 2026-06-19T10:30:00Z*

---

## Summary
Update the `Analytics.Common.PaymentMethod.FSA_HSA_CARD` enum value from `'fsa hsa card'` to `'fsa/hsa'` AND add payment method differentiation to START_NAVIGATE analytics events for ALL card type actions (Add/Edit/Delete) to enable tracking of card-type-specific button clicks as required by the JIRA story metrics and provide consistent analytics across all payment methods.

## Architectural Approach Selected
**Chosen Approach**: Option 2 - Enum Update + Targeted Test Assertions + START_NAVIGATE Analytics Enhancement

**SCOPE EXPANSION** (Added after initial plan approval):
The original plan focused only on updating the enum value. User review identified that the JIRA story requires tracking FSA/HSA-specific button clicks, which the current implementation cannot support because all "Add Card" buttons fire generic START_NAVIGATE events without payment method differentiation.

**Description**:
1. Update the enum value in `src/models/analytics.ts` line 72 from `'fsa hsa card'` to `'fsa/hsa'`
2. Add payment method differentiation to START_NAVIGATE calls for ALL card type actions by passing the payment method via the existing `componentType` parameter:
   - Credit Card: `PaymentMethod.CREDIT_CARD` ('credit card')
   - Bank Card (Debit): `PaymentMethod.BANK_CARD` ('bank card')
   - SNAP EBT: `PaymentMethod.EBT_CARD` ('ebt card')
   - Gift Card: `PaymentMethod.GIFT_CARD` ('gift card')
   - FSA/HSA: `PaymentMethod.FSA_HSA_CARD` ('fsa/hsa')
3. Update `showAddCardForm`, `showAddSnapEbtCardForm`, `showAddGiftCardForm`, `showAddFsaHsaCardForm`, `showEditCardForm`, and `showDeleteCardForm` to include payment method in analytics
4. Add explicit test assertions to verify both the enum value AND the componentType parameter for all card types

**Key Benefits**:
- Validates the exact string value sent to analytics SDK
- **Enables tracking of card-type-specific button clicks** (required by JIRA story metrics)
- **Allows calculation of**: (FSA/HSA add-card count) / # of checkout sessions
- **Allows calculation of**: # of "Add FSA/HSA card" button clicks / # of clicks on "Add Card" dropdown
- **Provides consistent analytics** across all card types (Credit, Debit, SNAP EBT, Gift, FSA/HSA)
- **Future-proofs analytics** for other teams needing similar metrics for other card types
- Aligns with user preference for test updates (from exploration phase)
- Provides regression protection if enum accidentally changed
- Uses existing `componentType` parameter (no API changes needed)
- Documents the expected value for future developers

**User Feedback Incorporated**:
- **Review Session 1**: User identified that START_NAVIGATE events must differentiate payment method for button click tracking
- Original approval: "No concerns, proceed as described" (for enum-only scope)
- Exploration phase decisions: test updates required, manual verification via browser console

**Rationale**: The JIRA story's acceptance criteria require tracking FSA/HSA-specific button clicks to calculate metrics. The current implementation fires generic START_NAVIGATE events for all card types, making it impossible to differentiate FSA/HSA clicks from Credit/Debit clicks. The `startNavigate` method already supports an optional `componentType` parameter that can be used to pass the payment method without breaking existing functionality. This approach fulfills the story requirements while maintaining backward compatibility.

## Exploration Findings Applied

**External Context**:
- BDAE team added "fsa/hsa" enum value to paymentMethod in analytics SDK
- Screenshots show 4 analytics tracking points: Add/Edit/Delete (wallet), Remove (checkout)

**Codebase Patterns**:
- Analytics system uses CardTypeToPaymentMethod enum mapping at line 75-81 in src/models/analytics.ts
- Current FSA_HSA_CARD value is 'fsa hsa card' at line 72 (only hardcoded reference in codebase)
- Reference implementations: See exploration-summary.md → Codebase Patterns → Reference Implementations table
- Reusable utilities: logPaymentMethodUpdate() at src/utils/analytics.ts:44-55

**Human Decisions**:
- Test updates: User selected "Yes, update tests (Recommended)"
- Verification: Manual testing via browser console (not analytics dashboard)
- Code search: Completed during exploration - only 1 reference found in src/models/analytics.ts

## Technical Approach
1. **Enum Update**: Update PaymentMethod.FSA_HSA_CARD from `'fsa hsa card'` to `'fsa/hsa'` in src/models/analytics.ts line 72

2. **START_NAVIGATE Enhancement for ALL Card Types**: Pass payment method via `componentType` parameter in startNavigate calls:
   - `showAddCardForm` (line ~101-104): Add `PaymentMethod.CREDIT_CARD` as 3rd parameter
   - `showAddSnapEbtCardForm` (line ~163-166): Add `PaymentMethod.EBT_CARD` as 3rd parameter
   - `showAddGiftCardForm` (line ~177-180): Add `PaymentMethod.GIFT_CARD` as 3rd parameter
   - `showAddFsaHsaCardForm` (line ~133-136): Add `PaymentMethod.FSA_HSA_CARD` as 3rd parameter
   - `showEditCardForm` (line ~194-197): Detect card type from flyout.activeScreen and pass appropriate payment method
   - `showDeleteCardForm` (line ~202-205): Detect card type from card.cardType parameter and use CardTypeToPaymentMethod mapping

3. **Testing**: Add test assertions to verify enum value AND componentType parameter in startNavigate calls for all card types

**Note on Remove Action**: The Remove action (PaymentCard.tsx handleRemove) already uses `logPaymentMethodUpdate` which fires UPDATE_PAYMENT_METHOD analytics with the payment method included. No changes needed for Remove.

## Files to Change

### New Files
None - all changes are to existing files.

### Modified Files
| File | Changes | Key Details | Reference |
|------|---------|-------------|-----------|
| src/models/analytics.ts | Update enum value line 72 | Change `FSA_HSA_CARD = 'fsa hsa card'` to `FSA_HSA_CARD = 'fsa/hsa'` | JIRA comment: "fsa/hsa" is SDK requirement |
| src/components/PaymentMethodManager/PaymentMethodManager.tsx | Add componentType to ALL startNavigate calls | **Add Card Functions**:<br>Line ~101-104 (`showAddCardForm`): Add `PaymentMethod.CREDIT_CARD`<br>Line ~133-136 (`showAddFsaHsaCardForm`): Add `PaymentMethod.FSA_HSA_CARD`<br>Line ~163-166 (`showAddSnapEbtCardForm`): Add `PaymentMethod.EBT_CARD`<br>Line ~177-180 (`showAddGiftCardForm`): Add `PaymentMethod.GIFT_CARD`<br>**Edit/Delete Functions**:<br>Line ~194-197 (`showEditCardForm`): Detect card type via activeScreen<br>Line ~202-205 (`showDeleteCardForm`): Use CardTypeToPaymentMethod mapping | Follow: `startNavigate(componentName, usageContext, componentType)` signature |
| src/utils/__tests__/analytics.test.ts | Add test assertion for FSA_HSA_CARD | Add test case to verify `PaymentMethod.FSA_HSA_CARD === 'fsa/hsa'` | Follow: existing test pattern at lines 154-173 |
| src/services/__tests__/analytics.test.ts | Add test assertions for componentType | Add test cases to verify startNavigate with componentType for all card types | Follow: existing test pattern at lines 44-73 (startNavigate tests) |
| src/components/PaymentMethodManager/__tests__/PaymentMethodManager.test.tsx | Add tests for ALL card type analytics | Verify all showAdd* functions call startNavigate with correct componentType<br>Verify showEditCardForm and showDeleteCardForm use correct componentType | Follow: existing analytics test patterns in file |

**Code Reference Format**:
- See: `src/models/analytics.ts:72` for enum definition to update
- Follow: `src/utils/__tests__/analytics.test.ts:154-173` for card type mapping test pattern
- Follow: `src/services/__tests__/analytics.test.ts:78-96` for updatePaymentMethod test pattern
- Apply: User decision from exploration-summary.md → Human Input → Test updates

## Implementation Steps
1. **Update enum value** → file: src/models/analytics.ts line 72
   - Change FSA_HSA_CARD from 'fsa hsa card' to 'fsa/hsa'

2. **Add componentType to ALL Add Card functions** → file: src/components/PaymentMethodManager/PaymentMethodManager.tsx
   - Line ~101-104 (`showAddCardForm`): Add `PaymentMethod.CREDIT_CARD` as 3rd param
   - Line ~133-136 (`showAddFsaHsaCardForm`): Add `PaymentMethod.FSA_HSA_CARD` as 3rd param
   - Line ~163-166 (`showAddSnapEbtCardForm`): Add `PaymentMethod.EBT_CARD` as 3rd param
   - Line ~177-180 (`showAddGiftCardForm`): Add `PaymentMethod.GIFT_CARD` as 3rd param

3. **Add componentType to showEditCardForm** → file: src/components/PaymentMethodManager/PaymentMethodManager.tsx line ~194-197
   - Detect card type from flyout.activeScreen:
     - `FlyoutScreens.EDIT_CARD` → `PaymentMethod.CREDIT_CARD`
     - `FlyoutScreens.EDIT_FSA_HSA_CARD` → `PaymentMethod.FSA_HSA_CARD`
     - (Gift and SNAP EBT may not have edit screens, verify and add if needed)
   - Pass appropriate payment method as componentType

4. **Add componentType to showDeleteCardForm** → file: src/components/PaymentMethodManager/PaymentMethodManager.tsx line ~202-205
   - Accept card parameter (already available)
   - Use CardTypeToPaymentMethod mapping: `CardTypeToPaymentMethod[card.cardType]`
   - Pass payment method as componentType parameter

5. **Add test assertions** → files: src/utils/__tests__/analytics.test.ts, src/services/__tests__/analytics.test.ts
   - Verify PaymentMethod.FSA_HSA_CARD === 'fsa/hsa'
   - Verify CardTypeToPaymentMethod[WalletModels.CardType.BENEFIT_CARD] === 'fsa/hsa'
   - Verify startNavigate called with componentType for ALL card types
   - Verify updatePaymentMethod with PaymentMethod.FSA_HSA_CARD

6. **Add component tests** → file: src/components/PaymentMethodManager/__tests__/PaymentMethodManager.test.tsx
   - Verify ALL showAdd* functions call startNavigate with correct componentType
   - Verify showEditCardForm calls startNavigate with correct componentType
   - Verify showDeleteCardForm calls startNavigate with correct componentType for each card type

7. **Run tests** → command: yarn test (verify all tests pass)

8. **Manual verification** → test in browser console for Add/Edit/Delete actions:
   - Verify START_NAVIGATE events include componentType for ALL card types
   - Verify UPDATE_PAYMENT_METHOD events show correct paymentMethod values

## Key Decisions
- Architectural Pattern: Enum Update + Targeted Test Assertions + START_NAVIGATE Analytics Enhancement
- Scope Expansion: Added payment method differentiation to START_NAVIGATE events for FSA/HSA button click tracking (identified during review)
- **All Card Types**: Update ALL card type actions (Credit, SNAP EBT, Gift, FSA/HSA) for consistency and future-proofing (decided in review session 2)
- Dependencies: None (no new packages added)
- Human Preferences: Test updates required, manual verification via browser console, codebase search completed (only 1 reference found)
- Test Strategy: Add assertions to existing test suites rather than creating new test files
- **Use Existing API**: Leverage existing `componentType` parameter in startNavigate method (no breaking changes)
- **Backward Compatible**: componentType is optional parameter, so existing analytics consumers not affected

## Testing (Brief Overview)
- Unit tests: Update src/utils/__tests__/analytics.test.ts to verify enum value and CardTypeToPaymentMethod mapping
- Unit tests: Update src/services/__tests__/analytics.test.ts to verify startNavigate with componentType parameter for all card types
- Component tests: Update src/components/PaymentMethodManager/__tests__/PaymentMethodManager.test.tsx to verify ALL Add/Edit/Delete functions call startNavigate with correct componentType
- Manual: Browser console verification for Add/Edit/Delete actions for ALL card types (user preference)

**Detailed test specs**:
- Test 1: Verify `Analytics.Common.PaymentMethod.FSA_HSA_CARD === 'fsa/hsa'`
- Test 2: Verify `CardTypeToPaymentMethod[WalletModels.CardType.BENEFIT_CARD] === 'fsa/hsa'`
- Test 3: Verify analyticsService.updatePaymentMethod() receives 'fsa/hsa' for FSA_HSA_CARD
- **Test 4**: Verify `showAddCardForm` calls `startNavigate` with `PaymentMethod.CREDIT_CARD` as componentType
- **Test 5**: Verify `showAddFsaHsaCardForm` calls `startNavigate` with `PaymentMethod.FSA_HSA_CARD` as componentType
- **Test 6**: Verify `showAddSnapEbtCardForm` calls `startNavigate` with `PaymentMethod.EBT_CARD` as componentType
- **Test 7**: Verify `showAddGiftCardForm` calls `startNavigate` with `PaymentMethod.GIFT_CARD` as componentType
- **Test 8**: Verify `showDeleteCardForm` uses CardTypeToPaymentMethod mapping and passes correct componentType
- **Test 9**: Verify `showEditCardForm` detects card type from activeScreen and passes correct componentType

**Follow testing patterns from**: exploration-summary.md → Testing Patterns (Jest + @testing-library/react, jest.fn() for callback verification)

## Risks & Mitigations
| Risk | Mitigation | Source |
|------|------------|--------|
| Enum value typo breaks analytics | Add explicit test assertions validating exact string 'fsa/hsa' | Chosen approach strength |
| Analytics SDK incompatibility | BDAE team confirmed "fsa/hsa" added to SDK (JIRA comment) | Technical context |
| Missed hardcoded references | Codebase search completed - only 1 reference found in analytics.ts | Exploration phase search |
| **componentType breaks existing analytics** | **componentType is optional parameter - backward compatible** | **API signature review** |
| **Edit/Delete need card type detection** | **Use flyout.activeScreen and card.cardType to detect FSA/HSA** | **Existing patterns in codebase** |
| **Inconsistent analytics across card types** | **Document decision to update FSA/HSA only; follow-up story for other types** | **Review feedback** |

**Security Considerations**:
- No PCI/eProtect impact - analytics enum value only
- No customer data exposure - analytics tracks payment method type, not card details

## Acceptance Criteria
| AC | Implementation | Verification | Notes |
|----|----------------|--------------|-------|
| AC1: Update PaymentMethod enum | File: src/models/analytics.ts line 72 | Test: analytics.test.ts assertions | BDAE SDK requires 'fsa/hsa' |
| **AC2: Track FSA/HSA Add button clicks** | **File: PaymentMethodManager.tsx line 133-136** | **Test: Component test + Manual** | **START_NAVIGATE with componentType='fsa/hsa'** |
| **AC3: Track FSA/HSA Edit button clicks** | **File: PaymentMethodManager.tsx line 194-197** | **Test: Component test + Manual** | **START_NAVIGATE with componentType='fsa/hsa'** |
| **AC4: Track FSA/HSA Delete button clicks** | **File: PaymentMethodManager.tsx line 202-205** | **Test: Component test + Manual** | **START_NAVIGATE with componentType='fsa/hsa'** |
| AC5: Verify FSA/HSA Remove analytics | No code change needed (uses logPaymentMethodUpdate) | Manual: Browser console | UPDATE_PAYMENT_METHOD already includes payment method |
| **AC6: Enable metric calculation** | **All Add/Edit/Delete actions** | **Analytics dashboard** | **Can now calculate: (FSA/HSA clicks) / (total sessions)** |

## External References
- JIRA: DCPPAY-20094 (https://kroger.atlassian.net/browse/DCPPAY-20094)
- Parent JIRA: BDAE-1999 (Analytics SDK update with "fsa/hsa" enum)
- Figma: None (no design changes)
- Confluence: None (no technical specs linked)
- Codebase: See exploration-summary.md → Critical Files Identified
- Architectural Options Considered: Option 1 (Minimal Change), Option 2 (Enum + Tests - SELECTED), Option 3 (Comprehensive Coverage)

## Revision History

### Revision 1: Initial Plan
*Generated: 2026-06-19T10:30:00Z*
- Scope: Enum update + test assertions
- Files: 3 (analytics.ts, 2 test files)
- Architectural approach: Option 2 - Enum Update + Targeted Test Assertions

### Revision 2: START_NAVIGATE Analytics Enhancement (All Card Types)
*Updated: 2026-06-19T18:30:00Z - Session 1*
*Updated: 2026-06-19T18:55:00Z - Session 2 (expanded to all card types)*

**User Feedback (Session 1)**:
- JIRA story requires tracking FSA/HSA-specific button clicks for metrics calculation
- Current implementation: All "Add Card" buttons fire generic START_NAVIGATE events without payment method differentiation
- Cannot calculate: (FSA/HSA add-card count) / # of checkout sessions
- Cannot differentiate FSA/HSA button clicks from other card type clicks

**User Feedback (Session 2)**:
- Decision: Update ALL card types for consistency (Credit, SNAP EBT, Gift, FSA/HSA)
- Rationale: Provides consistent analytics, future-proofs for other teams, enables metrics for all payment methods

**Scope Changes**:
| Change | Revision 1 | Revision 2 (FSA/HSA only) | Revision 2 (All types) |
|--------|-----------|---------------------------|------------------------|
| Files to modify | 3 files | 5 files | 5 files |
| Functions updated | None | 3 functions | 6 functions (4 Add + Edit + Delete) |
| Test files | 2 test files | 3 test files | 3 test files |
| Test specs | 3 tests | 6 tests | 9 tests |
| Complexity | Low | Low-Medium | Medium |
| Implementation steps | 5 steps | 8 steps | 8 steps |

**Key Additions**:
- Pass payment method via componentType parameter in startNavigate calls for ALL card types
- Update showAddCardForm (Credit), showAddSnapEbtCardForm (SNAP EBT), showAddGiftCardForm (Gift), showAddFsaHsaCardForm (FSA/HSA)
- Update showEditCardForm (detect card type via activeScreen) and showDeleteCardForm (use CardTypeToPaymentMethod mapping)
- Add component tests for startNavigate with componentType for ALL card types
- Enable card-type-specific button click tracking across all payment methods

**Impact**:
- Enables JIRA story metrics calculation
- Backward compatible (componentType is optional parameter)
- **Consistent analytics across all card types** (not just FSA/HSA)
- Future-proofed for other teams needing similar metrics

---
*Plan generated: 2026-06-19T10:30:00Z*
*Last updated: 2026-06-19T18:30:00Z*
*Architectural approach: Option 2 + START_NAVIGATE Analytics Enhancement*
---
