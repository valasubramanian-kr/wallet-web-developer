## wallet-web-developer/context/repos/hosted-payment-page.md
Single source of truth for Hosted Payment Page workflow metadata. Skills load it by absolute path.
Code patterns, validation commands, and testing rules live in the repo's own CLAUDE.md and module context files.


# Repo Profile: Hosted Payment Page

## Repo Identity
- **Repo**: krogertechnology/hosted-payment-page
- **URL**: https://github.com/krogertechnology/hosted-payment-page
- **Type**: Yarn 3 micro repo
- **Export**: @kroger/hosted-payment-page node library
- **Used By**: Esperanto

## Context Files (load from repo at runtime)
- **Root**: CLAUDE.md
- **Primary Module**:

## Branch Naming
dcppay-<JIRA-number>-<short-title>

## PR Template
Use this template for all Hosted Payment Page PRs:

### Title
[Payments] | <JIRA-NUMBER> | <JIRA-SHORT-TITLE>

### Labels (select)
- qa-required — Ready for QA testing
- priority:high — High priority for QA queue

### Description
#### Summary
- [Brief description of the JIRA issue and implementation]

#### JIRA
- JIRA story short summary and link

#### Changes
- [List changes]

#### Testing
- [List testing plans]
