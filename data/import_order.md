# Data Import Order

Import files in this exact order. Parent records must exist before child lookups are resolved.

| Order | File | Object | Why This Order |
|-------|------|--------|----------------|
| 1 | `01_Account.csv` | Account | Root parent for Contacts, Opportunities, Cases, Invoices |
| 2 | `02_Contact.csv` | Contact | Requires Account IDs for related contacts |
| 3 | `03_Lead.csv` | Lead | Independent object; import before Opportunities if converting leads in demos |
| 4 | `04_Opportunity.csv` | Opportunity | Requires Account IDs |
| 5 | `05_Case.csv` | Case | Requires Account and optionally Contact IDs |
| 6 | `06_Legacy_Invoice__c.csv` | Legacy Invoice | Requires Account lookup |
| 7 | `07_Old_Territory__c.csv` | Old Territory | Independent custom object |
| 8 | `08_Temp_Migration_Log__c.csv` | Temp Migration Log | Independent logging object |

**Relationship rule:** Any CSV column that references another record (AccountId, ContactId, Account__c) must use real Salesforce IDs after the parent import, or use upsert with an External ID field you add to the org.
