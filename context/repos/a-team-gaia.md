## wallet-web-developer/context/repos/a-team-gaia.md
Single source of truth for Apex / A-Team-Gaia / A-layer workflow metadata. Skills load it by absolute path.
We call this repo with different names Apex or A-Team-Gaia or A-layer.
Code patterns, validation commands, and testing rules live in the repo's own CLAUDE.md and module context files.


# Repo Profile: A-Team-Gaia

## Repo Identity
- **Repo**: krogertechnology/a-team-gaia
- **URL**: https://github.com/krogertechnology/a-team-gaia
- **Type**: Yarn 3 monorepo (40+ @kroger/ packages)
- **Export**: BFF layer (Backend for frontend), Web API
- **Used By**: Esperanto, Hosted Payment Page library

## Context Files (load from repo at runtime)
- **Root**: CLAUDE.md
- **Primary Module**:

## Branch Naming
dcppay-<JIRA-number>-<short-title>

## PR Template
Use this template for all A-Team-Gaia PRs:

### Title
feat(wallet): <JIRA-SHORT-TITLE>

### Labels (select)
- qa:ready — Ready for QA testing
- qa:skip — Skip QA for this PR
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
