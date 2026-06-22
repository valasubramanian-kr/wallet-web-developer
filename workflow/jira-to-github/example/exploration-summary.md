---
# Exploration Summary: DCPPAY-20094
*Generated: 2026-06-19T00:00:00Z*

---

## External Context
No Figma/Confluence links found in current-issue.md - external context exploration skipped

---

## Codebase Patterns

### Repo Context Patterns

The repository is a React/TypeScript library with Zustand state management and Singleton-decorated service classes. Analytics are tracked through a centralized `AnalyticsService` and utility helper functions. The CLAUDE.md documents that services use Axios with shared interceptors, and testing uses Jest with @testing-library/react.

**Architecture**:
- Services layer: Singleton-decorated classes (AnalyticsService, WalletService) handle API communication
- State management: Zustand store with slices (walletSlice, flyoutSlice, checkoutSlice, etc.)
- Analytics: Centralized callback-based system via configSelectors.getAnalyticsConfig()

**Testing Approach**:
- Jest 29 + ts-jest, jsdom environment with @testing-library/react
- Services mocked via jest.mock() with jest.fn() for callback verification
- Test location: co-located __tests__/ directories with source files

**Error Handling**:
- AnalyticError type with errorCategory, errorDescription, errorEndpoint, errorResponseCode
- Service errors wrapped in NetworkModels.ServiceError with customerErrorMessage
- logUserConstraintError() and logValidationErrors() utilities for error analytics

**Analytics**:
- callback-based: configSelectors.getAnalyticsConfig(state).callback(analytic)
- UPDATE_PAYMENT_METHOD fired on add/edit/delete/select/remove operations
- CardTypeToPaymentMethod enum maps WalletModels.CardType to PaymentMethod values

### Reference Implementations

| File | Component/Function | Purpose | Key Pattern |
|------|-------------------|---------|-------------|
| src/components/DeleteCardForm/DeleteCardForm.tsx:26-33 | deleteCardAnalytic() | Tracks DELETE action | Calls analyticsService.updatePaymentMethod() with UPDATE_PAYMENT_METHOD context |
| src/components/PaymentCard/PaymentCard.tsx:111-122 | handleRemove() | Tracks REMOVE action | Calls logPaymentMethodUpdate() with UpdateType.REMOVE via getCardType() |
| src/hooks/state/useCardActions.ts:52-56 | addSnapEbtCard/addGiftCard | Tracks ADD action | Calls analyticsService.updatePaymentMethod() with UpdateType.ADD |

### Reusable Utilities

| File | Function | Purpose |
|------|----------|---------|
| src/utils/analytics.ts:44-55 | logPaymentMethodUpdate() | Maps cardType to PaymentMethod via CardTypeToPaymentMethod enum, calls analyticsService.updatePaymentMethod() |
| src/utils/wallet.ts | getCardType() | Extracts CardType from card object, handles BENEFIT_CARD mapping |
| src/utils/analytics.ts:80-86 | logStartNavigate() | Logs START_NAVIGATE events with optional componentType |

### Testing Patterns

| Test File | Pattern | Notes |
|-----------|---------|-------|
| src/services/__tests__/analytics.test.ts:78-96 | updatePaymentMethod() | Mocks analyticsService.updatePaymentMethod(); verifies componentName, usageContext, paymentMethod, updateType |
| src/utils/__tests__/analytics.test.ts:138-172 | logPaymentMethodUpdate() | Tests CardTypeToPaymentMethod mapping for CREDIT_CARD, GIFT_CARD, EBT_CARD card types |

### Critical Files Identified
- src/models/analytics.ts — PaymentMethod enum (line 72: FSA_HSA_CARD = 'fsa hsa card')
- src/utils/analytics.ts — logPaymentMethodUpdate() utility
- src/services/analytics.ts — AnalyticsService.updatePaymentMethod() method
- src/components/DeleteCardForm/DeleteCardForm.tsx — DELETE action pattern
- src/components/PaymentCard/PaymentCard.tsx — REMOVE/SELECT action patterns
- src/hooks/state/useCardActions.ts — ADD action pattern

