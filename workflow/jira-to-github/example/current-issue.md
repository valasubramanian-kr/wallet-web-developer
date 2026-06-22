# JIRA Issue Analysis: DCPPAY-20094

## Issue Details

| Field | Value |
|-------|-------|
| **Key** | DCPPAY-20094 |
| **Summary** | Web> Analytics - FSA/HSA Payment Add/Delete/Edit/Remove in Checkout and Wallet |
| **Type** | Story |
| **Status** | In Progress |
| **Priority** | 3-Medium |
| **Assignee** | S, Valasubramanian (NonEmp) |
| **Reporter** | s9281JiraP |
| **Created** | 2026-05-06T08:53:01.127-0400 |
| **Updated** | 2026-06-19T04:32:41.837-0400 |

## Description

**Wait until the related story (see below) is in Ready for Development status!**

Name: 712020
Product team ticket ONLY!
* To be used for tracking work at the team level. Will only be played once the BDAE ticket status is in Development.

Notes:
* All needed information, to implement the SDK, can be found in the linked BDAE ticket
* All attachments & comments should be added to the BDAE, linked, ticket
* Update the BDAE ticket status to UA-Payload Review when development is complete
* Need help with the process, review the process help page
* Update the BDAE ticket status to Done when deployment has been completed.

## Acceptance Criteria

**From linked BDAE-1999:**

**Objective:**
This is for the Payments team related to Checkout and Wallet. The 'scenario' we use doesn't support FSA/HSA cards yet, so all of our card adds, edits, deletes, and removals for FSA/HSA cards show up as credit cards right now.

For "add card", we always do 'start navigates' for starting those flows, which is just the name of the thing they tapped on normally, but when the add completes, the 'update payment method' scenario that fires doesn't have FSA/HSA as an option yet.

We will need an SDK update to get those new options for us in the Update Payment Method scenario.

**Hypotheses:**
If we enable FSA/HSA cards as payment methods, customers will be able to add and use them for appropriate purchases in eComm.
1) Understand how often customers attempt to add, update, or delete FSA or HSA cards within Checkout
2) Understand how many customers add/edit/delete FSA/HSA cards in their Wallet

**Metric:**
1. Tracking analytics for clicks on the Add FSA/HSA Card button, Edit, Delete, and Remove within Checkout
2. Tracking analytics for clicks on the Add FSA/HSA card button in the Wallet dropdown and Edits or Deletes on the FSA/HSA cards in Wallet

**Calculation:**
1. Use analytics tags that fire when user clicks those buttons and track (FSA/HSA add-card count)/# of checkout sessions
2. # of "Add FSA/HSA card" button clicks / # of clicks on the "Add Card" dropdown, and # of new FSA/HSA cards added to wallets

**Optimization:**
We will enhance the Add-Card (and Delete, Edit, etc) experience based on the challenges we see customers facing or if the number of add attempts is too high compared to the number of actual card adds/Edits/Deletes.

## Components

- Web

## Labels

- Web

## Comments

**Comment 1** (2026-06-03T01:58:58.592-0400 by S, Valasubramanian):
Actual Scope and AC of the story is at the linked work item https://kroger.atlassian.net/browse/BDAE-1999

**Comment 2** (2026-06-19T04:32:41.837-0400 by S, Valasubramanian):
BDAE team has added a new "fsa/hsa" enum value to paymentMethod, which should be used for FSA/HSA card type analytics.

Wallet Team to update `Analytics.Common.PaymentMethod.FSA_HSA_CARD` enum value to "fsa/hsa" at src/models/analytics.ts file in the hosted-payment repo.

## Confluence Documentation

No Confluence documentation linked

## Figma Links

No Figma designs linked

## Attachments

| Filename | Type | Size | Path | Status |
|----------|------|------|------|--------|
| FSA Add and Delete Checkout.png | Image (PNG) | 40.4 KB | - | Downloaded |
| FSA Edit card checkout.png | Image (PNG) | 47.5 KB | - | Downloaded |
| FSA Remove card Checkout.png | Image (PNG) | 25.7 KB | - | Downloaded |

## Technical Context

- **Linked Issues:** Parent BDAE-1999, Related DCPPAY-19762 (via customfield_10014)
- **Analytics SDK Update Required:** Update Payment Method scenario needs FSA/HSA card options
- **Code Change Required:** Update `Analytics.Common.PaymentMethod.FSA_HSA_CARD` enum value from current value to "fsa/hsa" in `src/models/analytics.ts`
- **Tracking Scope:** Add/Edit/Delete/Remove actions for FSA/HSA cards in both Checkout and Wallet contexts
- **Data Classification:** Highly Private Embedded Personal Information
- **Multi-platform:** Web component (Checkout and Wallet applications)

---
*Analysis generated: 2026-06-19T00:00:00Z*
