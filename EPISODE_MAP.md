# Episode Map — No Clicks Just Vibes: Legacy to Agentforce Ready

| Episode | Lens | Primary Files | What the Audience Sees | When It Gets Fixed |
|---------|------|---------------|------------------------|-------------------|
| **E1** | Discovery | All files (overview), `data/01_Account.csv`, OrgCheck R2 scan | Full org health score, field usage, complexity score ~17/40 | E2–E8 progressively |
| **E2** | Metadata | `BAD_*.cls`, `BAD_*Trigger.trigger`, `workflows/*.workflow-meta.xml` | SFDX Scanner violations, dead code, Safe Deletion Protocol | E2 live + E4 automation cleanup |
| **E3** | Data | `data/01_Account.csv` → `data/08_Temp_Migration_Log__c.csv` | Duplicate detection, data quality scoring, Data Cloud connection | E3 + E8 agent grounding |
| **E4** | Automation | `workflows/`, `flows/Legacy_*.flow-meta.xml`, `BAD_*Trigger.trigger` | Execution order conflicts, Record-Triggered Flow migration, Agent Actions | E4 live |
| **E5** | Security | `Legacy_Full_Access.permissionset-meta.xml`, `BAD_OpportunityHelper.cls` | Permission over-provisioning, SOQL injection, FLS, Trust Layer | E5 live |
| **E6** | DevOps | `.github/workflows/salesforce_cicd_INCOMPLETE.yml`, project structure | Broken pipeline fixed live, first green build | E6 live |
| **E7** | Integration | `BAD_IntegrationCallout.cls`, `BAD_CaseEscalationService.cls` | Hardcoded credentials, no Named Credentials, callout patterns | E7 live |
| **E8** | Agentforce | Clean Agent Actions built on modernized org | Full agent build, deployment, live test | E8 finale |

---

## E1 — Discovery

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| Entire `force-app/` tree | Org complexity baseline | Throughout series |
| `data/01_Account.csv` | Duplicate accounts, incomplete fields | E3 |
| OrgCheck R2 (AppExchange) | Health score, unused fields, automation inventory | Referenced all episodes |

---

## E2 — Metadata

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| `BAD_AccountService.cls` | SOQL/DML in loops, hardcoded ID, no CRUD, SeeAllData test | E2 refactor |
| `BAD_ContactProcessor.cls` | God method, unbounded SOQL, string concat in loop | E2 refactor |
| `BAD_OpportunityHelper.cls` | SOQL injection, no FLS, callout from trigger path | E5 + E7 |
| `BAD_CaseEscalationService.cls` | Hardcoded secrets, no timeout, no error handling | E7 |
| `BAD_IntegrationCallout.cls` | Basic auth in code, mixed concerns | E7 |
| `BAD_LeadRouter.cls` | Nested if-else, hardcoded owner IDs | E2 refactor |
| `BAD_*Trigger.trigger` | Logic in triggers, SOQL/DML in loops | E4 handler pattern |
| `workflows/*.workflow-meta.xml` | Legacy Workflow Rules (21 rules total) | E4 migrate to Flow |

---

## E3 — Data

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| `01_Account.csv` | Duplicate Acme/Global Dynamics/Pinnacle groups | E3 dedupe |
| `02_Contact.csv` | Orphans, bad emails, placeholder AccountIds | E3 |
| `03_Lead.csv` | Stale leads, unreachable records | E3 |
| `04_Opportunity.csv` | Stale pipeline, past close dates | E3 + E8 agent context |
| `05_Case.csv` | Ancient open cases, vague subjects | E3 |
| `06_Legacy_Invoice__c.csv` | Migration orphans, failed sync | E3 |
| `07_Old_Territory__c.csv` | Deprecated territory model | E2 metadata retirement |
| `08_Temp_Migration_Log__c.csv` | Failed migration audit trail | E3 |

---

## E4 — Automation

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| `Account.workflow-meta.xml` | 5 active workflow rules | E4 → Record-Triggered Flow |
| `Contact.workflow-meta.xml` | 4 active workflow rules | E4 |
| `Opportunity.workflow-meta.xml` | 5 active workflow rules | E4 |
| `Case.workflow-meta.xml` | 4 active workflow rules | E4 |
| `Lead.workflow-meta.xml` | 3 active workflow rules | E4 |
| `Legacy_Account_Onboarding.flow-meta.xml` | Overlaps phone alert workflow | E4 consolidate |
| `Legacy_Contact_Welcome.flow-meta.xml` | Overlaps `BAD_ContactTrigger` | E4 consolidate |
| `Unused_Lead_Routing.flow-meta.xml` | Zombie automation, wrong countries | E4 deactivate |
| `BAD_OpportunityTrigger.trigger` | Callout in after insert, order issues | E4 |

---

## E5 — Security

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| `Legacy_Full_Access.permissionset-meta.xml` | ModifyAllData + ViewAllData | E5 least privilege |
| `BAD_OpportunityHelper.getOpportunityByName` | SOQL injection | E5 stripInaccessible / bind vars |
| `BAD_OpportunityHelper.enrichFromAccount` | No FLS on field updates | E5 Security.stripInaccessible |
| `Legacy_Standard_User.profile-meta.xml` | Legacy profile retained | E5 review |

---

## E6 — DevOps

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| `salesforce_cicd_INCOMPLETE.yml` | Missing auth, deprecated `sfdx force:source:deploy` | E6 live |
| Commented scanner/test steps | Abandoned quality gates | E6 enable |
| `scripts/setup_demo_org.sh` | Proper deploy + scanner baseline | E6 integrate in CI |

---

## E7 — Integration

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| `BAD_CaseEscalationService.cls` | Bearer token in source, internal URL | E7 Named Credential |
| `BAD_IntegrationCallout.cls` | admin/P@ssw0rd123 in code | E7 Named Credential + External Credential |
| `BAD_OpportunityHelper.syncToExternalSystem` | Raw HTTP, no mock in prod path | E7 @future + Named Credential |

---

## E8 — Agentforce

| File/Component | What It Demonstrates | When It Gets Fixed |
|----------------|---------------------|-------------------|
| Modernized Account/Contact actions | Agent-safe data + automation | Built live E8 |
| Cleaned `01_Account.csv` subset | Agent grounding quality | E8 |
| Retired `BAD_*` classes | Before/after architecture story | Post-series reference branch |
