# No Clicks Just Vibes: Legacy to Agentforce Ready — Demo Repository

**Series:** [No Clicks Just Vibes: Legacy to Agentforce Ready](https://www.youtube.com)  
**Repository:** `ncjv-legacy-demo`  
**Purpose:** A deliberately unhealthy Salesforce org used as hands-on curriculum for modernizing legacy implementations toward Agentforce readiness.

This repo is the **demo org source code and sample data** for an 8-episode series. It is designed to look like a 10+ year old org: accumulated technical debt, overlapping automation, weak security, and poor data quality — all **intentional**.

> **Every bad pattern in this repo is intentional and documented. In a real org, these would be bugs. In this repo, they are the curriculum.**

See [EPISODE_MAP.md](EPISODE_MAP.md) for per-episode file mapping.

---

## Quick Start — Deploy to Developer Edition

### Prerequisites

- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`sf`)
- [SFDX Scanner](https://developer.salesforce.com/docs/platform/salesforce-code-analyzer/guide/code-analyzer.html) (`sf scanner`)
- Developer Edition org (or scratch org)
- Optional: [OrgCheck R2](https://appexchange.salesforce.com/appxListingDetail?listingId=a0N3A00000EcrjWUAR) (AppExchange)

### 1. Clone and authenticate

```bash
git clone <your-repo-url> ncjv-legacy-demo
cd ncjv-legacy-demo
sf org login web --alias ncjv-demo --set-default
```

### 2. Deploy metadata

```bash
sf project deploy start --source-dir force-app --target-org ncjv-demo --wait 30
```

Or use the setup script:

```bash
chmod +x scripts/setup_demo_org.sh
./scripts/setup_demo_org.sh ncjv-demo
```

### 3. Load demo data

Import in order (see [data/import_order.md](data/import_order.md)):

```bash
sf data import bulk --sobject Account --file data/01_Account.csv --target-org ncjv-demo
# ... continue through 08_Temp_Migration_Log__c.csv
```

**Important:** Child CSV files use `[ACCOUNT_NAME: ...]` placeholders for lookups. Replace with real Account IDs after step 1, or use upsert with an External ID. Details: [data/README_DATA.md](data/README_DATA.md).

### 4. Run Scanner baseline

```bash
sf scanner run --target force-app --format html --outfile scanner-baseline.html
```

### 5. Install OrgCheck R2

Install from AppExchange and run a full org scan. Expect complexity scores in the **15–20 / 40** range depending on data volume.

---

## Intentional Bad Patterns

| Category | Examples in This Repo | Why (Curriculum) |
|----------|----------------------|------------------|
| **Apex quality** | SOQL/DML in loops, god classes, missing sharing | Scanner + refactor episodes |
| **Triggers** | Logic in trigger body, recursion, callouts without @future | Order of execution / limits |
| **Security** | Hardcoded credentials, SOQL injection, ModifyAllData perm set | Trust Layer, FLS, Named Credentials |
| **Automation** | 21 Workflow Rules + 3 Flows + triggers on same events | Migration to Record-Triggered Flow |
| **Data** | Duplicate Acme accounts, stale opps, orphan contacts | Data Cloud / agent grounding |
| **DevOps** | Broken GitHub Actions YAML | CI/CD episode |
| **Metadata** | Legacy custom fields (Legacy_, Old_, Temp_, Unused_) | Safe deletion / OrgCheck field usage |
| **Tests** | SeeAllData, coverage without assertions | Quality gates in CI |

---

## Project Structure

```
ncjv-legacy-demo/
├── force-app/main/default/   # Apex, triggers, objects, workflows, flows
├── data/                     # 8 CSV files with intentional quality issues
├── scripts/                  # setup_demo_org.sh, reset_demo_org.sh
├── config/                   # scratch org definition
└── .github/workflows/        # Deliberately incomplete CI (Episode 6)
```

---

## Episode Summary

| Ep | Lens | Focus |
|----|------|-------|
| E1 | Discovery | OrgCheck, duplicates in `01_Account.csv` |
| E2 | Metadata | SFDX Scanner on `BAD_*` Apex |
| E3 | Data | All CSV files, quality scoring |
| E4 | Automation | Workflows, flows, triggers |
| E5 | Security | `Legacy_Full_Access`, injection, FLS |
| E6 | DevOps | Fix `salesforce_cicd_INCOMPLETE.yml` |
| E7 | Integration | Callouts, Named Credentials |
| E8 | Agentforce | Agent Actions on cleaned org |

Full mapping: [EPISODE_MAP.md](EPISODE_MAP.md)

---

## Tools

| Tool | Use |
|------|-----|
| Salesforce CLI | Deploy, import data, run tests |
| SFDX Scanner / Code Analyzer | Apex/trigger violations for Ep 2 |
| OrgCheck R2 | Org health, field usage, complexity (Ep 1) |
| Salesforce Optimizer | Overlapping automation, unused features |

---

## Reset Demo Data

```bash
./scripts/reset_demo_org.sh ncjv-demo
# Type CONFIRM when prompted
```

---

## License

Demo/educational use. Do not deploy bad patterns to production orgs.
