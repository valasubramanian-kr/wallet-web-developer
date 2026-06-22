# WHPP ↔ Esperanto QA Workflow — Streamlined Lifecycle

**Date:** 2026-04-22
**Team:** Detective Panda — 3 devs + 1 QA, 2-week sprints
**Goal:** Eliminate manual cross-repo coordination and prevent QA from being overwhelmed by simultaneous reviewer-app URLs.

---

## Problem

All 3 devs hit "ready for QA" in parallel during a sprint. Each WHPP PR generates a new npm version, which generates a new Esperanto PR, which deploys a new reviewer app. QA juggles multiple reviewer URLs at once, devs manually create the Esperanto PRs, and the whole handoff is ad-hoc.

## Solution

A two-part workflow:

1. **Agentic kickoff** — the dev runs the `/jira-to-github <JIRA-KEY>` Claude Code skill (this repo) which pulls the JIRA issue, gathers context, plans with human-in-the-loop approval, codes, tests, and opens the WHPP PR.
2. **Label-gated cross-repo automation** — the dev's `qa:ready` label on the WHPP PR is the single trigger that drives the entire QA cycle. A bot keeps WHPP prereleases and the matching Esperanto PR + reviewer app in sync until the WHPP PR merges, at which point the Esperanto PR is auto-bumped to the real version and continues to production via the existing release flow.

---

## Lifecycle

| # | Trigger | WHPP side | Esperanto side | Reviewer app |
|---|---|---|---|---|
| 1 | Dev runs `/jira-to-github <JIRA-KEY>` (Claude Code) | Claude agent runs the full `/pull` → `/explore` → `/plan` → `/review` → `/branch` → `/code` → `/test` → `/validate` → `/push` flow on a `dcppay-<num>-<title>` branch and opens a WHPP PR (no label yet) | — | — |
| 2 | WHPP PR opened (no label) | — | — | — |
| 3 | `qa:ready` label added to WHPP PR | Publish prerelease `1.2.3-pr-N.1` | Bot opens Esperanto PR with that version + `qa:ready` and `Autodeploy Stage Review App` labels | Deploys |
| 4 | New commit pushed (label still present) | Publish `1.2.3-pr-N.2` | Bot bumps version in same Esperanto PR | Redeploys |
| 5 | `qa:ready` label removed from WHPP PR | Stop publishing prereleases | Bot closes Esperanto PR | Tears down |
| 6 | QA sets `qa:failed` + comments on Esperanto PR | — | Stays open | Stays up |
| 7 | Dev pushes fix | Publish `1.2.3-pr-N.3` | Bot bumps version, QA re-tests | Redeploys |
| 8 | QA sets `qa:passed` on Esperanto PR | — | Ready for code review approvals | — |
| 9 | WHPP PR merged to main | Publish real version `1.2.3` | Bot bumps Esperanto PR from prerelease to `1.2.3` | Redeploys with real version |
| 10 | Esperanto PR merged to main | — | Goes to stage/prod via existing release flow | — |

## Label conventions

Apply on the **Esperanto PR** (the QA queue lives here):

| Label | Meaning |
|---|---|
| `qa:ready` | Dev hands off — QA can pick up |
| `qa:in-progress` | QA has picked up the work |
| `qa:passed` | QA validated, ready for code-review approvals |
| `qa:failed` | QA found issues; see comment for details |
| `priority:high` / `priority:normal` | Ordering hint for QA pulling from queue |

QA's working view is a saved GitHub PR filter:
`label:qa:ready sort:created-asc` (high priority surfaces via the `priority:high` label).

## Side benefits

- **Parallel review + QA:** WHPP code review can happen while QA is already validating behavior on the reviewer app — faster feedback loop.
- **Explicit dev intent:** `qa:ready` label avoids burning prereleases and reviewer apps on WIP/draft PRs.
- **One Esperanto PR per WHPP PR:** carries through from prerelease testing all the way to production merge — no churn from closing/reopening PRs.

---

## Build order

Smallest viable slice first; layer enhancements once the core loop is proven.

### Phase 1 — Core automation
1. **WHPP GitHub Action** — on `qa:ready` label added or push (when labeled), run `npm version 1.2.3-pr-${PR}.${RUN}` and `npm publish --tag pr-${PR}`.
2. **Cross-repo bot** — on prerelease published, open or update the corresponding Esperanto PR with the version bumped in `package.json`. PR title format: `[WHPP-PR-NNN] <WHPP PR title>` for traceability.
3. **Bot lifecycle handlers** — on WHPP `qa:ready` label removed or PR closed without merge, close the Esperanto PR.
4. **Bot promotion handler** — on WHPP PR merged, bump the existing Esperanto PR from prerelease to the real version.

### Phase 2 — Conventions + docs
5. **Label scaffolding** in Esperanto: create the five labels above with consistent colors.
6. **`QA-WORKFLOW.md`** in Esperanto documenting the queue, the label semantics, and QA's saved-filter URL.

### Phase 3 — AI agent layer (leverages this repo's plugin/skills setup)
7. **Test-plan generation** — when `qa:ready` lands, agent reads the JIRA ticket + WHPP PR diff and posts a generated test plan as a comment on the Esperanto PR.
8. **Diff summary** — agent posts a "what changed in WHPP since the last bump" summary on each Esperanto PR update.
9. **QA failure mirror** (if Option B chosen) — agent mirrors `qa:failed` comments back to the WHPP PR.
10. **Pre-flight smoke test** — Playwright run against the deployed reviewer app before pinging QA, to catch obvious regressions.

## Inputs needed before drafting GH Action YAML

- npm registry (public npmjs vs internal Kroger).
- Cross-repo auth method (GitHub App vs PAT).
- Path in Esperanto where `@kroger/hosted-payment-page` is pinned (likely root `package.json`, but confirm — the monorepo may have it in a workspace).

---

## Open questions

1. **QA failure mirroring:** QA's `qa:failed` comment lives on the Esperanto PR, but the dev's primary working context is the WHPP PR. Two options:
   - **A.** Convention only: devs subscribe to / watch the Esperanto PRs they own.
   - **B.** Bot mirrors `qa:failed` + the comment onto the WHPP PR with a back-link.
   - **Recommendation:** B — eliminates a "did you see the QA feedback?" Slack ping.
2. **npm registry:** public npmjs vs an internal Kroger registry — affects `publish` config in the GH Action.
3. **Cross-repo auth:** GitHub App (preferred for org-wide installs and audit) vs a PAT in WHPP secrets (faster to set up).