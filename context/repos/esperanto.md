## wallet-web-developer/context/repos/esperanto.md
Single source of truth for Esperanto workflow metadata. Skills load it by absolute path.
Code patterns, validation commands, and testing rules live in the repo's own CLAUDE.md and module context files.


# Repo Profile: Esperanto

## Repo Identity
- **Repo**: krogertechnology/esperanto
- **URL**: https://github.com/krogertechnology/esperanto
- **Type**: Yarn 3 monorepo (40+ @kroger/ packages)
- **Export**: Web App
- **Used By**: End Users / Customers

## Context Files (load from repo at runtime)
- **Root**: CLAUDE.md
- **Primary Module**: @kroger/buy/kroger-hosted-payment-page/README.md

## Branch Naming
dcppay-<JIRA-number>-<short-title>

## PR Template
Use this template for all Esperanto PRs:

### Title
[Payments] | <JIRA-NUMBER> | <JIRA-SHORT-TITLE>

### Labels (select)
- qa:ready — Ready for QA testing
- qa:skip — Skip QA for this PR
- priority:high — High priority for QA queue
- Autodeploy Stage Review App — stage review app to be created for QA testing

### Description
#### Summary
- [Brief description of the JIRA issue and implementation]

#### JIRA
- JIRA story short summary and link

#### Changes
- [List changes]

#### Testing
- [List testing plans]

### Integration Impact
- **Checkout team**: [No breaking changes / Describe impact]
- **Loyalty team**: [No breaking changes / Describe impact]
- **Accounts team**: [No breaking changes / Describe impact]
- **Health Pharmacy team**: [No breaking changes / Describe impact]
