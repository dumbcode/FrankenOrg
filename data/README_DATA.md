# Demo Data Import Guide

## Import Order

See [import_order.md](import_order.md). Files are numbered `01` through `08` in dependency order.

## Account Lookups in Child CSVs

Contact, Opportunity, Case, and Legacy Invoice CSVs use placeholder tokens such as:

```text
[ACCOUNT_NAME: Acme Corporation]
```

Salesforce Data Import requires actual 18-character record IDs. After importing Accounts:

1. Export Account Id and Name from the org, or query: `SELECT Id, Name FROM Account`
2. Replace placeholders in child CSVs with real Ids, **or**
3. Add an External ID field on Account (e.g. `Legacy_Account_Number__c`) and use upsert

## Import Commands

Replace `ncjv-demo` with your org alias.

```bash
sf data import bulk --sobject Account --file data/01_Account.csv --target-org ncjv-demo
sf data import bulk --sobject Contact --file data/02_Contact.csv --target-org ncjv-demo
sf data import bulk --sobject Lead --file data/03_Lead.csv --target-org ncjv-demo
sf data import bulk --sobject Opportunity --file data/04_Opportunity.csv --target-org ncjv-demo
sf data import bulk --sobject Case --file data/05_Case.csv --target-org ncjv-demo
sf data import bulk --sobject Legacy_Invoice__c --file data/06_Legacy_Invoice__c.csv --target-org ncjv-demo
sf data import bulk --sobject Old_Territory__c --file data/07_Old_Territory__c.csv --target-org ncjv-demo
sf data import bulk --sobject Temp_Migration_Log__c --file data/08_Temp_Migration_Log__c.csv --target-org ncjv-demo
```

Alternative (tree import for related records after ID mapping):

```bash
sf data import tree --files data/01_Account.csv --target-org ncjv-demo
```

## Known Data Quality Issues (Intentional)

### 01_Account.csv (100 rows)
- Duplicate company groups: Acme (5 variants), Global Dynamics (3), Pinnacle Solutions (3)
- 15+ rows with empty Industry
- Rows with AnnualRevenue = 0
- BillingCountry = N/A
- Inconsistent phone formats
- Names with leading/trailing spaces
- Placeholder websites
- Empty Type values
- Descriptions: TBD, To be updated, See old system

### 02_Contact.csv (80 rows)
- Empty emails, unreachable contacts (no phone/mobile)
- Fake emails (test@test.com, noemail@noemail.com)
- FirstName/LastName placeholders (Unknown, Test, TBD, Contact, User)
- Orphaned contacts (empty AccountId)
- Invalid email formats

### 03_Lead.csv (50 rows)
- Unknown/N/A companies
- Stale Open - Not Contacted leads
- Empty email and phone
- Cold ratings from legacy campaigns

### 04_Opportunity.csv (60 rows)
- Past CloseDate with open stages
- Zero/empty Amount
- Stale Needs Analysis from 2020
- Probability/stage mismatches
- Vague names and descriptions

### 05_Case.csv (50 rows)
- Ancient New cases
- High priority On Hold
- Vague subjects
- Legacy System origin
- Closed cases with Legacy_Ticket_ID__c
- Missing ContactId

### 06_Legacy_Invoice__c.csv (40 rows)
- Pending invoices from 2020
- Zero amounts
- Orphaned invoices (no Account)
- Failed sync status
- Unused_Field__c ironically populated

### 07_Old_Territory__c.csv (20 rows)
- Deprecated territory codes (EMEA-OLD, APAC-LEGACY)
- Empty managers
- Duplicate territory codes

### 08_Temp_Migration_Log__c.csv (30 rows)
- Failed migrations with error messages
- Unknown status rows
- Dates spanning 2015–2022

## Troubleshooting

| Error | Likely Cause | Fix |
|-------|--------------|-----|
| INVALID_CROSS_REFERENCE_KEY | Placeholder AccountId/ContactId | Replace with real IDs |
| REQUIRED_FIELD_MISSING | Invoice_Number__c or Amount__c empty on required fields | Fill required fields or adjust field metadata for demo |
| DUPLICATE_VALUE | Territory_Code__c duplicate | Expected for demo; skip or dedupe |
| FIELD_INTEGRITY_EXCEPTION | Invalid picklist value | Align CSV values to org picklists after deploy |

> The data quality issues in these files are intentional. They represent patterns found in real legacy org migrations. Each issue maps to a specific demonstration in the **No Clicks Just Vibes** series.