### Summary
The analytics system uses a CardTypeToPaymentMethod mapping (Analytics.Common.PaymentMethod enum) to track payment method operations. Current FSA_HSA_CARD value is 'fsa hsa card' (line 72 in models/analytics.ts), which must be updated to 'fsa/hsa' per the issue requirement. The logPaymentMethodUpdate() utility and AnalyticsService.updatePaymentMethod() are called from delete, remove, add, edit, and select handlers across components.

---

## Attachments Analysis

### Files Analyzed

| File | Type | Description |
|------|------|-------------|
| FSA Add and Delete Checkout.png | Screenshot | FSA/HSA card section showing Add and Delete buttons |
| FSA Edit card checkout.png | Screenshot | FSA card with Edit and Delete actions, expired state |
| FSA Remove card Checkout.png | Screenshot | Checkout payment selection with Remove button |

### Screenshots/Mockups

**FSA Add and Delete Checkout.png**:
- Shows: FSA/HSA payment section with two saved cards
- Components: Card items (Mastercard FSA, Mastercard HSA), Delete buttons, Add FSA/HSA Card link
- States: Normal state with 2-card maximum limit warning message
- Key details: Warning text "A maximum of 2 FSA/HSA cards can be saved. To add a new FSA/HSA card, you will need to delete another one."
- Analytics targets: "Add FSA/HSA Card" link (circled), "Delete" buttons (circled)

**FSA Edit card checkout.png**:
- Shows: Single FSA card with action buttons and expired state
- Components: Card display (Mastercard FSA ending 8997, Exp. 12/28), Edit button, Delete button
- States: Expired card state with pink warning banner
- Key details: Error message "Expired. Please update your payment info."
- Analytics targets: "Edit" button (circled), "Delete" button (circled)

**FSA Remove card Checkout.png**:
- Shows: Checkout payment method selection screen
- Components: Selected FSA card (Mastercard ending 1234), backup Visa card, "Add or Change Payment Method" button
- States: Active checkout session with FSA card selected
- Key details: "Remove" button for selected payment, informational text about FSA/HSA extra charges
- Analytics targets: "Remove" button (circled)

### Design Patterns Identified
- Consistent button placement: Edit/Delete/Remove actions right-aligned on card items
- Warning patterns: Pink banner for expired cards, info message for card limits
- Card display format: "[Brand] ([Type])" e.g., "Mastercard (FSA)"
- Contextual actions: Delete in card management, Remove in checkout selection

### Technical Specifications Extracted
- FSA/HSA card limit: Maximum 2 cards can be saved
- Card types supported: FSA and HSA as distinct card types
- Action types requiring analytics: Add, Edit, Delete (wallet management), Remove (checkout)
- Payment method enum value: Should be "fsa/hsa" per JIRA comment
- Card labeling: Cards display as "Mastercard (FSA)" or "Mastercard (HSA)"

### Key Information Extracted
- **Add action**: "Add FSA/HSA Card" link triggers card add flow (requires analytics)
- **Edit action**: "Edit" button on existing FSA/HSA cards (requires analytics)
- **Delete action**: "Delete" button in wallet/card management context (requires analytics)
- **Remove action**: "Remove" button in checkout payment selection (requires analytics)
- **Card type identification**: Cards are labeled with (FSA) or (HSA) suffix
- **Expired state**: Cards show expiration warnings with Edit/Delete options still available
- **Checkout context**: FSA/HSA cards used as primary payment with backup method requirement

### Summary
Screenshots demonstrate four distinct analytics tracking points for FSA/HSA cards: Add link, Edit button, Delete button (wallet context), and Remove button (checkout context). The enum value `Analytics.Common.PaymentMethod.FSA_HSA_CARD` must be updated to "fsa/hsa" to properly track these payment method interactions across both Checkout and Wallet applications.

