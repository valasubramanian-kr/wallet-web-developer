# Development Branch: dcppay-20094-fsa-hsa-analytics

## Branch Information

- **Branch Name**: `dcppay-20094-fsa-hsa-analytics`
- **JIRA Issue**: DCPPAY-20094
- **JIRA Summary**: Web> Analytics - FSA/HSA Payment Add/Delete/Edit/Remove in Checkout and Wallet
- **Created From**: main
- **Created At**: 2026-06-19T19:10:00Z

## JIRA Summary

Update the `Analytics.Common.PaymentMethod.FSA_HSA_CARD` enum value from `'fsa hsa card'` to `'fsa/hsa'` AND add payment method differentiation to START_NAVIGATE analytics events for ALL card type actions (Add/Edit/Delete) to enable tracking of card-type-specific button clicks.

## Implementation Scope

### Enum Update
- Update `Analytics.Common.PaymentMethod.FSA_HSA_CARD` from `'fsa hsa card'` to `'fsa/hsa'`

### START_NAVIGATE Analytics Enhancement (ALL card types)
- `showAddCardForm` → `PaymentMethod.CREDIT_CARD` ('credit card')
- `showAddSnapEbtCardForm` → `PaymentMethod.EBT_CARD` ('ebt card')
- `showAddGiftCardForm` → `PaymentMethod.GIFT_CARD` ('gift card')
- `showAddFsaHsaCardForm` → `PaymentMethod.FSA_HSA_CARD` ('fsa/hsa')
- `showEditCardForm` → Detect card type via activeScreen
- `showDeleteCardForm` → Use CardTypeToPaymentMethod mapping

### Files to Modify
- src/models/analytics.ts
- src/components/PaymentMethodManager/PaymentMethodManager.tsx
- src/utils/__tests__/analytics.test.ts
- src/services/__tests__/analytics.test.ts
- src/components/PaymentMethodManager/__tests__/PaymentMethodManager.test.tsx

## Implementation Plan

See: `workflow/jira-to-github/20094/implementation-plan.md`

## Branch Naming Convention

Format: `dcppay-<JIRA-number>-<short-title>`

Example: `dcppay-20094-fsa-hsa-analytics`

- `dcppay`: Team prefix (DCPPAY)
- `20094`: JIRA issue number
- `fsa-hsa-analytics`: Short descriptive title

## Next Steps

1. **Run `/code`** - Implement the approved plan
2. **Manual verification** - Test analytics in browser console for all card types
3. **Run tests** - `yarn test` to verify all tests pass
4. **Create commit** - Commit changes with descriptive message
5. **Create PR** - Push branch and create pull request

---
*Branch created: 2026-06-19T19:10:00Z*
