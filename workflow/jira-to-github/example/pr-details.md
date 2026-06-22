# Pull Request: DCPPAY-20094

## PR Information

- **PR Number**: #310
- **PR URL**: https://github.com/krogertechnology/hosted-payment-page/pull/310
- **Title**: [Payments] | DCPPAY-20094 | FSA/HSA Analytics - Payment Add/Delete/Edit/Remove Tracking
- **Status**: Open
- **Branch**: `dcppay-20094-fsa-hsa-analytics`
- **Base**: `main`
- **Draft**: No

## JIRA Issue

- **Issue**: DCPPAY-20094
- **URL**: https://kroger.atlassian.net/browse/DCPPAY-20094
- **Summary**: Web> Analytics - FSA/HSA Payment Add/Delete/Edit/Remove in Checkout and Wallet
- **Type**: Story
- **Priority**: 3-Medium
- **Parent**: BDAE-1999

## Changes Summary

### Implementation
- Updated `FSA_HSA_CARD` enum value: `'fsa hsa card'` → `'fsa/hsa'`
- Added `componentType` parameter to START_NAVIGATE calls for all card types
- Enhanced 6 functions in PaymentMethodManager (4 Add + Edit + Delete)
- Enables FSA/HSA-specific button click tracking

### Testing
- Added 18 unit tests (5 service + 13 component tests)
- All 1,144 tests passing
- Coverage: 90.97% statements (target: 80%)

## Files Changed

1. `src/models/analytics.ts` - Enum value update
2. `src/components/PaymentMethodManager/PaymentMethodManager.tsx` - Analytics enhancement
3. `src/services/__tests__/analytics.test.ts` - Service tests
4. `src/components/PaymentMethodManager/__tests__/PaymentMethodManager.test.tsx` - Component tests

**Total**: 317 insertions, 7 deletions

## Test Results

- **Linting**: ✓ Passed (0 issues)
- **Build**: ✓ Passed (TypeScript + Rollup)
- **Unit Tests**: ✓ 1,144 passed
- **Coverage**: ✓ 90.97% (exceeds 80% threshold)

## Timeline

- **Branch Created**: 2026-06-19T19:10:00Z
- **Code Completed**: 2026-06-19T22:30:00Z
- **Tests Written**: 2026-06-19T22:48:00Z
- **Validation Passed**: 2026-06-19T22:50:00Z
- **PR Created**: 2026-06-19T23:05:00Z

## Business Metrics Enabled

1. **(FSA/HSA add-card count) / (# of checkout sessions)**
2. **(# of "Add FSA/HSA card" button clicks) / (# of clicks on "Add Card" dropdown)**
3. Differentiated tracking for all payment method types

## Next Steps

1. ✓ CI/CD checks (automated via GitHub Actions)
2. ⏳ Code review by team members
3. ⏳ Manual testing verification
4. ⏳ Merge when approved
5. ⏳ Update JIRA issue status (run `/update-jira` after merge)

---
*PR created: 2026-06-19T23:05:00Z*