---

## Human Input

### Clarification Questions

**Questions Asked**:
1. **Test updates**: Should we update existing tests to verify the new 'fsa/hsa' enum value?
   - Options: Yes update tests (Recommended), No tests not needed, Add new test coverage

2. **Verification**: How should we verify this analytics change works correctly after deployment?
   - Options: Manual testing only, Analytics dashboard check (Recommended), Both manual and dashboard

3. **Code search**: Are there any other code locations that might hardcode or reference the old 'fsa hsa card' value?
   - Options: Yes search needed (Recommended), No enum only

**Answers Received**:
1. **Test updates**: Yes, update tests (Recommended)
   - Rationale: Update test assertions to verify PaymentMethod.FSA_HSA_CARD equals 'fsa/hsa'

2. **Verification**: Manual testing only
   - Rationale: Test add/edit/delete/remove actions and check browser console

3. **Code search**: Yes, search needed (Recommended)
   - Rationale: Search codebase for 'fsa hsa card' string references and update if found

### Additional Context

User confirmed no additional context to provide.

### Implementation Preferences
- Update existing tests to verify new enum value 'fsa/hsa'
- Perform manual testing to verify analytics tracking (browser console)
- Search codebase for hardcoded 'fsa hsa card' references

### Key Decisions Made
- Test coverage: Update existing test files to assert new enum value
- Verification approach: Manual testing via browser console (not analytics dashboard)
- Code cleanup: Search for and update any hardcoded string references to old value

---

## Key Constraints

**Design Constraints**:
- None identified (screenshots are for context, not design changes)

**Technical Constraints**:
- Analytics SDK requirement: BDAE team added "fsa/hsa" enum value to paymentMethod
- Enum value must match SDK exactly: "fsa/hsa" (lowercase, forward slash separator)
- Analytics callback system: Must use existing configSelectors.getAnalyticsConfig(state).callback()
- Testing framework: Jest 29 with @testing-library/react (no changes to test infrastructure)

**User Preferences**:
- Test updates required for new enum value
- Manual verification via browser console
- Thorough code search for hardcoded references

---

## Critical Files Identified

**From Codebase Patterns**:
- src/models/analytics.ts (line 72: FSA_HSA_CARD enum definition)
- src/utils/analytics.ts (logPaymentMethodUpdate utility)
- src/services/analytics.ts (AnalyticsService.updatePaymentMethod method)
- src/components/DeleteCardForm/DeleteCardForm.tsx (DELETE action pattern)
- src/components/PaymentCard/PaymentCard.tsx (REMOVE/SELECT action patterns)
- src/hooks/state/useCardActions.ts (ADD action pattern)

**From Attachments**:
- workflow/jira-to-github/20094/attachments/FSA Add and Delete Checkout.png
- workflow/jira-to-github/20094/attachments/FSA Edit card checkout.png
- workflow/jira-to-github/20094/attachments/FSA Remove card Checkout.png

**From Human Input**:
- None mentioned

**Test Files to Update**:
- src/services/__tests__/analytics.test.ts (updatePaymentMethod test)
- src/utils/__tests__/analytics.test.ts (logPaymentMethodUpdate test)

---

## Summary

Key Findings:
- External: Skipped - no external links
- Patterns: Analytics system uses CardTypeToPaymentMethod enum mapping, FSA_HSA_CARD currently 'fsa hsa card' at line 72 in models/analytics.ts, needs update to 'fsa/hsa'
- Attachments: Screenshots show 4 analytics tracking points (Add/Edit/Delete/Remove) for FSA/HSA cards in Checkout and Wallet
- Human: User confirmed test updates needed, manual verification required, and codebase search for hardcoded references

---
*Exploration completed with 2/3 agents spawned (Agent 1: Skipped, Agent 2: spawned, Agent 3: spawned)*
